#!/bin/bash
# 担保権者に見える PledgeRequest を、作られたときのパッケージ（templateId の先頭）と引数つきで1行ずつ出す
# 使い方: api/pledge-requests.sh
source api/env.sh
OFF=$(curl -s $P2/v2/state/ledger-end | jq .offset)
jq -n --arg party "$PLEDGEE" --arg tid "$PKG:Collateral.Pledge:PledgeRequest" --argjson off "$OFF" '{
  activeAtOffset: $off,
  eventFormat: { filtersByParty: { ($party): { cumulative: [ { identifierFilter: { TemplateFilter: { value: { templateId: $tid, includeCreatedEventBlob: false } } } } ] } }, verbose: true }
}' | curl -s -X POST $P2/v2/state/active-contracts -H 'Content-Type: application/json' -d @- \
| jq -c '.[] | .contractEntry.JsActiveContract.createdEvent | {package: .templateId[0:12], representativePackageId: .representativePackageId[0:12], contractId: .contractId[0:20], createArgument: (.createArgument | del(.pledgee, .owner))}'
