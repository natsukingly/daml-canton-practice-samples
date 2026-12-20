#!/bin/bash
# 保有者の ACS を、Asset に絞って JSON のまま1件だけ表示する
source api/env.sh
OFF=$(curl -s $P1/v2/state/ledger-end | jq .offset)
jq -n --arg party "$OWNER" --arg tid "$PKG:Collateral.Asset:Asset" --argjson off "$OFF" '{
  activeAtOffset: $off,
  eventFormat: {
    filtersByParty: { ($party): { cumulative: [ { identifierFilter: { TemplateFilter: { value: { templateId: $tid, includeCreatedEventBlob: false } } } } ] } },
    verbose: true
  }
}' | curl -s -X POST $P1/v2/state/active-contracts -H 'Content-Type: application/json' -d @- | jq '.[0]'
