#!/bin/bash
# 担保権者が participant2 から、保有者に担保の差し入れを依頼する（PledgeRequest を作る）
# 使い方: api/request-pledge.sh <pledgeId> <銘柄> <最低数量>
source api/env.sh
jq -n --arg tid "$PKG:Collateral.Pledge:PledgeRequest" --arg p "$PLEDGEE" --arg o "$OWNER" --arg id "$1" --arg inst "$2" --arg min "$3" '{
  commands: {
    commands: [ { CreateCommand: { templateId: $tid, createArguments: { pledgee: $p, owner: $o, pledgeId: $id, instrumentId: $inst, minAmount: $min } } } ],
    commandId: ("request-" + $id), userId: "pledgee", actAs: [ $p ]
  }
}' | curl -s -X POST $P2/v2/commands/submit-and-wait-for-transaction -H 'Content-Type: application/json' -d @- | events
