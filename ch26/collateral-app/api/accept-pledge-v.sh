#!/bin/bash
# accept-pledge.sh と同じ操作で、イベントのパッケージ（templateId の先頭12文字）も出す。失敗したらエラーコードと原因を出す
# 使い方: api/accept-pledge-v.sh <PledgeRequest の contractId> <Asset の contractId>
source api/env.sh
jq -n --arg tid "$PKG:Collateral.Pledge:PledgeRequest" --arg cid "$1" --arg asset "$2" --arg owner "$OWNER" '{
  commands: {
    commands: [ { ExerciseCommand: { templateId: $tid, contractId: $cid, choice: "AcceptPledge", choiceArgument: { assetCid: $asset } } } ],
    commandId: ("accept-" + (now | tostring)), userId: "owner", actAs: [ $owner ]
  }
}' | curl -s -X POST $P1/v2/commands/submit-and-wait-for-transaction -H 'Content-Type: application/json' -d @- \
| jq -r 'if .transaction then (.transaction.events[] | to_entries[0] | "\(.key) package=\(.value.templateId[0:12]) \(.value.templateId | split(":")[1:] | join(":")) \(.value.contractId[0:20])…") else "\(.code // "-") \(.cause // .)" end'
