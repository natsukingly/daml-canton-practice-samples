// participant ごとの ACS（そのノードがホストする party に見えるコントラクト）を1行ずつ出す
def show(p: com.digitalasset.canton.console.ParticipantReference) =
  p.ledger_api.state.acs.of_all().foreach { c =>
    println(s"${p.name}: ${c.templateId.entityName} ${c.arguments.get("instrumentId").getOrElse("-")} witnesses=${c.event.witnessParties.map(_.takeWhile(_ != ':')).mkString(",")}")
  }
show(participant1)
show(participant2)
