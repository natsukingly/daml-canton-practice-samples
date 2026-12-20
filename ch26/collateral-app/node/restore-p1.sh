#!/bin/bash
# participant1 の DB を作り直して、バックアップ（backup/b2_participant1.dump）から戻す。ノードは止めてから流す
docker exec b2run-pqs-pg psql -U pqs -d pqs -c "drop database b2_participant1" -c "create database b2_participant1"
docker exec -i b2run-pqs-pg pg_restore -U pqs -d b2_participant1 --no-owner < backup/b2_participant1.dump; echo "[pg_restore exit $?]"
docker exec b2run-pqs-pg psql -U pqs -d b2_participant1 -Atc "select count(*) from information_schema.tables where table_schema = 'public'" | sed 's/^/public スキーマのテーブル数: /'
