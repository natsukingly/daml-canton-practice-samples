#!/bin/bash
# 代行者が participant2 から委任状の AgentValuate を行使し、担保の評価額を受け取る
# 使い方: api/agent-valuate.sh <CollateralAgent の contractId> <Asset の contractId> <単価> [readAs にする party]
source api/env.sh
jq -n --arg tid "$PKG:Collateral.Agent:CollateralAgent" --arg cid "$1" --arg asset "$2" --arg price "$3" \
      --arg agent "$AGENT" --arg readAs "${4:-}" '{
  commands: {
    commands: [ { ExerciseCommand: { templateId: $tid, contractId: $cid, choice: "AgentValuate", choiceArgument: { assetCid: $asset, price: $price } } } ],
    commandId: ("valuate-" + (now | tostring)),
    userId: "agent",
    actAs: [ $agent ],
    readAs: (if $readAs == "" then [] else [ $readAs ] end)
  },
  transactionFormat: {
    eventFormat: { filtersByParty: { ($agent): { cumulative: [ { identifierFilter: { WildcardFilter: { value: { includeCreatedEventBlob: false } } } } ] } }, verbose: true },
    transactionShape: "TRANSACTION_SHAPE_LEDGER_EFFECTS"
  }
}' | curl -s -w "\nHTTP %{http_code}\n" -X POST $P2/v2/commands/submit-and-wait-for-transaction -H 'Content-Type: application/json' -d @- \
| { read -r body; read -r status; if [ "$status" = "HTTP 200" ]; then echo "$body" | events; else echo "$body" | jq -c '{code, cause}'; fi; echo "$status"; }
