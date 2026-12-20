participants.all.dars.upload("token/.daml/dist/collateral-app-token-0.0.1.dar")
participant1.dars.list().filter(d => d.name.startsWith("collateral") || d.name.startsWith("splice")).map(d => d.name + " " + d.version)
participant1.packages.list().filter(_.name.startsWith("splice")).map(p => p.name + " " + p.version)
val bank = participant2.parties.enable("Bank")
