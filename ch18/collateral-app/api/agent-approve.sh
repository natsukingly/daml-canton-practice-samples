#!/bin/bash
# 代行者が participant2 から委任状の AgentApproveWithdrawal を行使して、引き出しを承認する
# 使い方: api/agent-approve.sh <CollateralAgent の contractId> <WithdrawalRequest の contractId> [disclosedContracts の JSON ファイル]
source api/env.sh
DISCLOSED=$( [ -n "$3" ] && cat "$3" || echo '[]' )
jq -n --arg tid "$PKG:Collateral.Agent:CollateralAgent" --arg cid "$1" --arg req "$2" --arg agent "$AGENT" --argjson disclosed "$DISCLOSED" '{
  commands: {
    commands: [ { ExerciseCommand: { templateId: $tid, contractId: $cid, choice: "AgentApproveWithdrawal", choiceArgument: { requestCid: $req } } } ],
    commandId: ("approve-" + (now | tostring)),
    userId: "agent",
    actAs: [ $agent ],
    disclosedContracts: $disclosed
  }
}' | curl -s -w "\nHTTP %{http_code}\n" -X POST $P2/v2/commands/submit-and-wait-for-transaction -H 'Content-Type: application/json' -d @- \
| { read -r body; read -r status; if [ "$status" = "HTTP 200" ]; then echo "$body" | events; else echo "$body" | jq -c '{code, cause}'; fi; echo "$status"; }
