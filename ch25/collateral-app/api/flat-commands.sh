#!/bin/bash
# 失敗例：commands を1段包まずに送る（旧版の書き方）
source api/env.sh
jq -n --arg tid "$PKG:Collateral.Agent:CollateralAgent" --arg p "$PLEDGEE" --arg a "$AGENT" '{
  commands: [ { CreateCommand: { templateId: $tid, createArguments: { pledgee: $p, agent: $a } } } ],
  commandId: "flat-1", userId: "pledgee", actAs: [ $p ]
}' | curl -s -w "\nHTTP %{http_code}\n" -X POST $P2/v2/commands/submit-and-wait-for-transaction -H 'Content-Type: application/json' -d @-
