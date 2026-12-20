package com.example.client;

import com.daml.ledger.api.v2.StateServiceGrpc;
import com.daml.ledger.api.v2.StateServiceOuterClass.GetActiveContractsRequest;
import com.daml.ledger.api.v2.StateServiceOuterClass.GetLedgerEndRequest;
import com.daml.ledger.api.v2.UpdateServiceGrpc;
import com.daml.ledger.javaapi.data.ArchivedEvent;
import com.daml.ledger.javaapi.data.CreatedEvent;
import com.daml.ledger.javaapi.data.CumulativeFilter;
import com.daml.ledger.javaapi.data.EventFormat;
import com.daml.ledger.javaapi.data.Filter;
import com.daml.ledger.javaapi.data.GetUpdatesRequest;
import com.daml.ledger.javaapi.data.Transaction;
import com.daml.ledger.javaapi.data.TransactionFormat;
import com.daml.ledger.javaapi.data.TransactionShape;
import com.daml.ledger.javaapi.data.UpdateFormat;
import com.example.collateral.agent.CollateralAgent;
import com.example.collateral.asset.Asset;
import io.grpc.StatusRuntimeException;
import java.io.IOException;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Map;
import java.util.Optional;

// 担保権者（participant2）の視点で台帳を購読し、担保に入った資産が来たら代行者が評価する
//  1. 初回は ACS のスナップショットを取り、その offset を保存する
//  2. 保存した offset の続きから更新を購読する。1件処理するたびに offset を保存する
//  3. 接続が切れたら（StatusRuntimeException）、保存した offset から購読し直す
//  4. 評価のコマンドが拒否されたら、その資産を記録して次の更新へ進む（購読し直さない）
// 使い方: eval "$(node/parties.sh)"; export PLEDGEE AGENT; mvn -q exec:java -Dexec.mainClass=com.example.client.Subscriber -Dexec.args="<秒数>"
public class Subscriber {
  static final String PLEDGEE = System.getenv("PLEDGEE");
  static final String AGENT = System.getenv("AGENT");
  static final Path OFFSET_FILE = Path.of("subscriber.offset");
  static final BigDecimal PRICE = new BigDecimal("99.0"); // 評価に使う単価（例）

