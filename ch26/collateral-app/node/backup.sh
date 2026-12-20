#!/bin/bash
# 4ノードの DB を、動かしたまま pg_dump のカスタム形式で書き出す（backup/ は .gitignore 対象）
mkdir -p backup
for d in b2_participant1 b2_participant2 b2_mediator1 b2_sequencer1; do
  docker exec b2run-pqs-pg pg_dump -U pqs -Fc $d > backup/$d.dump
done
ls -l backup | awk 'NR>1 {print $5, $9}'
docker exec -i b2run-pqs-pg pg_restore -l < backup/b2_participant1.dump | grep -c "TABLE DATA" | sed 's/^/b2_participant1.dump の TABLE DATA の数: /'
