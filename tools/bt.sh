#!/bin/bash
# ビルドしてからテストする（ビルドの成否とテストの成否を分けて表示する）
# 使い方: collateral-app 直下で bt.sh [dpm test の追加引数...]
export PATH="$HOME/.dpm/bin:$PATH"
echo "\$ dpm build"
BL=$(mktemp "${TMPDIR:-/tmp}/build.XXXXXX"); dpm build > $BL 2>&1; be=$?
grep -E 'Created \.daml|error|ERROR|warning' $BL | sed -e 's/\x1b\[[0-9;]*m//g'
echo "[dpm build exit $be]"
if [ $be -ne 0 ]; then echo "----- dpm build の出力全文 -----"; cat $BL; exit $be; fi
echo "\$ cd test && dpm test $*"
cd test && dpm test "$@"; te=$?
echo "[dpm test exit $te]"
exit $te
