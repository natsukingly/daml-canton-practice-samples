#!/bin/bash
# 使い方: api/cid.sh <JSON API の URL> <party> <Module:Template> [createArgument に対する jq の条件]
# 条件に合うコントラクトの contractId を1行ずつ出す（例: api/cid.sh $P1 $OWNER Collateral.Asset:Asset '.lock != null'）
source api/env.sh
OFF=$(curl -s $1/v2/state/ledger-end | jq .offset)
jq -n --arg party "$2" --arg tid "$PKG:$3" --argjson off "$OFF" '{
  activeAtOffset: $off,
  eventFormat: { filtersByParty: { ($party): { cumulative: [ { identifierFilter: { TemplateFilter: { value: { templateId: $tid, includeCreatedEventBlob: false } } } } ] } }, verbose: true }
}' | curl -s -X POST $1/v2/state/active-contracts -H 'Content-Type: application/json' -d @- \
| jq -r ".[] | .contractEntry.JsActiveContract.createdEvent | select(.createArgument | ${4:-true}) | .contractId"
