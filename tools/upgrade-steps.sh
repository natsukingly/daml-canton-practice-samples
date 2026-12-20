#!/bin/bash
# 第25章の失敗例用：collateral-app 直下で流す
#  1. main（v1）をビルド
#  2. main-v2 を upgrades: 付きでビルド（コンパイラによる互換性の検査）。エラーと警告の要点だけを抜き出して表示
#  3. upgrades: を外して main-v2 をビルドし直し、upgrade-check --both で検査（ビルドの検査とは別に）
S=$(mktemp -d "${TMPDIR:-/tmp}/upgrade.XXXXXX")
(cd main && dpm build > $S/u1.txt 2>&1) || { cat $S/u1.txt; exit 1; }
echo "\$ cd main-v2 && dpm build   # daml.yaml に upgrades: ../main/.daml/dist/collateral-app-main-0.0.1.dar"
(cd main-v2 && dpm build > $S/u2.txt 2>&1); be=$?
sed -e 's/\x1b\[[0-9;]*m//g' $S/u2.txt | grep -E '(Severity|error type checking|warning while|The upgraded|appears in package|Field |Upgrade this|Disable this|difference|Expression is|Name .* differ|ERROR: Creation)'
echo "[dpm build exit $be]"
echo "\$ (upgrades: を外して main-v2 をビルドし直す)"
sed -i '' '/^upgrades:/d' main-v2/daml.yaml
(cd main-v2 && dpm build > $S/u3.txt 2>&1); echo "[dpm build exit $?]"
echo "\$ dpm upgrade-check --both main/.daml/dist/collateral-app-main-0.0.1.dar main-v2/.daml/dist/collateral-app-main-0.0.2.dar"
dpm upgrade-check --both main/.daml/dist/collateral-app-main-0.0.1.dar main-v2/.daml/dist/collateral-app-main-0.0.2.dar 2>&1 \
  | grep -v -E 'DEBUG|lineage of package-name (daml-|ghc-)' | sed -e 's/^[0-9:.]* \[main\] //'
echo "[upgrade-check exit ${PIPESTATUS[0]}]"
