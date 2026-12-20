#!/bin/bash
# JSON Ledger API の /v2/parties から、このノードにホストされた party の ID を取り出して環境変数の形で出す
# 使い方: eval "$(node/parties.sh)"   → CUSTODIAN, OWNER（participant1）、PLEDGEE, AGENT（participant2）
for p in 5013 5023; do
  curl -s localhost:$p/v2/parties | jq -r '.partyDetails[] | select(.isLocal) | .party' \
  | grep -E '^(Custodian|Owner|Pledgee|Agent)::' \
  | awk -F'::' '{ print toupper($1) "=" $0 }'
done
