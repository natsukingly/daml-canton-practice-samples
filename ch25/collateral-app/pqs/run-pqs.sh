#!/bin/bash
# participant1（保有者側）の台帳を PQS で PostgreSQL に写す
#   --pipeline-ledger-start Oldest       ：台帳で取り出せる最も古い取引から取り込む（既定の Latest は起動時点の有効なコントラクトだけを取り込み、それ以前の履歴は入らない）
#   --pipeline-datasource TransactionTreeStream：exercise の履歴も取り込む（既定の TransactionStream では exercises() が空）
dpm pqs pipeline ledger postgres-document \
  --pipeline-datasource TransactionTreeStream \
  --pipeline-ledger-start Oldest \
  --source-ledger-host localhost --source-ledger-port 5011 \
  --target-postgres-host localhost --target-postgres-port 55432 --target-postgres-database pqs \
  --target-postgres-username pqs --target-postgres-password pqs
