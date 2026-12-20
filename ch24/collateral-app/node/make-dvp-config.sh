#!/bin/bash
# 第24章の DvP を2台の participant で流すための設定ファイルを作る（Bank は participant2）
eval "$(node/parties.sh)"
BANK=$(curl -s localhost:5023/v2/parties | jq -r '.partyDetails[] | select(.isLocal) | .party' | grep '^Bank::')
jq -n --arg c "$CUSTODIAN" --arg o "$OWNER" --arg p "$PLEDGEE" --arg a "$AGENT" --arg b "$BANK" '{
  default_participant: {host: "localhost", port: 5011},
  participants: { participant1: {host: "localhost", port: 5011}, participant2: {host: "localhost", port: 5021} },
  party_participants: {($c): "participant1", ($o): "participant1", ($p): "participant2", ($a): "participant2", ($b): "participant2"}
}' > node/participants-dvp.json
jq -n --arg c "$CUSTODIAN" --arg o "$OWNER" --arg p "$PLEDGEE" --arg a "$AGENT" --arg b "$BANK" \
  '{custodian: $c, bank: $b, owner: $o, pledgee: $p, agent: $a}' > node/parties-dvp.json
