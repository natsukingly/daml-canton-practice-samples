// DvP の後の、トークン関連のコントラクトを participant ごとに出す
def show(p: com.digitalasset.canton.console.ParticipantReference) =
  p.ledger_api.state.acs.of_all().filter(_.templateId.moduleName.startsWith("Token")).foreach { c =>
    println(s"${p.name}: ${c.templateId.entityName} ${c.arguments.get("instrument").orElse(c.arguments.get("tradeId")).getOrElse("-")} ${c.arguments.get("amount").getOrElse("")} witnesses=${c.event.witnessParties.map(_.takeWhile(_ != ':')).mkString(",")}")
  }
show(participant1)
show(participant2)
