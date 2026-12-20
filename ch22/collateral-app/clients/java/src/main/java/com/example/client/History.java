package com.example.client;

import com.daml.ledger.api.v2.StateServiceGrpc;
import com.daml.ledger.api.v2.StateServiceOuterClass.GetLedgerEndRequest;
import com.daml.ledger.api.v2.UpdateServiceGrpc;
import com.daml.ledger.javaapi.data.ContractIdFilter;
import com.daml.ledger.javaapi.data.EventFormat;
import com.daml.ledger.javaapi.data.GetUpdatesRequest;
import com.daml.ledger.javaapi.data.Transaction;
import com.daml.ledger.javaapi.data.TransactionFormat;
import com.daml.ledger.javaapi.data.TransactionShape;
import com.daml.ledger.javaapi.data.UpdateFormat;
import java.util.List;
import java.util.Optional;

// 1件のコントラクトの履歴（作成とアーカイブ）を、UpdateService の contract id フィルタで引く
// contract id フィルタが使えるのは ACS_DELTA の形だけ（LEDGER_EFFECTS は INVALID_ARGUMENT）
// 使い方: mvn -q exec:java -Dexec.mainClass=com.example.client.History -Dexec.args="<port> <contractId>"
public class History {
  public static void main(String[] args) {
    try (var p = new Ledger(Integer.parseInt(args[0]), "history")) {
      long end = StateServiceGrpc.newBlockingStub(p.channel).getLedgerEnd(GetLedgerEndRequest.getDefaultInstance()).getOffset();
      var format = EventFormat.byContractIds(new ContractIdFilter(List.of(args[1]), false, List.of()), true);
      var req = new GetUpdatesRequest(0L, Optional.of(end),
          new UpdateFormat(Optional.of(new TransactionFormat(format, TransactionShape.ACS_DELTA)), Optional.empty(), Optional.empty()));
      var it = UpdateServiceGrpc.newBlockingStub(p.channel).getUpdates(req.toProto());
      while (it.hasNext()) {
        var u = it.next();
        if (u.hasTransaction()) System.out.println(Main.summary(Transaction.fromProto(u.getTransaction())));
      }
    }
  }
}
