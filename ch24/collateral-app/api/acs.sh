#!/bin/bash
# 使い方: api/acs.sh <JSON API の URL> <party>  → その party に見える担保管理アプリのコントラクトを1行ずつ
source api/env.sh
OFF=$(curl -s $1/v2/state/ledger-end | jq .offset)
echo "ledger-end: $OFF"
jq -n --arg party "$2" --argjson off "$OFF" '{
  activeAtOffset: $off,
  eventFormat: {
    filtersByParty: { ($party): { cumulative: [ { identifierFilter: { WildcardFilter: { value: { includeCreatedEventBlob: false } } } } ] } },
    verbose: true
  }
}' | curl -s -X POST $1/v2/state/active-contracts -H 'Content-Type: application/json' -d @- \
| jq -r '.[] | .contractEntry.JsActiveContract.createdEvent
  | "\(.templateId | split(":")[1:] | join(":")) \(.contractId[0:20])… \(.createArgument | del(.custodian, .owner, .pledgee, .agent) | tostring)"'
