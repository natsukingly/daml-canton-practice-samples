#!/bin/bash
# participant ごとの ledger-end と、各 party に見える担保管理アプリのコントラクト数（テンプレート別）を出す
source api/env.sh
for pp in "participant1 $P1 $OWNER" "participant2 $P2 $PLEDGEE"; do
  set -- $pp
  echo "$1 ledger-end=$(curl -s $2/v2/state/ledger-end | jq .offset)"
  api/acs.sh $2 $3 | tail -n +2 | awk '{print "  " $1}' | sort | uniq -c
done
