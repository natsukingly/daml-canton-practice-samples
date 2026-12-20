#!/bin/bash
# 担保権者が participant2 から、指定したコントラクトの開示用データ（createdEventBlob）を取り出す
# 使い方: api/disclose.sh <contractId>...  → disclosedContracts にそのまま入れられる JSON の配列
# 開示に使う2つのテンプレートに TemplateFilter で絞り、includeCreatedEventBlob: true で blob を付けさせる
source api/env.sh
OFF=$(curl -s $P2/v2/state/ledger-end | jq .offset)
jq -n --arg party "$PLEDGEE" --arg pkg "$PKG" --argjson off "$OFF" '{
  activeAtOffset: $off,
  eventFormat: { filtersByParty: { ($party): { cumulative: [
    "Collateral.Asset:Asset", "Collateral.Pledge:WithdrawalRequest"
    | { identifierFilter: { TemplateFilter: { value: { templateId: ($pkg + ":" + .), includeCreatedEventBlob: true } } } } ] } } }
}' | curl -s -X POST $P2/v2/state/active-contracts -H 'Content-Type: application/json' -d @- \
| jq --arg ids "$*" '[ .[] | .contractEntry.JsActiveContract as $a | $a.createdEvent
    | select(.contractId as $c | ($ids | split(" ") | index($c)))
    | { templateId, contractId, createdEventBlob, synchronizerId: $a.synchronizerId } ]'
