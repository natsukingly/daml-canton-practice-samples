#!/bin/bash
# 担保権者が participant2 から、引き出しの依頼を承認する（ApproveWithdrawal）
# 使い方: api/approve-withdrawal.sh <WithdrawalRequest の contractId>
source api/env.sh
jq -n --arg tid "$PKG:Collateral.Pledge:WithdrawalRequest" --arg cid "$1" --arg p "$PLEDGEE" '{
  commands: {
    commands: [ { ExerciseCommand: { templateId: $tid, contractId: $cid, choice: "ApproveWithdrawal", choiceArgument: {} } } ],
    commandId: ("approve-" + (now | tostring)), userId: "pledgee", actAs: [ $p ]
  }
}' | curl -s -X POST $P2/v2/commands/submit-and-wait-for-transaction -H 'Content-Type: application/json' -d @- | events
