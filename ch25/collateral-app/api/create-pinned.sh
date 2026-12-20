#!/bin/bash
# templateId をパッケージ ID で固定して PledgeRequest を作る（古いクライアントが v1 を名指しする場合）
# 使い方: api/create-pinned.sh <パッケージID> <pledgeId> [deadline]
source api/env.sh
jq -n --arg tid "$1:Collateral.Pledge:PledgeRequest" --arg p "$PLEDGEE" --arg o "$OWNER" --arg id "$2" --arg dl "${3:-}" '{
  commands: {
    commands: [ { CreateCommand: { templateId: $tid, createArguments: ({ pledgee: $p, owner: $o, pledgeId: $id, instrumentId: "JGB-2Y", minAmount: "10" } + (if $dl == "" then {} else {deadline: $dl} end)) } } ],
    commandId: ("request-" + $id), userId: "pledgee", actAs: [ $p ]
  }
}' | curl -s -X POST $P2/v2/commands/submit-and-wait-for-transaction -H 'Content-Type: application/json' -d @- \
| jq -r 'if .transaction then (.transaction.events[] | to_entries[0] | "\(.key) package=\(.value.templateId[0:12]) \(.value.templateId | split(":")[1:] | join(":")) \(.value.contractId[0:20])…") else "\(.code // "-") \(.cause // .)" end'
