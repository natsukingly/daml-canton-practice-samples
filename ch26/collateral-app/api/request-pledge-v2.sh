#!/bin/bash
# v2 の PledgeRequest を、期限（deadline）つきで作る。templateId はパッケージ名で書くので、いちばん新しい v2 が選ばれる
# 使い方: api/request-pledge-v2.sh <pledgeId> <銘柄> <最低数量> <期限 例: 2026-01-01T00:00:00Z>
source api/env.sh
jq -n --arg tid "$PKG:Collateral.Pledge:PledgeRequest" --arg p "$PLEDGEE" --arg o "$OWNER" --arg id "$1" --arg inst "$2" --arg min "$3" --arg dl "$4" '{
  commands: {
    commands: [ { CreateCommand: { templateId: $tid, createArguments: { pledgee: $p, owner: $o, pledgeId: $id, instrumentId: $inst, minAmount: $min, deadline: $dl } } } ],
    commandId: ("request-" + $id), userId: "pledgee", actAs: [ $p ]
  }
}' | curl -s -X POST $P2/v2/commands/submit-and-wait-for-transaction -H 'Content-Type: application/json' -d @- \
| jq -r 'if .transaction then (.transaction.events[] | to_entries[0] | "\(.key) package=\(.value.templateId[0:12]) \(.value.templateId | split(":")[1:] | join(":")) \(.value.contractId[0:20])…") else "\(.code // "-") \(.cause // .)" end'
