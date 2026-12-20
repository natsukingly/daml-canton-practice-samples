package com.example.client;

import com.daml.ledger.api.v2.CommandServiceGrpc;
import com.daml.ledger.api.v2.CommandServiceOuterClass.SubmitAndWaitForTransactionRequest;
import com.daml.ledger.javaapi.data.CommandsSubmission;
import com.daml.ledger.javaapi.data.CumulativeFilter;
import com.daml.ledger.javaapi.data.EventFormat;
import com.daml.ledger.javaapi.data.Filter;
import com.daml.ledger.javaapi.data.Transaction;
import com.daml.ledger.javaapi.data.TransactionFormat;
import com.daml.ledger.javaapi.data.TransactionShape;
import com.daml.ledger.javaapi.data.codegen.HasCommands;
import io.grpc.ManagedChannel;
import io.grpc.ManagedChannelBuilder;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

// participant 1台への gRPC 接続と、コマンドの送信をまとめた小さな部品
public final class Ledger implements AutoCloseable {
  final ManagedChannel channel;
  final String userId;

  Ledger(int port, String userId) {
    this.channel = ManagedChannelBuilder.forAddress("localhost", port).usePlaintext().build();
    this.userId = userId;
  }

  // actAs の party としてコマンドを送り、結果のトランザクションを LEDGER_EFFECTS の形（exercise のイベントと戻り値を含む）で受け取る
  Transaction submit(List<String> actAs, HasCommands command) {
    return submit(actAs, List.of(), command);
  }

  // readAs を付けて送る（代行者が担保権者の契約を読むとき。第8・18章）
  Transaction submit(List<String> actAs, List<String> readAs, HasCommands command) {
    var submission = CommandsSubmission
        .create(userId, UUID.randomUUID().toString(), Optional.empty(), List.of(command))
        .withActAs(actAs)
        .withReadAs(readAs);
    var format = new TransactionFormat(
        new EventFormat(Map.of(actAs.get(0), new CumulativeFilter(Map.of(), Map.of(),
            Optional.of(Filter.Wildcard.HIDE_CREATED_EVENT_BLOB))), Optional.empty(), true),
        TransactionShape.LEDGER_EFFECTS);
    var response = CommandServiceGrpc.newBlockingStub(channel).submitAndWaitForTransaction(
        SubmitAndWaitForTransactionRequest.newBuilder()
            .setCommands(submission.toProto())
            .setTransactionFormat(format.toProto())
            .build());
    return Transaction.fromProto(response.getTransaction());
  }

  @Override
  public void close() {
    channel.shutdownNow();
  }
}
