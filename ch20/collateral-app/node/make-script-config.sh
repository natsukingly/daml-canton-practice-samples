#!/bin/bash
# Daml Script を2台の participant に向けて流すための設定ファイルを作る
#   node/participants.json：party ごとに送り先の participant を決める
#   node/parties.json     ：NodeInit:initializeOnNodes に渡す4者
eval "$(node/parties.sh)"
jq -n --arg c "$CUSTODIAN" --arg o "$OWNER" --arg p "$PLEDGEE" --arg a "$AGENT" '{
  default_participant: {host: "localhost", port: 5011},
  participants: {
    participant1: {host: "localhost", port: 5011},
    participant2: {host: "localhost", port: 5021}
  },
  party_participants: {($c): "participant1", ($o): "participant1", ($p): "participant2", ($a): "participant2"}
}' > node/participants.json
jq -n --arg c "$CUSTODIAN" --arg o "$OWNER" --arg p "$PLEDGEE" --arg a "$AGENT" \
  '{custodian: $c, owner: $o, pledgee: $p, agent: $a}' > node/parties.json
