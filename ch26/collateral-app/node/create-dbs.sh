#!/bin/bash
# 第22章の PostgreSQL コンテナ（b2run-pqs-pg）に、4ノード分の DB を作る
for d in b2_sequencer1 b2_mediator1 b2_participant1 b2_participant2; do
  docker exec b2run-pqs-pg psql -U pqs -d pqs -c "create database $d"
done
docker exec b2run-pqs-pg psql -U pqs -d pqs -c '\l b2_*'
