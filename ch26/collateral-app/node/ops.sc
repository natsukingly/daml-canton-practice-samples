// 運用で見る項目：健全性、資源の上限、既定で閉じている危険な操作
participant1.health.is_running()
participant1.health.status
participant1.resources.resource_limits()
participant1.resources.set_resource_limits(participant1.resources.resource_limits().copy(maxInflightValidationRequests = Some(NonNegativeInt.tryCreate(100))))
participant1.resources.resource_limits()
// 秘密鍵の書き出し（既定では許されない）
val fp = participant1.keys.secret.list().head.publicKey.fingerprint
participant1.keys.secret.download(fp)
// repair コマンド（既定では使えない）
participant1.repair.purge(participant1.synchronizers.list_connected().head.synchronizerAlias, Seq.empty)
