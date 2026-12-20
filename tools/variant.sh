#!/bin/bash
# 使い方: variant.sh <章 例: ch04> <変更名> <作業ディレクトリ(collateral-app からの相対, 例: test または .)> <コマンド文字列>
# chNN/collateral-app を作業用の一時ディレクトリ（既定は $TMPDIR/collateral-variants）に複製し、variants/chNN/<変更名>/ 以下のファイルを上書きしてからコマンドを流す。
# 記録先: logs/chNN/variant-<変更名>.txt（先頭に差分を付ける）
B=$(cd "$(dirname "$0")/.." && pwd)
S=${VARIANT_WORK:-${TMPDIR:-/tmp}/collateral-variants}
ch="$1"; name="$2"; sub="$3"; cmd="$4"
W="$S/$ch-$name"
mkdir -p "$W"
if [ -d "$W/collateral-app" ]; then mv "$W/collateral-app" "$S/.old-$ch-$name-$(date +%s)"; fi
rsync -a --exclude .daml "$B/$ch/collateral-app/" "$W/collateral-app/"
log="$B/logs/$ch/variant-$name.txt"; mkdir -p "$(dirname "$log")"
export PATH="$HOME/.dpm/bin:$PATH"
{
  echo "# 変更: variants/$ch/$name を $ch/collateral-app に上書きした複製で実行"
  echo "# 差分:"
  (cd "$B/variants/$ch/$name" && find . -type f | sort | while read f; do diff -u "$B/$ch/collateral-app/$f" "$f" | sed -e "s#$B/##" ; done)
  rsync -a "$B/variants/$ch/$name/" "$W/collateral-app/"
  echo "# cwd: collateral-app/$sub"
  echo "\$ $cmd"
  (cd "$W/collateral-app/$sub" && bash -c "$cmd") 2>&1
  echo "[exit $?]"
} > "$log"
cat "$log"
