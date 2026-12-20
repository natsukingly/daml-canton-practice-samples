package com.example.client;

import com.daml.ledger.javaapi.data.CreatedEvent;
import com.daml.ledger.javaapi.data.ExercisedEvent;
import com.daml.ledger.javaapi.data.Transaction;
import com.daml.ledger.javaapi.data.codegen.Choice;
import com.example.collateral.asset.Asset;
import com.example.collateral.pledge.PledgeRequest;
import com.example.collateral.pledge.WithdrawalRequest;
import com.example.da.types.Tuple2;
import com.google.rpc.ErrorInfo;
import io.grpc.StatusRuntimeException;
import io.grpc.protobuf.StatusProto;
import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

// 担保の差し入れから引き出しまでを、保有者側（participant1）と担保権者側（participant2）から操作する
// 使い方: eval "$(node/parties.sh)" してから cd clients/java && mvn -q compile exec:java
public class Main {
  static final String CUSTODIAN = System.getenv("CUSTODIAN");
  static final String OWNER = System.getenv("OWNER");
  static final String PLEDGEE = System.getenv("PLEDGEE");

  public static void main(String[] args) {
    try (var p1 = new Ledger(5011, "owner"); var p2 = new Ledger(5021, "pledgee")) {
      // 1. 保管機関と保有者が資産を作る（2者の権限が要る）
      Transaction tx = p1.submit(List.of(OWNER, CUSTODIAN),
          new Asset(CUSTODIAN, OWNER, "JGB-2Y", new BigDecimal("80.0"), Optional.empty()).create());
      Asset.ContractId original = Asset.COMPANION.fromCreatedEvent((CreatedEvent) tx.getEvents().get(0)).id;
      System.out.println("1. create  : " + summary(tx));

      // 2. 保有者が 30 と 50 に分割する。戻り値はタプル (ContractId Asset, ContractId Asset)
      tx = p1.submit(List.of(OWNER), original.exerciseSplit(new BigDecimal("30.0")));
      Tuple2<Asset.ContractId, Asset.ContractId> parts = result(tx, Asset.CHOICE_Split);
      System.out.println("2. split   : " + summary(tx));
      System.out.println("   result  : _1=" + shortId(parts._1.contractId) + " _2=" + shortId(parts._2.contractId));

      // 3. 50 の方を評価する（nonconsuming）。戻り値は Decimal → BigDecimal
      tx = p1.submit(List.of(OWNER), parts._2.exerciseValuate(new BigDecimal("99.2")));
      BigDecimal value = result(tx, Asset.CHOICE_Valuate);
      System.out.println("3. valuate : " + summary(tx) + " → " + value);

      // 4. 担保権者が participant2 から差し入れを依頼する
      tx = p2.submit(List.of(PLEDGEE),
          new PledgeRequest(PLEDGEE, OWNER, "PLEDGE-002", "JGB-2Y", new BigDecimal("50.0")).create());
      PledgeRequest.ContractId request = PledgeRequest.COMPANION.fromCreatedEvent((CreatedEvent) tx.getEvents().get(0)).id;
      System.out.println("4. request : " + summary(tx));

      // 5. 保有者が participant1 から 50 の資産で応じる。戻り値は担保に入った Asset の ContractId
      tx = p1.submit(List.of(OWNER), request.exerciseAcceptPledge(parts._2));
      Asset.ContractId pledged = result(tx, PledgeRequest.CHOICE_AcceptPledge);
      System.out.println("5. accept  : " + summary(tx));

      // 6. 保有者が引き出しを依頼する
      tx = p1.submit(List.of(OWNER), new WithdrawalRequest(OWNER, PLEDGEE, pledged).create());
      WithdrawalRequest.ContractId withdrawal = WithdrawalRequest.COMPANION.fromCreatedEvent((CreatedEvent) tx.getEvents().get(0)).id;
      System.out.println("6. withdraw: " + summary(tx));

      // 7. 担保権者が participant2 から承認する。戻り値は担保から外れた Asset の ContractId
      tx = p2.submit(List.of(PLEDGEE), withdrawal.exerciseApproveWithdrawal());
      Asset.ContractId released = result(tx, WithdrawalRequest.CHOICE_ApproveWithdrawal);
      System.out.println("7. approve : " + summary(tx) + " → " + shortId(released.contractId));

      // 8. 失敗の2種類：choice の中の assertMsg と、もう無いコントラクトへの exercise
      tryIt("8a. split 100 of 30", () -> p1.submit(List.of(OWNER), parts._1.exerciseSplit(new BigDecimal("100.0"))));
      tryIt("8b. split archived ", () -> p1.submit(List.of(OWNER), original.exerciseSplit(new BigDecimal("10.0"))));
    }
  }

  interface Call { Transaction run(); }

  // gRPC の失敗（StatusRuntimeException）から、ステータスコードとエラーコード（ErrorInfo.reason）を取り出す
  static void tryIt(String label, Call call) {
    try {
      call.run();
      System.out.println(label + ": 成功（想定外）");
    } catch (StatusRuntimeException e) {
      String reason = StatusProto.fromThrowable(e).getDetailsList().stream()
          .filter(d -> d.is(ErrorInfo.class))
          .map(d -> { try { return d.unpack(ErrorInfo.class).getReason(); } catch (Exception x) { return "?"; } })
          .findFirst().orElse("-");
      String msg = e.getStatus().getDescription();
      System.out.println(label + ": status=" + e.getStatus().getCode() + " reason=" + reason);
      System.out.println("    " + (msg.length() > 160 ? msg.substring(0, 160) + "…" : msg));
    }
  }

  // トランザクションのイベントを「種類 テンプレート名」の並びにする
  static String summary(Transaction tx) {
    var sb = new StringBuilder("offset=" + tx.getOffset());
    tx.getEvents().forEach(e -> sb.append(" | ").append(e.getClass().getSimpleName().replace("Event", ""))
        .append(" ").append(e.getTemplateId().getEntityName())
        .append(e instanceof ExercisedEvent x ? "." + x.getChoice() : ""));
    return sb.toString();
  }

  // exercise の戻り値を、生成コードの Choice が持つデコーダで Java の型に戻す
  static <R> R result(Transaction tx, Choice<?, ?, R> choice) {
    return tx.getEvents().stream()
        .filter(e -> e instanceof ExercisedEvent x && x.getChoice().equals(choice.name))
        .map(e -> choice.returnTypeDecoder.decode(((ExercisedEvent) e).getExerciseResult()))
        .findFirst().orElseThrow();
  }

  static String shortId(String cid) { return cid.substring(0, 16) + "…"; }
}
