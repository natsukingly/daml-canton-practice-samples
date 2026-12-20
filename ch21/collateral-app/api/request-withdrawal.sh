#!/bin/bash
# 保有者が participant1 から、担保に入っている資産の引き出しを依頼する（WithdrawalRequest を作る）
# 使い方: api/request-withdrawal.sh <担保中の Asset の contractId>
source api/env.sh
jq -n --arg tid "$PKG:Collateral.Pledge:WithdrawalRequest" --arg asset "$1" --arg owner "$OWNER" --arg pledgee "$PLEDGEE" '{
  commands: {
    commands: [ { CreateCommand: { templateId: $tid, createArguments: { owner: $owner, pledgee: $pledgee, assetCid: $asset } } } ],
    commandId: ("withdraw-" + (now | tostring)),
    userId: "owner",
    actAs: [ $owner ]
  }
}' | curl -s -X POST $P1/v2/commands/submit-and-wait-for-transaction -H 'Content-Type: application/json' -d @- | events
