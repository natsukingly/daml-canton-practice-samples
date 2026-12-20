#!/bin/bash
# 保有者が participant1 から、担保の依頼を断る（RejectPledge）。templateId の先頭を選んで送る
# 使い方: api/reject-pledge.sh <templateId の先頭（#collateral-app-main またはパッケージ ID）> <pledgeId>
source api/env.sh
cid=$(api/cid.sh $P1 $OWNER Collateral.Pledge:PledgeRequest ".pledgeId == \"$2\"")
jq -n --arg tid "$1:Collateral.Pledge:PledgeRequest" --arg cid "$cid" --arg owner "$OWNER" '{ commands: {
  commands: [ { ExerciseCommand: { templateId: $tid, contractId: $cid, choice: "RejectPledge", choiceArgument: {} } } ],
  commandId: ("reject-" + (now | tostring)), userId: "owner", actAs: [ $owner ] } }' \
| curl -s -X POST $P1/v2/commands/submit-and-wait-for-transaction -H 'Content-Type: application/json' -d @- \
| jq -r 'if .transaction then (.transaction.events[] | to_entries[0] | "\(.key) package=\(.value.templateId[0:12]) \(.value.templateId | split(":")[1:] | join(":"))") else "\(.code // "-") \(.cause // .)" end'
