# JSON Ledger API を curl で叩くときの共通設定（source api/env.sh）
P1=http://localhost:5013   # participant1（保管機関・保有者）
P2=http://localhost:5023   # participant2（担保権者・代行者）
PKG="#collateral-app-main" # templateId はパッケージ名で書く（#<パッケージ名>:<モジュール>:<テンプレート>）
eval "$(node/parties.sh)"  # CUSTODIAN, OWNER, PLEDGEE, AGENT
# 取引の結果からイベントを1行ずつ取り出す（種類 テンプレート contractId の先頭）
events() { jq -r '.transaction.events[] | to_entries[0] | "\(.key) \(.value.templateId | split(":")[1:] | join(":")) \(.value.contractId[0:20])… \(.value.exerciseResult // "" | tostring)"'; }
