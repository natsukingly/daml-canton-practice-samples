participant1.packages.list().size
participant1.packages.list().map(_.name).distinct.sorted
participant1.dars.upload("main/.daml/dist/collateral-app-main-0.0.1.dar")
participant1.dars.list().filter(_.name.startsWith("collateral")).size
help("dars")
