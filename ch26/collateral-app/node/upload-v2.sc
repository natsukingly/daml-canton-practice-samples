// v2（0.0.2）を両方の participant に入れる。アップロード時に participant 側でも互換性の検査が走る
participants.all.dars.upload("main-v2/.daml/dist/collateral-app-main-0.0.2.dar")
participant1.packages.list().filter(_.name == "collateral-app-main").map(p => p.packageId.take(12) + " " + p.version)
participant2.topology.vetted_packages.list().flatMap(_.item.packages).filter(p => Set("10a0688ef52d", "56a8cd66310a").contains(p.packageId.take(12))).map(p => p.packageId.take(12) + " validFrom=" + p.validFromInclusive + " validUntil=" + p.validUntilExclusive)
