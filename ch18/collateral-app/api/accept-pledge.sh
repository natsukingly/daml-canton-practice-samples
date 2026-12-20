#!/bin/bash
# 保有者が participant1 から、担保の依頼（PledgeRequest）に資産を指定して応じる（AcceptPledge）
# 使い方: api/accept-pledge.sh <PledgeRequest の contractId> <Asset の contractId>
source api/env.sh
jq -n --arg tid "$PKG:Collateral.Pledge:PledgeRequest" --arg cid "$1" --arg asset "$2" --arg owner "$OWNER" '{
  commands: {
    commands: [ { ExerciseCommand: { templateId: $tid, contractId: $cid, choice: "AcceptPledge", choiceArgument: { assetCid: $asset } } } ],
    commandId: ("accept-" + (now | tostring)),
    userId: "owner",
    actAs: [ $owner ]
  }
}' | curl -s -X POST $P1/v2/commands/submit-and-wait-for-transaction -H 'Content-Type: application/json' -d @- | events