  public static void main(String[] args) throws Exception {
    long until = System.currentTimeMillis() + Long.parseLong(args.length > 0 ? args[0] : "20") * 1000;
    try (var p2 = new Ledger(5021, "agent")) {
      EventFormat pledgeeView = new EventFormat(Map.of(PLEDGEE,
          new CumulativeFilter(Map.of(), Map.of(), Optional.of(Filter.Wildcard.HIDE_CREATED_EVENT_BLOB))), Optional.empty(), true);
      CollateralAgent.ContractId agentRole = null;
      long offset;
      if (Files.exists(OFFSET_FILE)) {
        offset = Long.parseLong(Files.readString(OFFSET_FILE).trim());
        System.out.println("resume from saved offset " + offset);
      } else {
        offset = StateServiceGrpc.newBlockingStub(p2.channel).getLedgerEnd(GetLedgerEndRequest.getDefaultInstance()).getOffset();
        System.out.println("snapshot at offset " + offset);
        var it = StateServiceGrpc.newBlockingStub(p2.channel).getActiveContracts(GetActiveContractsRequest.newBuilder()
            .setActiveAtOffset(offset).setEventFormat(pledgeeView.toProto()).build());
        while (it.hasNext()) {
          var r = it.next();
          if (r.hasActiveContract()) {
            var ev = CreatedEvent.fromProto(r.getActiveContract().getCreatedEvent());
            System.out.println("  active " + describe(ev));
          }
        }
        save(offset);
      }
      agentRole = findAgentRole(p2, pledgeeView);

      // 購読（切れたら保存した offset から再開する）
      while (System.currentTimeMillis() < until) {
        try {
          var req = new GetUpdatesRequest(offset, Optional.empty(),
              new UpdateFormat(Optional.of(new TransactionFormat(pledgeeView, TransactionShape.ACS_DELTA)), Optional.empty(), Optional.empty()));
          var stream = UpdateServiceGrpc.newBlockingStub(p2.channel)
              .withDeadlineAfter(Math.max(1, until - System.currentTimeMillis()), java.util.concurrent.TimeUnit.MILLISECONDS)
              .getUpdates(req.toProto());
          while (stream.hasNext()) {
            var u = stream.next();
            if (!u.hasTransaction()) continue; // offset のチェックポイントなどは読み飛ばす
            Transaction tx = Transaction.fromProto(u.getTransaction());
            System.out.println("update offset " + tx.getOffset() + " (" + tx.getEvents().size() + " events)");
            for (var e : tx.getEvents()) {
              if (e instanceof CreatedEvent c) {
                System.out.println("  created  " + describe(c));
                if (c.getTemplateId().getEntityName().equals("Asset")) {
                  Asset a = Asset.COMPANION.fromCreatedEvent(c).data;
                  if (a.lock.isPresent() && a.lock.get().pledgee.equals(PLEDGEE)) {
                    // 担保に入った資産が来たら、代行者が委任状の AgentValuate で評価する
                    try {
                      var vtx = p2.submit(List.of(AGENT), List.of(PLEDGEE),
                          agentRole.exerciseAgentValuate(new Asset.ContractId(c.getContractId()), PRICE));
                      System.out.println("  → AgentValuate " + a.amount + " x " + PRICE + " = " + Main.result(vtx, CollateralAgent.CHOICE_AgentValuate));
                    } catch (StatusRuntimeException ex) {
                      // コマンドの拒否（停止中に作られ、すでにアーカイブされた資産など）は記録して次へ進む
                      System.out.println("  → AgentValuate skipped: " + ex.getStatus().getCode() + " " + String.valueOf(ex.getStatus().getDescription()).split("\\(")[0]);
                    }
                  }
                }
              } else if (e instanceof ArchivedEvent x) {
                System.out.println("  archived " + x.getTemplateId().getEntityName() + " " + x.getContractId().substring(0, 16) + "…");
              }
            }
            offset = tx.getOffset();
            save(offset);
          }
        } catch (StatusRuntimeException e) {
          if (e.getStatus().getCode() == io.grpc.Status.Code.DEADLINE_EXCEEDED) break; // 指定の秒数が過ぎた
          System.out.println("stream failed: " + e.getStatus().getCode() + " → retry from offset " + offset);
          Thread.sleep(2000);
        }
      }
      System.out.println("stop. saved offset " + offset);
    }
  }

  static CollateralAgent.ContractId findAgentRole(Ledger p2, EventFormat view) {
    long end = StateServiceGrpc.newBlockingStub(p2.channel).getLedgerEnd(GetLedgerEndRequest.getDefaultInstance()).getOffset();
    var it = StateServiceGrpc.newBlockingStub(p2.channel).getActiveContracts(GetActiveContractsRequest.newBuilder()
        .setActiveAtOffset(end).setEventFormat(EventFormat.eventFormat(CollateralAgent.COMPANION, Optional.of(java.util.Set.of(AGENT)), false).toProto()).build());
    while (it.hasNext()) {
      var r = it.next();
      if (r.hasActiveContract()) return new CollateralAgent.ContractId(r.getActiveContract().getCreatedEvent().getContractId());
    }
    throw new IllegalStateException("委任状が見つからない");
  }

  static String describe(CreatedEvent c) {
    var args = c.getArguments().getFieldsMap();
    Object inst = args.containsKey("instrumentId") ? args.get("instrumentId").asText().map(t -> t.getValue()).orElse("") : "";
    return c.getTemplateId().getEntityName() + " " + c.getContractId().substring(0, 16) + "… " + inst;
  }

  static void save(long offset) throws IOException {
    Files.writeString(OFFSET_FILE, Long.toString(offset));
  }
}
