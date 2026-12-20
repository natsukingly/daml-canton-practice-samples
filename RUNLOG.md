# 教科書2 サンプル「担保管理アプリ」実行記録（第2〜26章）

実行日：2026-12-12。実行環境：macOS 15.2（arm64）、JDK Zulu 17.0.6、dpm（`dpm --version` は 1.1.4-snapshot-20261120.217.0.v2e3d92d）、SDK 3.8.0（damlc・daml-script 3.8.1、Canton 3.8.0）。第15章以降のノードは Canton 3.8.1（タールボール）を JDK Temurin 21.0.13.1 で動かした。見出しに（2026-12-13）とある項目は、その日に追加で取った記録。

読み方

- 各項目の「# cwd:」は作業ディレクトリ（`book2-sample/` はこのリポジトリのルート）、「$」の行が流したコマンド、「[exit N]」が終了コード。出力はログファイルからそのまま貼った。置き換えたのは、端末の色の制御文字の除去と、長い絶対パスの短縮（`<book2-sample>` はこのリポジトリのルート、`<book2-env>` は Canton・JDK・Maven を置いた環境のフォルダで本文の `~/canton-book2` に当たる、`<複製>/collateral-app` は失敗例のために一時フォルダに作った複製、`<scratchpad>` は一時フォルダ、`~` はホームディレクトリ）だけ。
- `bt.sh` は `dpm build`（Created の行と警告・エラーだけを抜き出して表示）→ `cd test && dpm test` を順に流す補助スクリプト（tools/bt.sh）。ビルドが失敗したときは dpm build の出力全文を続けて表示する。
- 「失敗例」は、その章のスナップショットを scratchpad に複製し、variants/<章>/<名前>/ のファイルを上書きして流したもの。ログの先頭に差分（diff -u）がある。
- party の接尾辞（`Owner-9b3970be` など）とパッケージ ID は、ソースや実行順で変わる。読者の手元の値とは一致しない。
- 失敗の発生時点（ビルド時か実行時か）は、`[dpm build exit N]` と `[dpm test exit N]` で判定できる。一覧は DESIGN.md の「ビルド時と実行時の失敗の実測一覧」。

## 第2章 開発環境とプロジェクト作成

スナップショット：`ch02/collateral-app/`

### 環境（Apple Silicon、JDK、Rosetta、jq）

JAVA_HOME は空のまま、以降の build/test/sandbox はすべて動いた。damlc 3.8.1 は x86_64 なので Rosetta 2 が要る。

```text
# cwd: book2-sample/ch02
$ uname -m; sw_vers -productVersion; java -version 2>&1; echo "JAVA_HOME=[$JAVA_HOME]"; file ~/.dpm/cache/components/damlc/3.8.1/damlc-dist-dpm/damlc | sed "s#$HOME#~#"; arch -x86_64 /usr/bin/true && echo "Rosetta 2: 使える"; which jq; jq --version
arm64
15.2
openjdk version "17.0.6" 2023-01-17 LTS
OpenJDK Runtime Environment Zulu17.40+19-CA (build 17.0.6+10-LTS)
OpenJDK 64-Bit Server VM Zulu17.40+19-CA (build 17.0.6+10-LTS, mixed mode, sharing)
JAVA_HOME=[]
~/.dpm/cache/components/damlc/3.8.1/damlc-dist-dpm/damlc: Mach-O 64-bit executable x86_64
Rosetta 2: 使える
/usr/bin/jq
jq-1.6-159-apple-gcff5336-dirty
[exit 0]
```
（全文: logs/ch02/00-env.txt）

### SDK 3.8.0 の取得

dpm install は既定の SDK も 3.8.0 に切り替える（実行前は 3.6.4）。取り込まれる部品は damlc・daml-script・codegen が 3.8.1、canton-open-source・scribe(PQS)・daml-shell が 3.8.0。

```text
# cwd: （任意。プロジェクトの外）
$ dpm install 3.8.0
resolving sdk version...
resolved to 3.8.0
pulling sdk component daml-shell 3.8.0...
pulling sdk component damlc 3.8.1...
pulling sdk component scribe 3.8.0...
pulling sdk component upgrade-check 3.8.1...
pulling sdk component canton-open-source 3.8.0...
pulling sdk component codegen 3.8.1...
pulling sdk component daml-new 3.8.1...
pulling sdk component daml-script 3.8.1...
pulling sdk component dpm 1.1.3...
Successfully installed SDK 3.8.0
[exit 0]
# 所要時間: 約2分9秒（time の real）。実行前の dpm は 1.0.22、既定 SDK は 3.6.4 だった。実行後、既定 SDK が 3.8.0 に切り替わった
```
（全文: logs/ch02/00-install.txt）

### 公開されている版の一覧（末尾）

2026-12-12 時点で 3.8 系は 3.8.0 だけ。ネットワークのタグ（mainnet/testnet/devnet/latest）は 3.7.6 に付いている。

```text
# cwd: book2-sample/ch02
$ dpm version --all | tail -8
   3.7.3                                            
   3.7.4                                            
   3.7.5                                            
   3.7.6    (3.7, devnet, latest, mainnet, testnet) 
   3.5.4                                            
   3.5.12                                           
   3.6.4    (3.6)                                   
 * 3.8.0                                            
[exit 0]
```
（全文: logs/ch02/00-version-all.txt）

### dpm の版と有効な SDK

dpm --version は 1.1.4-snapshot-20261120… と出る（install のログは dpm 1.1.3 を取り込んだと表示）。表示どおりに載せ、版の食い違いは付録Aで扱う。

```text
# cwd: book2-sample/ch02
$ dpm --version; dpm version; dpm version --active
version: 1.1.4-snapshot-20261120.217.0.v2e3d92d
build: 2e3d92d
buildDate: 2e3d92d
   3.5.4  
   3.5.12 
   3.6.4  
 * 3.8.0  
3.8.0
[exit 0]
```
（全文: logs/ch02/01-version.txt）

### プロジェクト作成

```text
# cwd: book2-sample/ch02
$ dpm new collateral-app
Created a new project in "collateral-app" based on the template "skeleton".
[exit 0]
```
（全文: logs/ch02/02-new.txt）

### 作られるファイル

ルートの multi-package.yaml に sdk-version: 3.8.0、main/ と test/ の2パッケージ。.gitignore は `/.daml` と `/log` だけで、main/.daml・test/.daml は無視されない（ルートに固定したパターンのため）。

```text
# cwd: book2-sample/ch02
$ find collateral-app -type f | sort
collateral-app/.dlint.yaml
collateral-app/.gitattributes
collateral-app/.gitignore
collateral-app/main/daml.yaml
collateral-app/main/daml/Main.daml
collateral-app/multi-package.yaml
collateral-app/test/daml.yaml
collateral-app/test/daml/Test.daml
[exit 0]
```
（全文: logs/ch02/03-tree.txt）

### ビルド（ルートで dpm build）

ルートでは `dpm build --all` と解釈され、main → test の順にビルドされる。

```text
# cwd: book2-sample/ch02/collateral-app
$ dpm build
Interpreting as `dpm build --all`, since a multi-package.yaml was found at <book2-sample>/ch02/collateral-app but no daml.yaml was found.
Running multi-package build of all packages in <book2-sample>/ch02/collateral-app.

2026-12-12 05:53:43.28 [INFO]  [multi-package build] 
Building <book2-sample>/ch02/collateral-app/main

2026-12-12 05:53:44.90 [INFO]  [build] 
Compiling collateral-app-main to a DAR.

2026-12-12 05:53:45.73 [INFO]  [build] 
Created .daml/dist/collateral-app-main-0.0.1.dar

2026-12-12 05:53:45.76 [INFO]  [multi-package build] 
Building <book2-sample>/ch02/collateral-app/test

2026-12-12 05:54:03.03 [INFO]  [build] 
Compiling collateral-app-test to a DAR.

2026-12-12 05:54:04.01 [INFO]  [build] 
Created .daml/dist/collateral-app-test-0.0.1.dar
[exit 0]
```
（全文: logs/ch02/04-build.txt）

### ルートで dpm test → 失敗

ルートは package ではないので dpm test は終了コード1。

```text
# cwd: book2-sample/ch02/collateral-app
$ dpm test
daml test: Not in package.
[exit 1]
```
（全文: logs/ch02/05-test-root.txt）

### test/ で dpm test

3.8 の dpm test は、成功時にテスト名ごとの行もカバレッジ表も出さない（旧版の `daml/Setup.daml:setup: ok, …` 形式は出ない）。

```text
# cwd: book2-sample/ch02/collateral-app/test
$ dpm test
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 1 passed
daml/Test.daml: 1 test passed
[exit 0]
```
（全文: logs/ch02/06-test.txt）

### dpm test --all

--show-coverage を付けないと --all でも表示は変わらない。

```text
# cwd: book2-sample/ch02/collateral-app/test
$ dpm test --all
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 1 passed
daml/Test.daml: 1 test passed
[exit 0]
```
（全文: logs/ch02/07-test-all.txt）

### dpm test --show-coverage（--all なし）

--all なしでは External（main 側）が 0 defined になる。--all 付きは第13章。

```text
# cwd: book2-sample/ch02/collateral-app/test
$ dpm test --show-coverage
Running tests (collateral-app-test) ...
Modules internal to this package:
- Internal templates
  0 defined
  0 (100.0%) created
  internal templates never created: 0
- Internal template choices
  0 defined
  0 (100.0%) exercised
  internal template choices never exercised: 0
- Internal interface implementations
  0 defined
    0 internal interfaces
    0 external interfaces
- Internal interface choices
  0 defined
  0 (100.0%) exercised
  internal interface choices never exercised: 0
```
（先頭 20 行。全文: logs/ch02/08-test-cov.txt）

### ルートから DAML_PACKAGE で test を指定

```text
# cwd: book2-sample/ch02/collateral-app
$ DAML_PACKAGE=test dpm test
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 1 passed
daml/Test.daml: 1 test passed
[exit 0]
```
（全文: logs/ch02/09-test-env.txt）

### DAR の中身

75行の一覧。本文には先頭とパッケージ一覧の数行だけを使う想定。

```text
# cwd: book2-sample/ch02/collateral-app
$ dpm inspect-dar main/.daml/dist/collateral-app-main-0.0.1.dar
DAR archive contains the following files:

collateral-app-main-0.0.1-99542cba4e396fb9d14376cb8ece1d949680e6a99115fc166cea3f98422043d4/collateral-app-main-0.0.1-99542cba4e396fb9d14376cb8ece1d949680e6a99115fc166cea3f98422043d4.dalf
collateral-app-main-0.0.1-99542cba4e396fb9d14376cb8ece1d949680e6a99115fc166cea3f98422043d4/daml-prim-c83d32184fae5c5f81be2790dd0fe76c34f1cf76ab76df3c1b7d06965b610a5a.dalf
collateral-app-main-0.0.1-99542cba4e396fb9d14376cb8ece1d949680e6a99115fc166cea3f98422043d4/daml-prim-DA-Exception-ArithmeticError-ee33fb70918e7aaa3d3fc44d64a399fb2bf5bcefc54201b1690ecd448551ba88.dalf
collateral-app-main-0.0.1-99542cba4e396fb9d14376cb8ece1d949680e6a99115fc166cea3f98422043d4/daml-prim-DA-Exception-AssertionFailed-6da1f43a10a179524e840e7288b47bda213339b0552d92e87ae811e52f59fc0e.dalf
collateral-app-main-0.0.1-99542cba4e396fb9d14376cb8ece1d949680e6a99115fc166cea3f98422043d4/daml-prim-DA-Exception-GeneralError-f181cd661f7af3a60bdaae4b0285a2a67beb55d6910fc8431dbae21a5825ec0f.dalf
collateral-app-main-0.0.1-99542cba4e396fb9d14376cb8ece1d949680e6a99115fc166cea3f98422043d4/daml-prim-DA-Exception-PreconditionFailed-91e167fa7a256f21f990c526a0a0df840e99aeef0e67dc1f5415b0309486de74.dalf
collateral-app-main-0.0.1-99542cba4e396fb9d14376cb8ece1d949680e6a99115fc166cea3f98422043d4/daml-prim-DA-Internal-Erased-0e4a572ab1fb94744abb02243a6bbed6c78fc6e3c8d3f60c655f057692a62816.dalf
collateral-app-main-0.0.1-99542cba4e396fb9d14376cb8ece1d949680e6a99115fc166cea3f98422043d4/daml-prim-DA-Internal-NatSyn-e5411f3d75f072b944bd88e652112a14a3d409c491fd9a51f5f6eede6d3a3348.dalf
```
（先頭 12 行。全文: logs/ch02/10-inspect-dar.txt）

### main パッケージの ID

ひな形のままの main の ID。第3章以降はソースが変わるので ID も変わる。

```text
# cwd: book2-sample/ch02/collateral-app
$ dpm inspect-dar --json main/.daml/dist/collateral-app-main-0.0.1.dar | jq '.main_package_id'
"99542cba4e396fb9d14376cb8ece1d949680e6a99115fc166cea3f98422043d4"
[exit 0]
```
（全文: logs/ch02/11-inspect-dar-json.txt）

### LF の版

3.8 の既定は Daml-LF 2.3。旧版の `--target=2.3` の節は不要になった。

```text
# cwd: book2-sample/ch02/collateral-app
$ dpm damlc inspect main/.daml/dist/collateral-app-main-0.0.1.dar | head -3
package 99542cba4e396fb9d14376cb8ece1d949680e6a99115fc166cea3f98422043d4
daml-lf 2.3
metadata collateral-app-main-0.0.1
[exit 0]
```
（全文: logs/ch02/12-damlc-inspect-lf.txt）

### プロジェクト内での有効な版

```text
# cwd: book2-sample/ch02/collateral-app
$ dpm version --active; cd test && dpm version --active
3.8.0
3.8.0
[exit 0]
```
（全文: logs/ch02/13-version-active-in-project.txt）

### （2026-12-13）JDK 21（book2-env/node/env.sh）での dpm test と dpm script

第14章のスナップショットで、env.sh を読んだシェルから dpm test（21本すべて成功）と dpm script --ide-ledger を流した。

```text
# cwd: book2-sample/ch14/collateral-app
$ java -version 2>&1 | head -1; echo "JAVA_HOME=${JAVA_HOME/#$HOME/~}"; dpm build 2>&1 | grep Created; cd test && dpm test 2>&1 | grep -E "Test Summary|failed|passed"; echo "[dpm test exit ${PIPESTATUS[0]}]"; dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --ide-ledger --script-name Test.Fixtures:allocateParties 2>&1 | grep -v CoordinatedShutdown; echo "[dpm script exit ${PIPESTATUS[0]}]"
openjdk version "21.0.13.1" 2026-11-17 LTS
JAVA_HOME=<book2-env>/dist/jdk-21.0.13.1+2/Contents/Home
Test Summary (collateral-app-test): 21 passed
daml/Init.daml: 1 test passed
daml/Test/AgentTest.daml: 2 tests passed
daml/Test/AssetTest.daml: 2 tests passed
daml/Test/DisclosureTest.daml: 2 tests passed
daml/Test/FailureTest.daml: 6 tests passed
daml/Test/Fixtures.daml: 1 test passed
daml/Test/KeysTest.daml: 2 tests passed
daml/Test/PledgeTest.daml: 5 tests passed
[dpm test exit 0]
Test.Fixtures:allocateParties SUCCESS
[dpm script exit 0]
[exit 0]
```
（全文: logs/ch02/14-jdk21-test-script.txt）

### （2026-12-13）dpm test が起動する java

env.sh のシェルでは、dpm test が起動する java は env.sh の JDK 21（PATH の先頭）。

```text
# cwd: book2-sample/ch14/collateral-app/test
$ (dpm test > /dev/null 2>&1 &); for i in $(seq 1 60); do J=$(pgrep -fl "java" | grep -v grep | grep -E "script|daml" | head -1); [ -n "$J" ] && break; sleep 1; done; echo "$J" | sed -E "s#^([0-9]+) ([^ ]+/bin/java).*#dpm test が起動した java: \2#" | sed "s#$HOME#~#"; wait
dpm test が起動した java: <book2-env>/dist/jdk-21.0.13.1+2/Contents/Home/bin/java
[exit 0]
```
（全文: logs/ch02/15-jdk21-which-java.txt）

### （2026-12-13）dpm の公式インストーラ（一時 HOME）

既存の ~/.dpm を変えないよう HOME を一時ディレクトリにした。インストーラは get.digitalasset.com/install/latest の版（この日は 3.8.0）の SDK の部品を dpm と一緒に入れる。実行前後で既存の ~/.dpm/dpm-config.yaml と ~/.dpm/bin は変わっていない。

```text
# 既存の ~/.dpm を変えないよう、HOME を一時ディレクトリ <dpm-home> にして公式の手順を流した
# curl の進捗表示の行は除いた
$ curl https://get.digitalasset.com/install/install.sh | sh
Determining latest SDK version...
Latest SDK version is 3.8.0
Downloading SDK https://artifactregistry.googleapis.com/download/v1/projects/da-images/locations/europe/repositories/public-generic/files/dpm-sdk:3.8.0:dpm-3.8.0-darwin-arm64.tar.gz:download?alt=media. This may take a while.
Extracting SDK release tarball.
bootstrapping into "<dpm-home>/.dpm/cache/sdk"
pulling sdk component codegen 3.8.1...
pulling sdk component daml-new 3.8.1...
pulling sdk component daml-script 3.8.1...
pulling sdk component daml-shell 3.8.0...
pulling sdk component damlc 3.8.1...
pulling sdk component scribe 3.8.0...
pulling sdk component upgrade-check 3.8.1...
pulling sdk component canton-open-source 3.8.0...
pulling sdk component dpm 1.1.3...
Please add "<dpm-home>/.dpm/bin" to your PATH
successfully bootstrapped bundle
Successfully installed Dpm.
[exit 0]
$ ls ~/.dpm ~/.dpm/bin; ~/.dpm/bin/dpm --version; ~/.dpm/bin/dpm version
<dpm-home>/.dpm:
bin
cache
dpm-config.yaml
<dpm-home>/.dpm/bin:
dpm
version: 1.1.4-snapshot-20261120.217.0.v2e3d92d
build: 2e3d92d
buildDate: 2e3d92d
 * 3.8.0 
[exit 0]
```
（全文: logs/ch02/16-dpm-installer.txt）

### （2026-12-13）インストーラの後の dpm install 3.8.0 と版の一覧

3.8.0 が入った後の dpm install 3.8.0 は部品を取り込まずに完了する。OCI のタグ（latest・mainnet など）は引き続き 3.7.6。

```text
# HOME は 16-dpm-installer.txt と同じ一時ディレクトリ <dpm-home>。date: 2026-12-13 14:13
$ dpm install 3.8.0
resolving sdk version...
resolved to 3.8.0
Successfully installed SDK 3.8.0
[exit 0]
$ dpm version --active
3.8.0
[exit 0]
$ dpm version --all | tail -8
   3.6.4    (3.6)                                   
   3.7.0                                            
   3.7.1                                            
   3.7.3                                            
   3.7.4                                            
   3.7.5                                            
   3.7.6    (3.7, devnet, latest, mainnet, testnet) 
 * 3.8.0                                            
[exit 0]
$ curl -sS https://get.digitalasset.com/install/latest; echo
3.8.0

[exit 0]
```
（全文: logs/ch02/17-dpm-install-after-installer.txt）

### （2026-12-13）PATH に ~/.dpm/bin を足す

```text
# HOME は 16-dpm-installer.txt と同じ一時ディレクトリ <dpm-home>（シェルの設定ファイルには書かず、このシェルだけで確かめた）
$ export PATH="$HOME/.dpm/bin:$PATH"; which dpm; dpm version --active
<dpm-home>/.dpm/bin/dpm
3.8.0
[exit 0]
```
（全文: logs/ch02/18-dpm-path.txt）

### Node.js・npm・Docker を含む版の確認（book2-env の記録の写し）

```text
# 出どころ: book2-env/logs/01-sdk.log の先頭ブロック（2026-12-12 の環境疎通、book2-env/RUNLOG-env.md 01-sdk）をそのまま写した。第2章 2.3 の2つ目の版確認
$ date; uname -m; sw_vers -productVersion; dpm --version; dpm version --active; java -version; node -v; npm -v; docker version --format "{{.Server.Version}}"; docker info --format "mem={{.MemTotal}} cpus={{.NCPU}}"
Sat Dec 12 14:55:56 JST 2026
arm64
15.2
version: 1.1.4-snapshot-20261120.217.0.v2e3d92d
build: 2e3d92d
buildDate: 2e3d92d
3.8.0
openjdk version "17.0.6" 2023-01-17 LTS
OpenJDK Runtime Environment Zulu17.40+19-CA (build 17.0.6+10-LTS)
OpenJDK 64-Bit Server VM Zulu17.40+19-CA (build 17.0.6+10-LTS, mixed mode, sharing)
v22.23.5
10.9.9
29.8.2
mem=10416644096 cpus=10
```
（全文: logs/ch02/19-env-node-docker.txt）

## 第3章 テンプレートとコントラクト

スナップショット：`ch03/collateral-app/`

### ビルド

```text
# cwd: book2-sample/ch03/collateral-app
$ dpm build
Interpreting as `dpm build --all`, since a multi-package.yaml was found at <book2-sample>/ch03/collateral-app but no daml.yaml was found.
Running multi-package build of all packages in <book2-sample>/ch03/collateral-app.

2026-12-12 05:58:50.85 [INFO]  [multi-package build] 
Building <book2-sample>/ch03/collateral-app/main

2026-12-12 05:58:52.41 [INFO]  [build] 
Compiling collateral-app-main to a DAR.

2026-12-12 05:58:53.25 [INFO]  [build] 
Created .daml/dist/collateral-app-main-0.0.1.dar

2026-12-12 05:58:53.27 [INFO]  [multi-package build] 
Building <book2-sample>/ch03/collateral-app/test

2026-12-12 05:58:59.89 [INFO]  [build] 
Compiling collateral-app-test to a DAR.

2026-12-12 05:59:00.87 [INFO]  [build] 
Created .daml/dist/collateral-app-test-0.0.1.dar
[exit 0]
```
（全文: logs/ch03/01-build.txt）

### テスト

```text
# cwd: book2-sample/ch03/collateral-app/test
$ dpm test
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 1 passed
daml/Test/AssetTest.daml: 1 test passed
[exit 0]
```
（全文: logs/ch03/02-test.txt）

### 失敗例1：ensure 違反（数量 0）→ 実行時

ビルドは通り（exit 0）、dpm test で `PreconditionFailed` になる。

```text
# 変更: variants/ch03/ensure-zero を ch03/collateral-app に上書きした複製で実行
# 差分:
--- ch03/collateral-app/./test/daml/Test/AssetTest.daml	2026-12-12 14:58:45
+++ ./test/daml/Test/AssetTest.daml	2026-12-12 14:59:16
@@ -14,7 +14,7 @@
       custodian
       owner
       instrumentId = "JGB-10Y"
-      amount       = 100.0
+      amount       = 0.0
 
   found <- queryContractId custodian assetCid
   case found of
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
File:    
  <複製>/collateral-app/test/daml/Test/AssetTest.daml
Hidden:   no
Range:    8:1-8:11
Source:   Script: issueAsset
Severity: DsError
Message: 
Script execution failed on commit at Test.AssetTest:12:15:
  Failed with status: UNHANDLED_EXCEPTION/DA.Exception.PreconditionFailed:PreconditionFailed: Template precondition violated: Asset {custodian = 'Custodian-d4d95138', owner = 'Owner-9b3970be', instrumentId = "JGB-10Y", amount = 0.0}
  Using Canton Error Category InvalidGivenCurrentSystemStateOther

Ledger time: 1970-01-01T00:00:00Z

Partial transaction:
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 1 failed, 0 passed
Failed tests (passing tests omitted):
daml/Test/AssetTest.daml: 1 test failed: issueAsset
[dpm test exit 1]
[exit 1]
```
（全文: logs/ch03/variant-ensure-zero.txt）

### 失敗例2：型の誤り（数量に文字列）→ ビルド時

dpm build が exit 1。

```text
# 変更: variants/ch03/type-error を ch03/collateral-app に上書きした複製で実行
# 差分:
--- ch03/collateral-app/./test/daml/Test/AssetTest.daml	2026-12-12 14:58:45
+++ ./test/daml/Test/AssetTest.daml	2026-12-12 14:59:16
@@ -14,7 +14,7 @@
       custodian
       owner
       instrumentId = "JGB-10Y"
-      amount       = 100.0
+      amount       = "100"
 
   found <- queryContractId custodian assetCid
   case found of
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
daml/Test/AssetTest.daml:17:22: error:
ERROR: Creation of DAR file failed.
[dpm build exit 1]
daml/Test/AssetTest.daml:17:22: error:
    • Couldn't match expected type ‘Numeric 10’ with actual type ‘Text’
    • In the ‘amount’ field of a record
ERROR: Creation of DAR file failed.
[exit 1]
```
（差分のあとは `^(#|\$|\[|daml/|    •|ERROR)` に合う行だけを抜いたもの。全文: logs/ch03/variant-type-error.txt）

### 失敗例3：フィールドの書き忘れ → ビルド時

```text
# 変更: variants/ch03/missing-field を ch03/collateral-app に上書きした複製で実行
# 差分:
--- ch03/collateral-app/./test/daml/Test/AssetTest.daml	2026-12-12 14:58:45
+++ ./test/daml/Test/AssetTest.daml	2026-12-12 14:59:16
@@ -14,7 +14,6 @@
       custodian
       owner
       instrumentId = "JGB-10Y"
-      amount       = 100.0
 
   found <- queryContractId custodian assetCid
   case found of
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
daml/Test/AssetTest.daml:13:15: error:
ERROR: Creation of DAR file failed.
[dpm build exit 1]
daml/Test/AssetTest.daml:13:15: error:
    • Constructor ‘Asset’ does not have the required strict field(s): amount
    • In the first argument of ‘createCmd’, namely
ERROR: Creation of DAR file failed.
[exit 1]
```
（差分のあとは `^(#|\$|\[|daml/|    •|ERROR)` に合う行だけを抜いたもの。全文: logs/ch03/variant-missing-field.txt）

## 第4章 signatory と認可

スナップショット：`ch04/collateral-app/`

### ビルドとテスト

以降の `bt.sh` は `dpm build`（Created の行と警告・エラーだけを抜粋）→ `cd test && dpm test` を順に流す補助スクリプト。

```text
# cwd: book2-sample/ch04/collateral-app
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 1 passed
daml/Test/AssetTest.daml: 1 test passed
[dpm test exit 0]
[exit 0]
```
（全文: logs/ch04/01-build-test.txt）

### 失敗例1：保管機関だけで作成 → 実行時（権限不足）

submitMustFail を submit に戻したもの。ビルドは通り、`missing authorization from 'Owner-…'`。

```text
# 変更: variants/ch04/submit-custodian-only を ch04/collateral-app に上書きした複製で実行
# 差分:
--- ch04/collateral-app/./test/daml/Test/AssetTest.daml	2026-12-12 15:00:44
+++ ./test/daml/Test/AssetTest.daml	2026-12-12 15:01:20
@@ -16,7 +16,7 @@
         amount       = 100.0
 
   -- 保管機関だけでは作れない（owner の同意が足りない）
-  submitMustFail custodian do
+  submit custodian do
     createCmd asset
 
   -- 2者の権限をそろえて提出すると作れる
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
File:    
  <複製>/collateral-app/test/daml/Test/AssetTest.daml
Hidden:   no
Range:    8:1-8:11
Source:   Script: issueAsset
Severity: DsError
Message: 
Script execution failed on commit at Test.AssetTest:19:3:
  0: create of Collateral.Asset:Asset@3bac759fc5b4730b215fade8c98c40f63c90d17d42f62c1cf894f7fffa791add at DA.Internal.Prelude:380:23
     failed due to a missing authorization from 'Owner-9b3970be'

Ledger time: 1970-01-01T00:00:00Z

Partial transaction:
  Sub-transactions:
     0
     └─> 'Custodian-d4d95138' and 'Owner-9b3970be' create Collateral.Asset:Asset@3bac759fc5b4730b215fade8c98c40f63c90d17d42f62c1cf894f7fffa791add
                                                   with
                                                     custodian = 'Custodian-d4d95138';
                                                     owner = 'Owner-9b3970be';
```
（先頭 40 行。全文: logs/ch04/variant-submit-custodian-only.txt）

### 失敗例2：signatory に Text を書く → ビルド時

`No instance for (IsParties Text)`。

```text
# 変更: variants/ch04/signatory-text を ch04/collateral-app に上書きした複製で実行
# 差分:
--- ch04/collateral-app/./main/daml/Collateral/Asset.daml	2026-12-12 15:00:44
+++ ./main/daml/Collateral/Asset.daml	2026-12-12 15:01:20
@@ -9,5 +9,5 @@
     instrumentId : Text     -- 銘柄
     amount       : Decimal  -- 数量
   where
-    signatory custodian, owner
+    signatory custodian, instrumentId
     ensure amount > 0.0
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
daml/Collateral/Asset.daml:12:26: error:
ERROR: Creation of DAR file failed.
[dpm build exit 1]
daml/Collateral/Asset.daml:12:26: error:
    • No instance for (IsParties Text)
        arising from a use of ‘toParties’
    • In the expression: toParties (instrumentId)
      In the first argument of ‘concat’, namely
        ‘[toParties (instrumentId), toParties (custodian)]’
      In the expression:
        concat [toParties (instrumentId), toParties (custodian)]
ERROR: Creation of DAR file failed.
[exit 1]
```
（差分のあとは `^(#|\$|\[|daml/|    •|      |ERROR)` に合う行だけを抜いたもの。全文: logs/ch04/variant-signatory-text.txt）

## 第5章 choice と状態遷移

スナップショット：`ch05/collateral-app/`

### ビルドとテスト

main は前回のビルドから変わっていないので Created の行が test だけになっている。

```text
# cwd: book2-sample/ch05/collateral-app
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 2 passed
daml/Test/AssetTest.daml: 2 tests passed
[dpm test exit 0]
[exit 0]
```
（全文: logs/ch05/01-build-test.txt）

### debug の値は dpm test には出ない

`debug value` を1行足した複製。dpm test の表示は成功時と同じ。

```text
# 変更: variants/ch05/debug-value を ch05/collateral-app に上書きした複製で実行
# 差分:
--- ch05/collateral-app/./test/daml/Test/AssetTest.daml	2026-12-12 15:02:15
+++ ./test/daml/Test/AssetTest.daml	2026-12-12 15:02:34
@@ -45,6 +45,7 @@
   -- 評価（nonconsuming）：同じ資産がそのまま残る
   value <- submit owner do
     exerciseCmd assetCid Valuate with price = 0.98
+  debug value
   assertMsg "評価額が98であること" (value == 98.0)
   stillActive <- queryContractId owner assetCid
   assertMsg "評価のあとも元の資産が残っていること" (isSome stillActive)
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 2 passed
daml/Test/AssetTest.daml: 2 tests passed
[dpm test exit 0]
[exit 0]
```
（全文: logs/ch05/variant-debug-value-test.txt）

### debug の値の見方：dpm script --ide-ledger

`[DA.Internal.Prelude:557]: 98.0` の形で出る。本文の手順はこちらにする。

```text
# 変更: variants/ch05/debug-value を ch05/collateral-app に上書きした複製で実行
# 差分:
--- ch05/collateral-app/./test/daml/Test/AssetTest.daml	2026-12-12 15:02:15
+++ ./test/daml/Test/AssetTest.daml	2026-12-12 15:02:34
@@ -45,6 +45,7 @@
   -- 評価（nonconsuming）：同じ資産がそのまま残る
   value <- submit owner do
     exerciseCmd assetCid Valuate with price = 0.98
+  debug value
   assertMsg "評価額が98であること" (value == 98.0)
   stillActive <- queryContractId owner assetCid
   assertMsg "評価のあとも元の資産が残っていること" (isSome stillActive)
# cwd: collateral-app/.
$ dpm build >/dev/null 2>&1; echo '[dpm build exit '$?']'; cd test && dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --ide-ledger --script-name Test.AssetTest:splitMergeValuate
[dpm build exit 0]
[DA.Internal.Prelude:557]: 98.0
Test.AssetTest:splitMergeValuate SUCCESS
[INFO] [12/12/2026 15:03:50.947] [RunnerMain-pekko.actor.default-dispatcher-8] [CoordinatedShutdown(pekko://RunnerMain)] Running CoordinatedShutdown with reason [ActorSystemTerminateReason]
[exit 0]
```
（全文: logs/ch05/variant-debug-value-script.txt）

### 失敗例1：元の数量以上を分割 → 実行時（choice 内の assertMsg）

```text
# 変更: variants/ch05/split-too-much を ch05/collateral-app に上書きした複製で実行
# 差分:
--- ch05/collateral-app/./test/daml/Test/AssetTest.daml	2026-12-12 15:02:15
+++ ./test/daml/Test/AssetTest.daml	2026-12-12 15:04:59
@@ -66,5 +66,6 @@
     exerciseCmd mergedCid Split with splitAmount = 10.0
 
   -- 元の数量以上は分割できない（choice の中の assertMsg で止まる）
-  submitMustFail owner do
+  submit owner do
     exerciseCmd mergedCid Split with splitAmount = 100.0
+  pure ()
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
File:    
  <複製>/collateral-app/test/daml/Test/AssetTest.daml
Hidden:   no
Range:    34:1-34:18
Source:   Script: splitMergeValuate
Severity: DsError
Message: 
Script execution failed on commit at Test.AssetTest:69:3:
  Failed with status: UNHANDLED_EXCEPTION/DA.Exception.AssertionFailed:AssertionFailed: 分割する数量は0より大きく、元の数量より小さくする
  Using Canton Error Category InvalidGivenCurrentSystemStateOther

Ledger time: 1970-01-01T00:00:00Z

Partial transaction:
  Failed exercise (unknown source):
    exercises Split on #3:3 (Collateral.Asset:Asset@7592fa780269823c6ce44b7a84363f793a243ff62086c4d71a29ecb1842db50f)
    with
      splitAmount = 100.0000000000
  Sub-transactions:
     0
     └─> 'Owner-1df42503' exercises Split on #3:3 (Collateral.Asset:Asset@7592fa780269823c6ce44b7a84363f793a243ff62086c4d71a29ecb1842db50f)
                          with
                            splitAmount = 100.0000000000

Committed transactions: 
  TX 0 1970-01-01T00:00:00Z (Test.AssetTest:38:15)
```
（先頭 45 行。全文: logs/ch05/variant-split-too-much.txt）

### 参考：最終行を submit にすると型が合わずビルドで落ちる

Script () の最後の文が () 以外を返すため。失敗例1は末尾に `pure ()` を足して回避した。

```text
# 変更: variants/ch05/split-too-much を ch05/collateral-app に上書きした複製で実行
# 差分:
--- ch05/collateral-app/./test/daml/Test/AssetTest.daml	2026-12-12 15:02:15
+++ ./test/daml/Test/AssetTest.daml	2026-12-12 15:04:23
@@ -66,5 +66,5 @@
     exerciseCmd mergedCid Split with splitAmount = 10.0
 
   -- 元の数量以上は分割できない（choice の中の assertMsg で止まる）
-  submitMustFail owner do
+  submit owner do
     exerciseCmd mergedCid Split with splitAmount = 100.0
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
daml/Test/AssetTest.daml:70:5: error:
    • Possible Daml-specific reason for the following type error:
ERROR: Creation of DAR file failed.
[dpm build exit 1]
daml/Test/AssetTest.daml:70:5: error:
    • Possible Daml-specific reason for the following type error:
    • Couldn't match type ‘(ContractId Asset, ContractId Asset)’
    • In a stmt of a 'do' block:
ERROR: Creation of DAR file failed.
[exit 1]
```
（差分のあとは `^(#|\$|\[|daml/|    •|ERROR)` に合う行だけを抜いたもの。全文: logs/ch05/variant-split-too-much-noreturn.txt）

### 失敗例2：保管機関（controller でない）が分割 → 実行時（権限不足）

controller でない者の行使は「controller ではない」ではなく `missing authorization from 'Owner-…'` として出る。

```text
# 変更: variants/ch05/custodian-split を ch05/collateral-app に上書きした複製で実行
# 差分:
--- ch05/collateral-app/./test/daml/Test/AssetTest.daml	2026-12-12 15:02:15
+++ ./test/daml/Test/AssetTest.daml	2026-12-12 15:04:23
@@ -62,7 +62,7 @@
   assertMsg "統合後の数量が100であること" (fmap (.amount) merged == Some 100.0)
 
   -- 保管機関は controller ではないので分割できない
-  submitMustFail custodian do
+  submit custodian do
     exerciseCmd mergedCid Split with splitAmount = 10.0
 
   -- 元の数量以上は分割できない（choice の中の assertMsg で止まる）
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
```
（先頭 20 行。全文: logs/ch05/variant-custodian-split.txt）

### 失敗例3：DA.Optional を import しない → ビルド時

```text
# 変更: variants/ch05/no-optional-import を ch05/collateral-app に上書きした複製で実行
# 差分:
--- ch05/collateral-app/./test/daml/Test/AssetTest.daml	2026-12-12 15:02:15
+++ ./test/daml/Test/AssetTest.daml	2026-12-12 15:02:34
@@ -1,7 +1,6 @@
 module Test.AssetTest where
 
 import Daml.Script
-import DA.Optional (isNone, isSome)
 import Collateral.Asset
 
 -- 保管機関と保有者の2者がそろって資産を作る
$ <book2-sample>/tools/bt.sh
$ dpm build
daml/Test/AssetTest.daml:49:35: error:
daml/Test/AssetTest.daml:55:38: error:
  error, called at compiler/damlc/lib/DA/Cli/Damlc.hs:1134:44 in compilerZSdamlcZSdamlc-lib:DA.Cli.Damlc
[dpm build exit 1]
daml/Test/AssetTest.daml:49:35: error:
    Variable not in scope: isSome : Optional Asset -> Bool
daml/Test/AssetTest.daml:55:38: error:
    Variable not in scope: isNone : Optional Asset -> Bool
  error, called at compiler/damlc/lib/DA/Cli/Damlc.hs:1134:44 in compilerZSdamlcZSdamlc-lib:DA.Cli.Damlc
[exit 1]
```
（差分のあとは `(error|not in scope|^\$|^\[)` に合う行だけを抜いたもの。全文: logs/ch05/variant-no-optional-import.txt）

## 第6章 observer と可視性

スナップショット：`ch06/collateral-app/`

### 想定外：choice 名 Lock とフィールド名 lock の衝突 → ビルド時

大文字小文字だけが違う choice とフィールドは Daml-LF の型検査で衝突する。choice 名を Pledge に変えた。

```text
$ <book2-sample>/tools/bt.sh
$ dpm build
[dpm build exit 1]
name collision between choice Collateral.Asset:Asset.Lock and field Collateral.Asset:Asset.lock
[exit 1]
```
（差分のあとは `(collision|^\$|^\[)` に合う行だけを抜いたもの。全文: logs/ch06/note-choice-Lock-vs-field-lock.txt）

### ビルドとテスト

```text
# cwd: book2-sample/ch06/collateral-app
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 4 passed
daml/Test/AssetTest.daml: 2 tests passed
daml/Test/PledgeTest.daml: 2 tests passed
[dpm test exit 0]
[exit 0]
```
（全文: logs/ch06/01-build-test.txt）

### 失敗例：observer を外す → 実行時（可視性）

照会では見えず（テストの期待を「見えない」に変えてある）、Release で `not visible to the reading parties`。

```text
# 変更: variants/ch06/no-observer を ch06/collateral-app に上書きした複製で実行
# 差分:
--- ch06/collateral-app/./main/daml/Collateral/Asset.daml	2026-12-12 15:05:57
+++ ./main/daml/Collateral/Asset.daml	2026-12-12 15:06:44
@@ -20,7 +20,6 @@
     lock         : Optional PledgeLock -- 担保に入っていれば Some
   where
     signatory custodian, owner
-    observer fmap (.pledgee) lock
     ensure amount > 0.0
 
     -- 数量を2つに分ける。元の資産はアーカイブされ、2件が新しく作られる
--- ch06/collateral-app/./test/daml/Test/PledgeTest.daml	2026-12-12 15:05:57
+++ ./test/daml/Test/PledgeTest.daml	2026-12-12 15:06:44
@@ -26,9 +26,9 @@
   lockedCid <- submit owner do
     exerciseCmd assetCid Pledge with pledgee; pledgeId = "PLEDGE-001"
 
-  -- ロック後は observer になった担保権者から見える
+  -- observer が無いので、ロック後も担保権者からは見えない
   after <- query @Asset pledgee
-  assertMsg "ロック後は担保権者から1件見えること" (length after == 1)
+  assertMsg "ロック後も担保権者から見えないこと" (null after)
 
   -- 担保権者が担保から外す
   releasedCid <- submit pledgee do
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
File:    
  <複製>/collateral-app/test/daml/Test/PledgeTest.daml
Hidden:   no
Range:    9:1-9:15
Source:   Script: lockAndRelease
Severity: DsError
Message: 
Script execution failed on commit at Test.PledgeTest:34:18:
  Attempt to fetch or exercise a contract not visible to the reading parties.
  Contract: 
    #1:1 (Collateral.Asset:Asset@823a1803536cf0c1bb6f8eb67f58a60ac8fa1625ed4b9b3237dd88e614968807)
  actAs: 'Pledgee-9cefe94d'
```
（先頭 45 行。全文: logs/ch06/variant-no-observer.txt）

## 第7章 提案・承諾パターン

スナップショット：`ch07/collateral-app/`

### ビルドとテスト

```text
# cwd: book2-sample/ch07/collateral-app
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 5 passed
daml/Test/AssetTest.daml: 2 tests passed
daml/Test/PledgeTest.daml: 3 tests passed
[dpm test exit 0]
[exit 0]
```
（全文: logs/ch07/01-build-test.txt）

### 失敗例1：保有者だけで Pledge → 実行時

```text
# 変更: variants/ch07/owner-pledge-alone を ch07/collateral-app に上書きした複製で実行
# 差分:
--- ch07/collateral-app/./test/daml/Test/PledgeTest.daml	2026-12-12 15:07:29
+++ ./test/daml/Test/PledgeTest.daml	2026-12-12 15:08:02
@@ -62,7 +62,7 @@
       lock         = None
 
   -- 保有者だけでは担保に入れられない（担保権者の権限が足りない）
-  submitMustFail owner do
+  submit owner do
     exerciseCmd assetCid Pledge with pledgee; pledgeId = "PLEDGE-001"
 
   requestCid <- submit pledgee do
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
File:    
  <複製>/collateral-app/test/daml/Test/PledgeTest.daml
Hidden:   no
Range:    51:1-51:25
Source:   Script: pledgeeSignatureRequired
Severity: DsError
Message: 
Script execution failed on commit at Test.PledgeTest:65:3:
  0: exercise of Pledge in Collateral.Asset:Asset@d99151682368b55b68cfa0c45e056624b8c2bc1b84f318f2f4d604a57c2b99b8 at DA.Internal.Prelude:380:23
     failed due to a missing authorization from 'Pledgee-9cefe94d'

Ledger time: 1970-01-01T00:00:00Z

Partial transaction:

```
（先頭 35 行。全文: logs/ch07/variant-owner-pledge-alone.txt）

### 失敗例2：担保中の資産を保管機関＋保有者でアーカイブ → 実行時

第6章のテスト ownerCanArchiveLockedAsset で成功していた操作が、担保権者を signatory にしたことで失敗するようになった。

```text
# 変更: variants/ch07/archive-without-pledgee を ch07/collateral-app に上書きした複製で実行
# 差分:
--- ch07/collateral-app/./test/daml/Test/PledgeTest.daml	2026-12-12 15:07:29
+++ ./test/daml/Test/PledgeTest.daml	2026-12-12 15:08:02
@@ -76,7 +76,7 @@
     exerciseCmd requestCid AcceptPledge with assetCid
 
   -- 第6章ではできたアーカイブが、担保権者の同意なしではできない
-  submitMustFail (actAs custodian <> actAs owner) do
+  submit (actAs custodian <> actAs owner) do
     archiveCmd lockedCid
 
   remaining <- query @Asset pledgee
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
File:    
  <複製>/collateral-app/test/daml/Test/PledgeTest.daml
Hidden:   no
Range:    51:1-51:25
Source:   Script: pledgeeSignatureRequired
Severity: DsError
Message: 
Script execution failed on commit at Test.PledgeTest:79:3:
  0: exercise of Archive in Collateral.Asset:Asset@d99151682368b55b68cfa0c45e056624b8c2bc1b84f318f2f4d604a57c2b99b8 at DA.Internal.Prelude:380:23
     failed due to a missing authorization from 'Pledgee-9cefe94d'

Ledger time: 1970-01-01T00:00:00Z

Partial transaction:

```
（先頭 35 行。全文: logs/ch07/variant-archive-without-pledgee.txt）

### 失敗例3：Pledge の controller を owner だけに戻す → ビルドは通り、実行時に失敗

AcceptPledge（担保権者が signatory）から行使しても、入れ子の Pledge の本体の権限は Asset の signatory＋Pledge の controller だけで、外側の担保権者の権限は引き継がれない。

```text
# 変更: variants/ch07/controller-owner-only を ch07/collateral-app に上書きした複製で実行
# 差分:
--- ch07/collateral-app/./main/daml/Collateral/Asset.daml	2026-12-12 15:07:29
+++ ./main/daml/Collateral/Asset.daml	2026-12-12 15:08:02
@@ -62,7 +62,7 @@
       with
         pledgee  : Party
         pledgeId : Text
-      controller owner, pledgee
+      controller owner
       do
         assertMsg "すでに担保に入っている" (isNone lock)
         create this with lock = Some PledgeLock with pledgee; pledgeId
--- ch07/collateral-app/./test/daml/Test/PledgeTest.daml	2026-12-12 15:07:29
+++ ./test/daml/Test/PledgeTest.daml	2026-12-12 15:08:02
@@ -62,7 +62,7 @@
       lock         = None
 
   -- 保有者だけでは担保に入れられない（担保権者の権限が足りない）
-  submitMustFail owner do
+  submit owner do
     exerciseCmd assetCid Pledge with pledgee; pledgeId = "PLEDGE-001"
 
   requestCid <- submit pledgee do
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
File:    
  <複製>/collateral-app/test/daml/Test/PledgeTest.daml
Hidden:   no
Range:    10:1-10:18
```
（先頭 35 行。全文: logs/ch07/variant-controller-owner-only.txt）

## 第8章 権限の委任

スナップショット：`ch08/collateral-app/`

### ビルドとテスト

AgentTest.daml が「3 tests」なのは、引数を取らない `prepare : Script Scenario` もテストとして実行されるため（第11章で引数付きの関数に移す）。

```text
# cwd: book2-sample/ch08/collateral-app
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 8 passed
daml/Test/AgentTest.daml: 3 tests passed
daml/Test/AssetTest.daml: 2 tests passed
daml/Test/PledgeTest.daml: 3 tests passed
[dpm test exit 0]
[exit 0]
```
（全文: logs/ch08/01-build-test.txt）

### 失敗例1：代行者が readAs なしで承認 → 実行時（可視性）

委任状は見えても、依頼（WithdrawalRequest）が見えない。

```text
# 変更: variants/ch08/agent-without-readas を ch08/collateral-app に上書きした複製で実行
# 差分:
--- ch08/collateral-app/./test/daml/Test/AgentTest.daml	2026-12-12 15:09:29
+++ ./test/daml/Test/AgentTest.daml	2026-12-12 15:10:22
@@ -52,7 +52,7 @@
   -- 代行者だけでは依頼が見えない
   submitMustFail s.agent do
     exerciseCmd roleCid AgentValuate with assetCid = s.lockedCid; price = 0.98
-  submitMustFail s.agent do
+  submit s.agent do
     exerciseCmd roleCid AgentApproveWithdrawal with requestCid = s.withdrawalCid
 
   -- 担保権者の読み取り権限を併せて使うと行使できる
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
File:    
  <複製>/collateral-app/test/daml/Test/AgentTest.daml
Hidden:   no
Range:    47:1-47:24
Source:   Script: agentApprovesWithdrawal
Severity: DsError
Message: 
Script execution failed on commit at Test.AgentTest:55:12:
  Attempt to fetch or exercise a contract not visible to the reading parties.
  Contract: 
    #3:0 (Collateral.Pledge:WithdrawalRequest@10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d)
  actAs: 'Agent-b030232e'
  readAs:
  Disclosed to: 'Owner-03d242ca', 'Pledgee-fa08de96'

```
（先頭 35 行。全文: logs/ch08/variant-agent-without-readas.txt）

### 失敗例2：委任状を通さず代行者が直接 ApproveWithdrawal → 実行時（権限不足）

```text
# 変更: variants/ch08/agent-direct-approve を ch08/collateral-app に上書きした複製で実行
# 差分:
--- ch08/collateral-app/./test/daml/Test/AgentTest.daml	2026-12-12 15:09:29
+++ ./test/daml/Test/AgentTest.daml	2026-12-12 15:10:22
@@ -55,6 +55,10 @@
   submitMustFail s.agent do
     exerciseCmd roleCid AgentApproveWithdrawal with requestCid = s.withdrawalCid
 
+  -- 委任状を通さず、代行者が担保権者の choice を直接行使する
+  submit (actAs s.agent <> readAs s.pledgee) do
+    exerciseCmd s.withdrawalCid ApproveWithdrawal
+
   -- 担保権者の読み取り権限を併せて使うと行使できる
   value <- submit (actAs s.agent <> readAs s.pledgee) do
     exerciseCmd roleCid AgentValuate with assetCid = s.lockedCid; price = 0.98
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
File:    
  <複製>/collateral-app/test/daml/Test/AgentTest.daml
Hidden:   no
Range:    47:1-47:24
Source:   Script: agentApprovesWithdrawal
Severity: DsError
Message: 
Script execution failed on commit at Test.AgentTest:59:3:
```
（先頭 30 行。全文: logs/ch08/variant-agent-direct-approve.txt）

## 第9章 contract key と一意性（独立した keys パッケージ）

スナップショット：`ch09/collateral-app/`

### ビルドとテスト

同じ key の2件目の作成が成功する（key は一意ではない）。

```text
# cwd: book2-sample/ch09/collateral-app
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-keys-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 10 passed
daml/Test/AgentTest.daml: 3 tests passed
daml/Test/AssetTest.daml: 2 tests passed
daml/Test/KeysTest.daml: 2 tests passed
daml/Test/PledgeTest.daml: 3 tests passed
[dpm test exit 0]
[exit 0]
```
（全文: logs/ch09/01-build-test.txt）

### LF の版（keys も main も 2.3）

3.8 では LF の指定なしで key を宣言できる。

```text
# cwd: book2-sample/ch09/collateral-app
$ dpm damlc inspect keys/.daml/dist/collateral-app-keys-0.0.1.dar | head -2; dpm damlc inspect main/.daml/dist/collateral-app-main-0.0.1.dar | head -2
package d7ac36b7863bb9cc4d12724f12ed8b2604fcbd7e00aaed2bc9c90bd96b41206e
daml-lf 2.3
package 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d
daml-lf 2.3
[exit 0]
```
（全文: logs/ch09/02-inspect-keys-lf.txt）

### 失敗例1：maintainer が signatory でない → ビルドは通り、実行時に失敗

旧版 11.2 の「ビルドで分かる」は誤り。3.8.0 でも実行時。

```text
# 変更: variants/ch09/maintainer-not-signatory を ch09/collateral-app に上書きした複製で実行
# 差分:
--- ch09/collateral-app/./keys/daml/Keys/Account.daml	2026-12-12 15:11:30
+++ ./keys/daml/Keys/Account.daml	2026-12-12 15:12:10
@@ -10,7 +10,7 @@
   where
     signatory custodian
     observer owner
-    key (custodian, accountId) : (Party, Text)
+    key (owner, accountId) : (Party, Text)
     maintainer key._1
 
 -- key で口座を引く窓口。reader が自分の権限で fetchByKey と lookupByKey を行う
--- ch09/collateral-app/./test/daml/Test/KeysTest.daml	2026-12-12 15:11:30
+++ ./test/daml/Test/KeysTest.daml	2026-12-12 15:12:10
@@ -16,10 +16,10 @@
     createCmd CollateralAccount with custodian; owner; accountId = "ACC-001"
   assertMsg "別のコントラクトになっていること" (first /= second)
 
-  all <- queryAllByKey @CollateralAccount custodian (custodian, "ACC-001")
+  all <- queryAllByKey @CollateralAccount custodian (owner, "ACC-001")
   assertMsg "同じ key で2件見つかること" (length all == 2)
 
-  one <- queryByKey @CollateralAccount custodian (custodian, "ACC-001")
+  one <- queryByKey @CollateralAccount custodian (owner, "ACC-001")
   assertMsg "queryByKey は1件だけ返すこと" (isSome one)
 
 -- fetchByKey と lookupByKey の違い。lookupByKey は maintainer の権限が要る
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-keys-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
File:    
  <複製>/collateral-app/test/daml/Test/KeysTest.daml
Hidden:   no
Range:    9:1-9:14
```
（先頭 40 行。全文: logs/ch09/variant-maintainer-not-signatory.txt）

### 失敗例2：名義人の lookupByKey → 実行時（maintainer の権限不足）

```text
# 変更: variants/ch09/owner-lookup-submit を ch09/collateral-app に上書きした複製で実行
# 差分:
--- ch09/collateral-app/./test/daml/Test/KeysTest.daml	2026-12-12 15:11:30
+++ ./test/daml/Test/KeysTest.daml	2026-12-12 15:12:10
@@ -39,7 +39,7 @@
   assertMsg "同じ口座が返ること" (foundCid == accountCid)
 
   -- 名義人の lookupByKey は、maintainer（保管機関）の権限が足りずに失敗する
-  submitMustFail owner do
+  submit owner do
     exerciseCmd ownerReader LookupByKey with accountKey = (custodian, "ACC-001")
 
   -- maintainer の lookupByKey は成功し、無い key には None を返す
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-keys-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
File:    
  <複製>/collateral-app/test/daml/Test/KeysTest.daml
Hidden:   no
Range:    27:1-27:15
Source:   Script: fetchAndLookup
Severity: DsError
Message: 
Script execution failed on commit at Test.KeysTest:42:3:
  1: lookup by key of Keys.Account:CollateralAccount@d7ac36b7863bb9cc4d12724f12ed8b2604fcbd7e00aaed2bc9c90bd96b41206e at DA.Internal.Template.Functions:277:18
```
（先頭 30 行。全文: logs/ch09/variant-owner-lookup-submit.txt）

### 失敗例3：maintainer の書き忘れ → ビルド時

```text
# 変更: variants/ch09/no-maintainer を ch09/collateral-app に上書きした複製で実行
# 差分:
--- ch09/collateral-app/./keys/daml/Keys/Account.daml	2026-12-12 15:11:30
+++ ./keys/daml/Keys/Account.daml	2026-12-12 15:12:10
@@ -11,7 +11,6 @@
     signatory custodian
     observer owner
     key (custodian, accountId) : (Party, Text)
-    maintainer key._1
 
 -- key で口座を引く窓口。reader が自分の権限で fetchByKey と lookupByKey を行う
 template AccountReader
$ <book2-sample>/tools/bt.sh
$ dpm build
ERROR: Creation of DAR file failed.
[dpm build exit 1]
    Missing 'maintainer' declaration for given 'key'
ERROR: Creation of DAR file failed.
```
（差分のあとは `(maintainer|^\$|^\[dpm|ERROR)` に合う行だけを抜いたもの。全文: logs/ch09/variant-no-maintainer.txt）

### IDE 台帳の protocol version（既定）

```text
# cwd: book2-sample/ch09/collateral-app/test
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --ide-ledger --script-name Test.KeysTest:duplicateKeys 2>&1 | grep -v CoordinatedShutdown
Test.KeysTest:duplicateKeys SUCCESS
[exit 0]
```
（全文: logs/ch09/03-script-pv-default.txt）

### IDE 台帳の protocol version に 34 を渡す

選べるのは V36・V37・VDev。末尾の [exit 0] は head の終了コードで、dpm script 自体はエラー。

```text
# cwd: book2-sample/ch09/collateral-app/test
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --ide-ledger --ide-ledger-protocol-version 34 --script-name Test.KeysTest:duplicateKeys 2>&1 | grep -v CoordinatedShutdown | head -30
Error: Option --ide-ledger-protocol-version failed when given '34'. Invalid protocol version "34", choose from one of: V36, V37, VDev
Try --help for more information.
[exit 0]
```
（全文: logs/ch09/04-script-pv-invalid.txt）

### V36 / VDev でも同じ結果

VDev も SUCCESS（logs/ch09/05-script-pv-VDev.txt）。

```text
# cwd: book2-sample/ch09/collateral-app/test
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --ide-ledger --ide-ledger-protocol-version V36 --script-name Test.KeysTest:duplicateKeys 2>&1 | grep -v CoordinatedShutdown | head -30
Test.KeysTest:duplicateKeys SUCCESS
[exit 0]
```
（全文: logs/ch09/05-script-pv-V36.txt）

### sandbox（既定）で key のテスト

fetchAndLookup も SUCCESS（logs/ch09/06-sandbox-default-fetchAndLookup.txt）。`--nuck` 付きでも両方 SUCCESS で、差は出なかった（06-sandbox-nuck-*.txt）。

```text
$ dpm sandbox  --dar collateral-app-keys-0.0.1.dar
sandbox listening at ports: 6865(gRPC) and 6864(HTTP)
Canton sandbox is ready.
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.KeysTest:duplicateKeys --ledger-host localhost --ledger-port 6865
Test.KeysTest:duplicateKeys SUCCESS
[dpm script exit 0]
```
（全文: logs/ch09/06-sandbox-default-duplicateKeys.txt）

### 想定外：同じ sandbox でテストを2本続けると party が衝突

allocateParty "Custodian" が実行のたびに同じ接尾辞（Custodian-d4d95138）を作るため、2本目で `Party already exists`。[dpm script exit ] が空なのは記録用のパイプの書き方の誤りで、終了コードは取れていない。

```text
# cwd: book2-sample/ch09/collateral-app（canton のログは scratchpad に出した）
$ dpm sandbox  --dar keys/.daml/dist/collateral-app-keys-0.0.1.dar
sandbox listening at ports: 6865(gRPC) and 6864(HTTP)
Canton sandbox is ready.
$ dpm script --dar test/.daml/dist/collateral-app-test-0.0.1.dar --script-name Test.KeysTest:duplicateKeys --ledger-host localhost --ledger-port 6865
Test.KeysTest:duplicateKeys SUCCESS
[dpm script exit ]
$ dpm script --dar test/.daml/dist/collateral-app-test-0.0.1.dar --script-name Test.KeysTest:fetchAndLookup --ledger-host localhost --ledger-port 6865
Test.KeysTest:fetchAndLookup FAILURE (com.digitalasset.daml.lf.engine.script.Script$FailedCmd: Command AllocateParty failed: INVALID_ARGUMENT: INVALID_ARGUMENT(8,1220f2c6): The submitted request has invalid arguments: Party already exists: party Custodian-d4d95138::1220dce9b771... is already allocated on this node
Daml stacktrace:
allocateParty at 354c3f20ad69eb344be51e1c898ba04aaef51364f852814b27c9f3bddd2d8f02:Test.KeysTest:27)
[dpm script exit ]
```
（全文: logs/ch09/06-sandbox-keys-default-same-ledger.txt）

## 第10章 divulgence と明示的開示

スナップショット：`ch10/collateral-app/`

### ビルドとテスト

```text
# cwd: book2-sample/ch10/collateral-app
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 12 passed
daml/Test/AgentTest.daml: 3 tests passed
daml/Test/AssetTest.daml: 2 tests passed
daml/Test/DisclosureTest.daml: 2 tests passed
daml/Test/KeysTest.daml: 2 tests passed
daml/Test/PledgeTest.daml: 3 tests passed
[dpm test exit 0]
[exit 0]
```
（全文: logs/ch10/01-build-test.txt）

### 失敗例1：divulge されたコントラクトを開示なしで使う → 実行時

代行者は1回目の評価で担保を fetch し、`divulged to (since): 'Agent-…' (5)` と記録される。それでも2回目は `not visible`。

```text
# 変更: variants/ch10/divulged-submit を ch10/collateral-app に上書きした複製で実行
# 差分:
--- ch10/collateral-app/./test/daml/Test/DisclosureTest.daml	2026-12-12 15:14:57
+++ ./test/daml/Test/DisclosureTest.daml	2026-12-12 15:15:16
@@ -44,5 +44,6 @@
   assertMsg "代行者の照会には出ないこと" (visible == None)
 
   -- 2回目：開示なしでは失敗する
-  submitMustFail s.agent do
+  submit s.agent do
     exerciseCmd roleCid AgentValuate with assetCid = s.lockedCid; price = 0.98
+  pure ()
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
[dpm build exit 0]
$ cd test && dpm test 
Script execution failed on commit at Test.DisclosureTest:47:12:
  Attempt to fetch or exercise a contract not visible to the reading parties.
  Contract: 
    #2:3 (Collateral.Asset:Asset@10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d)
  actAs: 'Agent-10743c2b'
  readAs:
  Disclosed to:
    'Agent-10743c2b', 'Owner-4e8f1ba9', 'Pledgee-abcba715',
     └─> 'Agent-10743c2b' exercises AgentValuate on #4:0 (Collateral.Agent:CollateralAgent@10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d)
  │   divulged to (since): 'Pledgee-abcba715' (2)
          │   divulged to (since): 'Agent-10743c2b' (5)
  │   disclosed to (since): 'Agent-10743c2b' (4),
                           pledgee = 'Pledgee-abcba715'; agent = 'Agent-10743c2b'
  │   disclosed to (since): 'Agent-10743c2b' (5),
  └─> 'Agent-10743c2b' exercises AgentValuate on #4:0 (Collateral.Agent:CollateralAgent@10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d)
      │   disclosed to (since): 'Agent-10743c2b' (5),
      └─> 'Pledgee-abcba715' fetches #2:3 (Collateral.Asset:Asset@10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d)
[dpm test exit 1]
```
（差分のあとは `(^#|^\$|^\[dpm|failed on commit|not visible|Contract:|#2:3 \(|actAs|readAs|Disclosed to|'Agent|divulged to)` に合う行だけを抜いたもの。全文: logs/ch10/variant-divulged-submit.txt）

### 失敗例2：開示を1件足りなくする → 実行時

```text
# 変更: variants/ch10/missing-one-disclosure を ch10/collateral-app に上書きした複製で実行
# 差分:
--- ch10/collateral-app/./test/daml/Test/DisclosureTest.daml	2026-12-12 15:14:57
+++ ./test/daml/Test/DisclosureTest.daml	2026-12-12 15:15:16
@@ -21,7 +21,7 @@
     exerciseCmd roleCid AgentValuate with assetCid = s.lockedCid; price = 0.98
   assertMsg "評価額が98であること" (value == 98.0)
 
-  releasedCid <- submit (actAs s.agent <> discloseMany [withdrawalDisclosure, lockedDisclosure]) do
+  releasedCid <- submit (actAs s.agent <> discloseMany [withdrawalDisclosure]) do
     exerciseCmd roleCid AgentApproveWithdrawal with requestCid = s.withdrawalCid
   released <- queryContractId s.owner releasedCid
   assertMsg "引き出し後はロックが無いこと" (fmap (.lock) released == Some None)
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
[dpm build exit 0]
$ cd test && dpm test 
Script execution failed on commit at Test.DisclosureTest:24:18:
  Attempt to fetch or exercise a contract not visible to the reading parties.
  Contract: 
    #2:3 (Collateral.Asset:Asset@10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d)
  actAs: 'Agent-b083556e'
  readAs:
  Disclosed to:
    'Agent-b083556e', 'Owner-46350e7d', 'Pledgee-aab6a391',
     └─> 'Agent-b083556e' exercises AgentApproveWithdrawal on #4:0 (Collateral.Agent:CollateralAgent@10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d)
          │   divulged to (since): 'Agent-b083556e' (5)
  │   disclosed to (since): 'Agent-b083556e' (4),
                           pledgee = 'Pledgee-aab6a391'; agent = 'Agent-b083556e'
  │   disclosed to (since): 'Agent-b083556e' (5),
  └─> 'Agent-b083556e' exercises AgentValuate on #4:0 (Collateral.Agent:CollateralAgent@10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d)
      │   disclosed to (since): 'Agent-b083556e' (5),
      └─> 'Pledgee-aab6a391' fetches #2:3 (Collateral.Asset:Asset@10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d)
[dpm test exit 1]
```
（差分のあとは `(^#|^\$|^\[dpm|failed on commit|not visible|Contract:|#2:3 \(|actAs|readAs|Disclosed to|'Agent)` に合う行だけを抜いたもの。全文: logs/ch10/variant-missing-one-disclosure.txt）

## 第11章 Daml Script によるテスト

スナップショット：`ch11/collateral-app/`

### 想定外：=== は DA.Assert の import が要る → ビルド時

```text
$ <book2-sample>/tools/bt.sh
$ dpm build
[dpm build exit 1]
    Variable not in scope:
    Variable not in scope:
    Variable not in scope:
    Variable not in scope:
    Variable not in scope: (===) : Int -> Int -> Script ()
    Variable not in scope:
    Variable not in scope:
    Variable not in scope:
    Variable not in scope:
    Variable not in scope:
    Variable not in scope: (===) : Int -> Int -> Script ()
    Variable not in scope:
```
（差分のあとは `(not in scope|^\$|^\[dpm)` に合う行だけを抜いたもの。全文: logs/ch11/note-missing-DA.Assert-import.txt）

### ビルドとテスト

Fixtures.daml の allocateParties（引数なしの Script）が1本のテストとして数えられる。

```text
# cwd: book2-sample/ch11/collateral-app
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 12 passed
daml/Test/AgentTest.daml: 2 tests passed
daml/Test/AssetTest.daml: 2 tests passed
daml/Test/DisclosureTest.daml: 2 tests passed
daml/Test/Fixtures.daml: 1 test passed
daml/Test/KeysTest.daml: 2 tests passed
daml/Test/PledgeTest.daml: 3 tests passed
[dpm test exit 0]
[exit 0]
```
（全文: logs/ch11/01-build-test.txt）

### --test-pattern

名前に `pledge` を含むもの（大文字小文字を区別）。rejectPledge は含まれない。

```text
# cwd: book2-sample/ch11/collateral-app/test
$ dpm test --test-pattern pledge
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 2 passed
daml/Test/PledgeTest.daml: 2 tests passed
[exit 0]
```
（全文: logs/ch11/02-test-pattern.txt）

### --files

指定したファイルが import する Fixtures の allocateParties も走る。

```text
# cwd: book2-sample/ch11/collateral-app/test
$ dpm test --files daml/Test/PledgeTest.daml
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 4 passed
daml/Test/PledgeTest.daml: 3 tests passed
daml/Test/Fixtures.daml: 1 test passed
[exit 0]
```
（全文: logs/ch11/03-test-files.txt）

### dpm script --output-file で戻り値を JSON に

--output-file を付けると `… SUCCESS` の行は出ない。

```text
# cwd: book2-sample/ch11/collateral-app/test
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --ide-ledger --script-name Test.Fixtures:allocateParties --output-file parties.json; cat parties.json; echo
[INFO] [12/12/2026 15:18:23.238] [RunnerMain-pekko.actor.default-dispatcher-6] [CoordinatedShutdown(pekko://RunnerMain)] Running CoordinatedShutdown with reason [ActorSystemTerminateReason]
{
  "custodian": "Custodian-d4d95138",
  "owner": "Owner-9b3970be",
  "pledgee": "Pledgee-4f1df03a",
  "agent": "Agent-1df42503"
}

[exit 0]
```
（全文: logs/ch11/04-script-output.txt）

### === の失敗はスクリプト側の失敗

`Script execution failed:`（on commit が付かない）。提出の失敗（`failed on commit at …`）と見分けられる。

```text
# 変更: variants/ch11/assert-eq-fail を ch11/collateral-app に上書きした複製で実行
# 差分:
--- ch11/collateral-app/./test/daml/Test/AssetTest.daml	2026-12-12 15:17:30
+++ ./test/daml/Test/AssetTest.daml	2026-12-12 15:18:31
@@ -34,7 +34,7 @@
   -- 評価（nonconsuming）：同じ資産がそのまま残る
   value <- submit p.owner do
     exerciseCmd assetCid Valuate with price = 0.98
-  value === 98.0
+  value === 99.0
   stillActive <- queryContractId p.owner assetCid
   assertMsg "評価のあとも元の資産が残っていること" (isSome stillActive)
 
# cwd: collateral-app/.
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-keys-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
File:    
  <複製>/collateral-app/test/daml/Test/AssetTest.daml
Hidden:   no
Range:    30:1-30:18
```
（先頭 25 行。全文: logs/ch11/variant-assert-eq-fail.txt）

## 第12章 失敗ケースの固定

スナップショット：`ch12/collateral-app/`

### 最初の見込みで書いた分類は6本とも外れた

ensure 違反と choice 内の assertMsg は UnhandledException ではなく FailureStatusError。権限不足の文面は trySubmit では `requires authorizers …, but only … were given`（submit の表示は `missing authorization from`）。可視性とアーカイブ済みは ContractNotFound で、補足情報が NotVisible / NotActive。

```text
[dpm build exit 0]
  Failed with status: UNHANDLED_EXCEPTION/DA.Exception.AssertionFailed:AssertionFailed: メッセージに「ContractNotFound」が無い: Could not find contract with ID(s) 000f7dd630e0d11d8a7bf71c474aee8ac7f93c8cd334c89b314ba4ca146dea2eb37b0aa30b64a7bf031b7575355d1022d83b1ff79e9135a0e1b4b26fb451828c1f. Additional debugging info: NotActive {additionalInfoCid = AnyContractId 000f7dd630e0d11d8a7bf71c474aee8ac7f93c8cd334c89b314ba4ca146dea2eb37b0aa30b64a7bf031b7575355d1022d83b1ff79e9135a0e1b4b26fb451828c1f}
  Failed with status: UNHANDLED_EXCEPTION/DA.Exception.AssertionFailed:AssertionFailed: Failure, expected "FailureStatusError" == "UnhandledException"
  Failed with status: UNHANDLED_EXCEPTION/DA.Exception.AssertionFailed:AssertionFailed: メッセージに「missing authorization」が無い: Authorization failure: node NodeId(0) (10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Asset:Asset) requires authorizers Owner-15317cd8,Pledgee-6a2eb974, but only Owner-15317cd8 were given
  Failed with status: UNHANDLED_EXCEPTION/DA.Exception.AssertionFailed:AssertionFailed: メッセージに「missing authorization」が無い: Authorization failure: node NodeId(0) (10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Asset:Asset) requires authorizers Owner-5bf242ac, but only Custodian-10743c2b were given
  Failed with status: UNHANDLED_EXCEPTION/DA.Exception.AssertionFailed:AssertionFailed: メッセージに「ContractNotFound」が無い: Could not find contract with ID(s) 00145a9d0d83742b488261a71033b1f3b04cdd7ed3e04f8b5f8acbdcf626fd690277b1e849a73cfd242dd8d7371b4b65d0e05487cfb6d669d13753e5415cc3d2ce. Additional debugging info: NotVisible {additionalInfoCid = AnyContractId 00145a9d0d83742b488261a71033b1f3b04cdd7ed3e04f8b5f8acbdcf626fd690277b1e849a73cfd242dd8d7371b4b65d0e05487cfb6d669d13753e5415cc3d2ce, actAs = ['Agent-064c72eb'], readAs = [], observers = ['Owner-9e568642','Pledgee-9c952497','Custodian-c49d0a56']}
  Failed with status: UNHANDLED_EXCEPTION/DA.Exception.AssertionFailed:AssertionFailed: Failure, expected "FailureStatusError" == "UnhandledException"
Test Summary (collateral-app-test): 6 failed, 12 passed
  - notController
  - alreadyArchived
  - assertionInChoice
  - missingAuthorization
  - preconditionViolated
  - notVisible
[dpm test exit 1]
```
（差分のあとは `(AssertionFailed: (メッセージ|Failure)|^Test Summary|^  - |^\[dpm)` に合う行だけを抜いたもの。全文: logs/ch12/note-first-guess-of-error-kinds.txt）

### 実測に合わせて直したあとのビルドとテスト

```text
# cwd: book2-sample/ch12/collateral-app
$ <book2-sample>/tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 18 passed
daml/Test/AgentTest.daml: 2 tests passed
daml/Test/AssetTest.daml: 2 tests passed
daml/Test/DisclosureTest.daml: 2 tests passed
daml/Test/FailureTest.daml: 6 tests passed
daml/Test/Fixtures.daml: 1 test passed
daml/Test/KeysTest.daml: 2 tests passed
daml/Test/PledgeTest.daml: 3 tests passed
[dpm test exit 0]
[exit 0]
```
（全文: logs/ch12/01-build-test.txt）

### 各失敗の中身（dpm script --ide-ledger で debug を表示）

日本語の assertMsg の文は show でエスケープされる（\20998…）。種類の判定は errorId（`UNHANDLED_EXCEPTION/DA.Exception.AssertionFailed:AssertionFailed`）で行う。

```text
# cwd: book2-sample/ch12/collateral-app/test
$ for s in missingAuthorization notController notVisible alreadyArchived preconditionViolated assertionInChoice; do dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --ide-ledger --script-name Test.FailureTest:$s 2>&1 | grep -v CoordinatedShutdown; done
[DA.Internal.Prelude:557]: Authorization failure: node NodeId(0) (10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Asset:Asset) requires authorizers Owner-9b3970be,Pledgee-4f1df03a, but only Owner-9b3970be were given
Test.FailureTest:missingAuthorization SUCCESS
[DA.Internal.Prelude:557]: Authorization failure: node NodeId(0) (10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Asset:Asset) requires authorizers Owner-9b3970be, but only Custodian-d4d95138 were given
Test.FailureTest:notController SUCCESS
[DA.Internal.Prelude:557]: Could not find contract with ID(s) 005897c934ba2e6b12d9f778a6eeee487556eb91c75d352a71358846142e34d356fbb7f3f088003c5b57b34da88e74d585195914a95105be46767b814ef356ede8. Additional debugging info: NotVisible {additionalInfoCid = AnyContractId 005897c934ba2e6b12d9f778a6eeee487556eb91c75d352a71358846142e34d356fbb7f3f088003c5b57b34da88e74d585195914a95105be46767b814ef356ede8, actAs = ['Agent-1df42503'], readAs = [], observers = ['Owner-9b3970be','Pledgee-4f1df03a','Custodian-d4d95138']}
Test.FailureTest:notVisible SUCCESS
[DA.Internal.Prelude:557]: Could not find contract with ID(s) 009ff0368249f2d8a32ba424c4ceba64023e26c65146dd04402773c19bdf61e2c7100d2cb6244c128411b2d688a2cd29961070408394c26d6e0f6ff9e5676f1b4f. Additional debugging info: NotActive {additionalInfoCid = AnyContractId 009ff0368249f2d8a32ba424c4ceba64023e26c65146dd04402773c19bdf61e2c7100d2cb6244c128411b2d688a2cd29961070408394c26d6e0f6ff9e5676f1b4f}
Test.FailureTest:alreadyArchived SUCCESS
[DA.Internal.Prelude:557]: Failed with Status: FailureStatus {errorId = \"UNHANDLED_EXCEPTION/DA.Exception.PreconditionFailed:PreconditionFailed\", category = InvalidGivenCurrentSystemStateOther, message = \"Template precondition violated: Asset {custodian = 'Custodian-d4d95138', owner = 'Owner-9b3970be', instrumentId = \\\"JGB-10Y\\\", amount = 0.0, lock = None}\", meta = TextMap []}
Test.FailureTest:preconditionViolated SUCCESS
[DA.Internal.Prelude:557]: Failed with Status: FailureStatus {errorId = \"UNHANDLED_EXCEPTION/DA.Exception.AssertionFailed:AssertionFailed\", category = InvalidGivenCurrentSystemStateOther, message = \"\\20998\\21106\\12377\\12427\\25968\\37327\\12399\\&0\\12424\\12426\\22823\\12365\\12367\\12289\\20803\\12398\\25968\\37327\\12424\\12426\\23567\\12373\\12367\\12377\\12427\", meta = TextMap []}
Test.FailureTest:assertionInChoice SUCCESS
[exit 0]
```
（全文: logs/ch12/02-script-debug-errors.txt）

### （取り直し）sandbox 上の trySubmit の失敗分類：1本ずつ新しい sandbox で

第12章の FailureTest を sandbox（ノード）で流した。6本の結果：権限不足2本・ensure 違反・choice 内の assertMsg の4本は IDE 台帳と同じ分類で SUCCESS。可視性（notVisible）とアーカイブ済み（alreadyArchived）は種類は ContractNotFound で同じだが、メッセージが `Could not find contract with ID(s) …` だけで、補足の NotVisible / NotActive が付かないため FAILURE。sandbox の権限不足は `DAML_AUTHORIZATION_ERROR(8,…)` のコード付き。

```text
$ dpm sandbox  --dar collateral-app-main-0.0.1.dar
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.FailureTest:missingAuthorization --ledger-host localhost --ledger-port 6865
[DA.Internal.Prelude:557]: Authorization failure: DAML_AUTHORIZATION_ERROR(8,d3ddc5b5): Interpretation error: Error: node NodeId(0) (10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Asset:Asset) requires authorizers Owner-9b3970be::1220ae0bce5162716f600056968715fa663d9702cb3f0dc5e982fb5b53a27d57061a,Pledgee-4f1df03a::1220ae0bce5162716f600056968715fa663d9702cb3f0dc5e982fb5b53a27d57061a, but only Owner-9b3970be::1220ae0bce5162716f600056968715fa663d9702cb3f0dc5e982fb5b53a27d57061a were given
Test.FailureTest:missingAuthorization SUCCESS
[dpm script exit 0]
```
（差分のあとは `(^\$|DA.Internal|SUCCESS|FAILURE|exit)` に合う行だけを抜いたもの。全文: logs/ch12/03-sandbox-trySubmit-1-missingAuthorization.txt）

### （取り直し）notController

```text
$ dpm sandbox  --dar collateral-app-main-0.0.1.dar
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.FailureTest:notController --ledger-host localhost --ledger-port 6865
[DA.Internal.Prelude:557]: Authorization failure: DAML_AUTHORIZATION_ERROR(8,b479022c): Interpretation error: Error: node NodeId(0) (10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Asset:Asset) requires authorizers Owner-9b3970be::12206433004c27bf247861c31f37a6103f0062ac779b21951b30c795814081b6de74, but only Custodian-d4d95138::12206433004c27bf247861c31f37a6103f0062ac779b21951b30c795814081b6de74 were given
Test.FailureTest:notController SUCCESS
[dpm script exit 0]
```
（差分のあとは `(^\$|DA.Internal|SUCCESS|FAILURE|exit)` に合う行だけを抜いたもの。全文: logs/ch12/03-sandbox-trySubmit-2-notController.txt）

### （取り直し）notVisible：NotVisible が付かない

```text
$ dpm sandbox  --dar collateral-app-main-0.0.1.dar
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.FailureTest:notVisible --ledger-host localhost --ledger-port 6865
[DA.Internal.Prelude:557]: Could not find contract with ID(s) 005eee06bb17448ac17df6eb3eedc4050911fb831be21e2ef863c68f3b47c6744dca121220bb4d5c16fd5be2ec36e6652140a6f6df633a2438db2d195e047db775e459b0b2.
Test.FailureTest:notVisible FAILURE (com.digitalasset.daml.lf.engine.free.InterpretationError: Error: User failure: UNHANDLED_EXCEPTION/DA.Exception.AssertionFailed:AssertionFailed (error category 9): メッセージに「NotVisible」が無い: Could not find contract with ID(s) 005eee06bb17448ac17df6eb3eedc4050911fb831be21e2ef863c68f3b47c6744dca121220bb4d5c16fd5be2ec36e6652140a6f6df633a2438db2d195e047db775e459b0b2.)
[dpm script exit 1]
```
（差分のあとは `(^\$|DA.Internal|SUCCESS|FAILURE|exit)` に合う行だけを抜いたもの。全文: logs/ch12/03-sandbox-trySubmit-3-notVisible.txt）

### （取り直し）alreadyArchived：NotActive が付かない

```text
$ dpm sandbox  --dar collateral-app-main-0.0.1.dar
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.FailureTest:alreadyArchived --ledger-host localhost --ledger-port 6865
[DA.Internal.Prelude:557]: Could not find contract with ID(s) 00db0c21e01e08e89a14722ea615465c06ff4bf10103a0183447f45dac1f73b4a8ca121220bfb736c33293bbbf59624b3665da9eca4213ab9882d281d422572e21d92371db.
Test.FailureTest:alreadyArchived FAILURE (com.digitalasset.daml.lf.engine.free.InterpretationError: Error: User failure: UNHANDLED_EXCEPTION/DA.Exception.AssertionFailed:AssertionFailed (error category 9): メッセージに「NotActive」が無い: Could not find contract with ID(s) 00db0c21e01e08e89a14722ea615465c06ff4bf10103a0183447f45dac1f73b4a8ca121220bfb736c33293bbbf59624b3665da9eca4213ab9882d281d422572e21d92371db.)
[dpm script exit 1]
```
（差分のあとは `(^\$|DA.Internal|SUCCESS|FAILURE|exit)` に合う行だけを抜いたもの。全文: logs/ch12/03-sandbox-trySubmit-4-alreadyArchived.txt）

### （取り直し）preconditionViolated

```text
$ dpm sandbox  --dar collateral-app-main-0.0.1.dar
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.FailureTest:preconditionViolated --ledger-host localhost --ledger-port 6865
[DA.Internal.Prelude:557]: Failed with Status: FailureStatus {errorId = \"UNHANDLED_EXCEPTION/DA.Exception.PreconditionFailed:PreconditionFailed\", category = InvalidGivenCurrentSystemStateOther, message = \"Template precondition violated: Asset {custodian = 'Custodian-d4d95138::12200d681a9c633cba5544b15649982c254b485ef9784631a397e54e2c30802193cc', owner = 'Owner-9b3970be::12200d681a9c633cba5544b15649982c254b485ef9784631a397e54e2c30802193cc', instrumentId = \\\"JGB-10Y\\\", amount = 0.0, lock = None}\", meta = TextMap []}
Test.FailureTest:preconditionViolated SUCCESS
[dpm script exit 0]
```
（差分のあとは `(^\$|DA.Internal|SUCCESS|FAILURE|exit)` に合う行だけを抜いたもの。全文: logs/ch12/03-sandbox-trySubmit-5-preconditionViolated.txt）

### （取り直し）assertionInChoice

```text
$ dpm sandbox  --dar collateral-app-main-0.0.1.dar
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.FailureTest:assertionInChoice --ledger-host localhost --ledger-port 6865
[DA.Internal.Prelude:557]: Failed with Status: FailureStatus {errorId = \"UNHANDLED_EXCEPTION/DA.Exception.AssertionFailed:AssertionFailed\", category = InvalidGivenCurrentSystemStateOther, message = \"\\20998\\21106\\12377\\12427\\25968\\37327\\12399\\&0\\12424\\12426\\22823\\12365\\12367\\12289\\20803\\12398\\25968\\37327\\12424\\12426\\23567\\12373\\12367\\12377\\12427\", meta = TextMap []}
Test.FailureTest:assertionInChoice SUCCESS
[dpm script exit 0]
```
（差分のあとは `(^\$|DA.Internal|SUCCESS|FAILURE|exit)` に合う行だけを抜いたもの。全文: logs/ch12/03-sandbox-trySubmit-6-assertionInChoice.txt）

### （2026-12-13）失敗例：assertionInChoice の期待を UnhandledException にする

variants/ch12/expect-unhandled-exception で期待する種類だけを変えた。`===` が `expected "FailureStatusError" == "UnhandledException"` で落ち、18本中1本が失敗。

```text
# 変更: variants/ch12/expect-unhandled-exception を ch12/collateral-app に上書きした複製で実行
# 差分:
--- ch12/collateral-app/./test/daml/Test/FailureTest.daml	2026-12-12 15:20:06
+++ ./test/daml/Test/FailureTest.daml	2026-12-13 14:06:40
@@ -89,4 +89,4 @@
   assetCid <- issueAsset p "JGB-10Y" 100.0
   result <- trySubmit p.owner do
     exerciseCmd assetCid Split with splitAmount = 100.0
-  expectFailure "FailureStatusError" "AssertionFailed" result
+  expectFailure "UnhandledException" "AssertionFailed" result
$ <book2-sample>/tools/bt.sh
$ dpm build
[dpm build exit 0]
$ cd test && dpm test 
  Failed with status: UNHANDLED_EXCEPTION/DA.Exception.AssertionFailed:AssertionFailed: Failure, expected "FailureStatusError" == "UnhandledException"
Test Summary (collateral-app-test): 1 failed, 17 passed
daml/Test/FailureTest.daml: 1 test failed: assertionInChoice
[dpm test exit 1]
[exit 1]
```
（差分のあとは `(^[-+@]|^\$|exit|Failed with status|Test Summary|test failed)` に合う行だけを抜いたもの。全文: logs/ch12/variant-expect-unhandled-exception.txt）

### （参考）同じ sandbox で続けて流すと2本目以降が party の重複で失敗する

Fixtures の allocatePartyByHint は固定の名前を使うため、同じ台帳では2本目から `Party already exists`。IDE 台帳（dpm test）はテストごとに台帳が新しいので起きない。

```text
$ dpm sandbox  --dar collateral-app-main-0.0.1.dar
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.FailureTest:missingAuthorization --ledger-host localhost --ledger-port 6865
Test.FailureTest:missingAuthorization SUCCESS
[dpm script exit 0]
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.FailureTest:notController --ledger-host localhost --ledger-port 6865
Test.FailureTest:notController FAILURE (com.digitalasset.daml.lf.engine.script.Script$FailedCmd: Command AllocateParty failed: INVALID_ARGUMENT: INVALID_ARGUMENT(8,12200c85): The submitted request has invalid arguments: Party already exists: party Custodian-d4d95138::1220571cf890... is already allocated on this node
[dpm script exit 1]
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.FailureTest:notVisible --ledger-host localhost --ledger-port 6865
Test.FailureTest:notVisible FAILURE (com.digitalasset.daml.lf.engine.script.Script$FailedCmd: Command AllocateParty failed: INVALID_ARGUMENT: INVALID_ARGUMENT(8,12200c85): The submitted request has invalid arguments: Party already exists: party Custodian-d4d95138::1220571cf890... is already allocated on this node
[dpm script exit 1]
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.FailureTest:alreadyArchived --ledger-host localhost --ledger-port 6865
Test.FailureTest:alreadyArchived FAILURE (com.digitalasset.daml.lf.engine.script.Script$FailedCmd: Command AllocateParty failed: INVALID_ARGUMENT: INVALID_ARGUMENT(8,12200c85): The submitted request has invalid arguments: Party already exists: party Custodian-d4d95138::1220571cf890... is already allocated on this node
[dpm script exit 1]
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.FailureTest:preconditionViolated --ledger-host localhost --ledger-port 6865
Test.FailureTest:preconditionViolated FAILURE (com.digitalasset.daml.lf.engine.script.Script$FailedCmd: Command AllocateParty failed: INVALID_ARGUMENT: INVALID_ARGUMENT(8,12200c85): The submitted request has invalid arguments: Party already exists: party Custodian-d4d95138::1220571cf890... is already allocated on this node
[dpm script exit 1]
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.FailureTest:assertionInChoice --ledger-host localhost --ledger-port 6865
Test.FailureTest:assertionInChoice FAILURE (com.digitalasset.daml.lf.engine.script.Script$FailedCmd: Command AllocateParty failed: INVALID_ARGUMENT: INVALID_ARGUMENT(8,12200c85): The submitted request has invalid arguments: Party already exists: party Custodian-d4d95138::1220571cf890... is already allocated on this node
[dpm script exit 1]
```
（差分のあとは `(^\$|SUCCESS|FAILURE|Party already exists|exit)` に合う行だけを抜いたもの。全文: logs/ch12/note-sandbox-same-party-hint.txt）

## 第13章 カバレッジ

スナップショット：`ch13/collateral-app/`

### --all なし（第12章終了時点のコード）

External が 0 defined。第12章のスナップショットで実行。

```text
# cwd: book2-sample/ch12/collateral-app/test
$ dpm test --show-coverage
Running tests (collateral-app-test) ...
Modules internal to this package:
- Internal templates
  0 defined
  0 (100.0%) created
  internal templates never created: 0
- Internal template choices
  0 defined
  0 (100.0%) exercised
  internal template choices never exercised: 0
- Internal interface implementations
  0 defined
    0 internal interfaces
    0 external interfaces
- Internal interface choices
  0 defined
  0 (100.0%) exercised
  internal interface choices never exercised: 0
Modules external to this package:
- External templates
  0 defined
  0 (100.0%) created in any tests
  0 (100.0%) created in internal tests
  0 (100.0%) created in external tests
  external templates never created: 0
- External template choices
  0 defined
  0 (100.0%) exercised in any tests
  0 (100.0%) exercised in internal tests
  0 (100.0%) exercised in external tests
  external template choices never exercised: 0
```
（先頭 33 行。全文: logs/ch13/01-coverage-no-all.txt）

### --all 付き（第12章終了時点のコード）

未行使5件。うち RejectWithdrawal と2つの依頼の Archive をこの章のテストで埋める。

```text
Running tests (collateral-app-test) ...
  0 defined
  internal templates never created: 0
  0 defined
  internal template choices never exercised: 0
  0 defined
  0 defined
  internal interface choices never exercised: 0
  6 defined
  6 (100.0%) created in any tests
  external templates never created: 0
  19 defined
  14 ( 73.7%) exercised in any tests
  external template choices never exercised: 5
    collateral-app-main:Collateral.Pledge:PledgeRequest:Archive
    collateral-app-main:Collateral.Pledge:WithdrawalRequest:Archive
    collateral-app-keys:Keys.Account:AccountReader:Archive
    collateral-app-keys:Keys.Account:CollateralAccount:Archive
    collateral-app-main:Collateral.Pledge:WithdrawalRequest:RejectWithdrawal
  0 defined
  0 defined
  0 (100.0%) exercised in any tests
  external interface choices never exercised: 0
Test Summary (collateral-app-test): 18 passed
```
（差分のあとは `(defined|exercised in any|created in any|never|collateral-app-)` に合う行だけを抜いたもの。全文: logs/ch13/02-coverage-all.txt）

### テストを2本足したあとのビルドとテスト

```text
[dpm build exit 0]
Test Summary (collateral-app-test): 20 passed
daml/Test/PledgeTest.daml: 5 tests passed
[dpm test exit 0]
[exit 0]
```
（差分のあとは `(Test Summary|PledgeTest|exit)` に合う行だけを抜いたもの。全文: logs/ch13/03-build-test.txt）

### --all 付き（テスト追加後）

残りは keys パッケージの Archive 2件。

```text
Running tests (collateral-app-test) ...
  0 defined
  internal templates never created: 0
  0 defined
  internal template choices never exercised: 0
  0 defined
  0 defined
  internal interface choices never exercised: 0
  6 defined
  6 (100.0%) created in any tests
  external templates never created: 0
  19 defined
  17 ( 89.5%) exercised in any tests
  external template choices never exercised: 2
    collateral-app-keys:Keys.Account:AccountReader:Archive
    collateral-app-keys:Keys.Account:CollateralAccount:Archive
  0 defined
  0 defined
  0 (100.0%) exercised in any tests
  external interface choices never exercised: 0
Test Summary (collateral-app-test): 20 passed
```
（差分のあとは `(defined|exercised in any|created in any|never|collateral-app-)` に合う行だけを抜いたもの。全文: logs/ch13/04-coverage-all-after.txt）

### --coverage-ignore-choice

名前の形式は `<パッケージ名>:<モジュール>:<テンプレート>:<choice>`（help の説明は `<package id>:` だが、実際に出るのはパッケージ名）。

```text
$ dpm test --all --show-coverage --coverage-ignore-choice 'collateral-app-keys:.*:Archive'
  0 defined
  internal templates never created: 0
  0 defined
  internal template choices never exercised: 0
  0 defined
  0 defined
  internal interface choices never exercised: 0
  6 defined
  6 (100.0%) created in any tests
  external templates never created: 0
  17 defined
  17 (100.0%) exercised in any tests
  external template choices never exercised: 0
  0 defined
  0 defined
  0 (100.0%) exercised in any tests
  external interface choices never exercised: 0
```
（差分のあとは `(^\$|defined|exercised in any|created in any|never)` に合う行だけを抜いたもの。全文: logs/ch13/05-coverage-ignore.txt）

### カバレッジの保存（2回に分けて）

保存ファイルは JSON ではなくバイナリ（file コマンドで data）。旧版 13.11 の保存先の罠を避けるため、絶対パスで指定した。

```text
# cwd: book2-sample/ch13/collateral-app/test
$ mkdir -p <scratchpad>/b2s/cov && dpm test --all --test-pattern pledge --save-coverage <scratchpad>/b2s/cov/pledge.cov && dpm test --all --files daml/Test/AgentTest.daml --save-coverage <scratchpad>/b2s/cov/agent.cov && file <scratchpad>/b2s/cov/*.cov
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 2 passed
daml/Test/PledgeTest.daml: 2 tests passed
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 3 passed
daml/Test/AgentTest.daml: 2 tests passed
daml/Test/Fixtures.daml: 1 test passed
<scratchpad>/b2s/cov/agent.cov:  data
<scratchpad>/b2s/cov/pledge.cov: data
[exit 0]
```
（全文: logs/ch13/06-save-coverage.txt）

### --all と --load-coverage-only の併用 → エラー

旧版 13.11 の3行目と同じエラー。

```text
# cwd: book2-sample/ch13/collateral-app/test
$ dpm test --all --load-coverage-only --load-coverage <scratchpad>/b2s/cov/pledge.cov
Cannot specify --all and --load-coverage-only at the same time.
[exit 1]
```
（全文: logs/ch13/07-load-coverage-with-all.txt）

### --load-coverage-only で2つを合算

--all を付けずに読み込む。読み込んだ2回分だけの集計になる。

```text
$ dpm test --load-coverage-only --load-coverage <scratchpad>/b2s/cov/pledge.cov --load-coverage <scratchpad>/b2s/cov/agent.cov --show-coverage
  0 defined
  internal templates never created: 0
  0 defined
  internal template choices never exercised: 0
  0 defined
  0 defined
  internal interface choices never exercised: 0
  6 defined
  4 ( 66.7%) created in any tests
  external templates never created: 2
  19 defined
  7 ( 36.8%) exercised in any tests
  external template choices never exercised: 12
  0 defined
  0 defined
  0 (100.0%) exercised in any tests
  external interface choices never exercised: 0
```
（差分のあとは `(^\$|defined|exercised in any|created in any|never)` に合う行だけを抜いたもの。全文: logs/ch13/08-load-coverage.txt）

## 第14章 初期データ投入

スナップショット：`ch14/collateral-app/`

### ビルドとテスト（初回は forA_ の import 漏れでビルドが失敗した。DA.Foldable を足して通した。失敗時のログは上書きして残っていない）

Init:initialize だけがテストとして走る（initializeWith と summarize は引数を取るので走らない）。

```text
[dpm build exit 0]
Test Summary (collateral-app-test): 21 passed
daml/Init.daml: 1 test passed
[dpm test exit 0]
[exit 0]
```
（差分のあとは `(Test Summary|Init|exit)` に合う行だけを抜いたもの。全文: logs/ch14/01-build-test.txt）

### IDE 台帳で初期投入

IDE 台帳の party は接尾辞なしの `Custodian` などになる。

```text
# cwd: book2-sample/ch14/collateral-app
$ dpm script --dar test/.daml/dist/collateral-app-test-0.0.1.dar --ide-ledger --script-name Init:initialize --output-file <book2-sample>/logs/ch14/out/ide-init-result.json 2>&1 | grep -v CoordinatedShutdown; cat <book2-sample>/logs/ch14/out/ide-init-result.json
{
  "pledgee": "Pledgee",
  "assets": ["00c065d8d702fa46a7cd489389e079f3259f5caa0b3fbc85f310ae7cf15a046c4668852a89f7e59881e9223816637f8df8156566c178a82d3a2769bd3a48f6694d", "0096d7e44f07abb8bf4ce2b7e7ad04beab7fb559e3f93ffb577ae62794f8dc17125d3bad021f09f78152f9f513581df32e3baa06e6c0eb85b68f24abe26bbb28b7"],
  "agent": "Agent",
  "requestCid": "00cc67c9813f7665994b8edbfc383d6fb901de00c7ecb7e4295808f2ebc6351a37c93d9a783a8f130a226a9cc9cf207505ede9697843e44ac53b625e0dde5deded",
  "custodian": "Custodian",
  "agentRole": "00aa9c6f6758907e139a31277c8e40ee058bb7735924a33fc593290d80afdc8c586b0a9b27fabcffc58949c9c77ae234b0ceed65e1fee72b3b45e74915535901fc",
  "owner": "Owner"
}
[exit 0]
```
（全文: logs/ch14/02-ide-initialize.txt）

### sandbox の起動

約12秒で ready。ポート指定なしでは JSON は 6864。ほかに 6866〜6869 も LISTEN。止めるときは java のプロセスに SIGINT（端末なら Ctrl+C）で、dpm のプロセスも一緒に終わった。

```text
# cwd: book2-sample/ch14/collateral-app
$ dpm sandbox --dar main/.daml/dist/collateral-app-main-0.0.1.dar
sandbox listening at ports: 6865(gRPC) and 6864(HTTP)
Canton sandbox is ready.
```
（全文: logs/ch14/03-sandbox-start.txt）

### sandbox へ初期投入

party ID は `Custodian::1220…` の形。--upload-dar は付けていない（main の DAR は sandbox の --dar で載せ、test の DAR は手元で読むだけ）。

```text
# cwd: book2-sample/ch14/collateral-app
$ dpm script --dar test/.daml/dist/collateral-app-test-0.0.1.dar --script-name Init:initialize --ledger-host localhost --ledger-port 6865 --output-file <book2-sample>/logs/ch14/out/sandbox-init-result.json 2>&1 | grep -v CoordinatedShutdown; echo "[dpm script exit ${PIPESTATUS[0]}]"; cat <book2-sample>/logs/ch14/out/sandbox-init-result.json
[dpm script exit 0]
{
  "pledgee": "Pledgee::122089ed8bca2c59686f78ff92e653d0d6d5cebd0e90b95c2edcae3ea5f78c274c0f",
  "assets": ["00592440e23aa9d6e5f9ad99b90e0d2c71b400aae2f4f83a59356df61c1e89bb00ca121220327f8c5960edf60ddc629a7d16572aa83a6467558fc8e19c59842c5e49e5b414", "009c2ccf054dd92731f55b0b8a7acb698b4522f5e0c8c3b3dca33d52374aed1b84ca1212200cbc2203fc153c4511f2fcef9ff99f6badfe605ae587cf73961d5123ab315b28"],
  "agent": "Agent::122089ed8bca2c59686f78ff92e653d0d6d5cebd0e90b95c2edcae3ea5f78c274c0f",
  "requestCid": "0080d1059717816548cac62e8a0d725bb6de32ec506eb60fdd003418d590aa2db9ca121220172c4985a3548ad4fe794ea57a629bd2796f08ab219fe81d58e27f99ff302e8c",
  "custodian": "Custodian::122089ed8bca2c59686f78ff92e653d0d6d5cebd0e90b95c2edcae3ea5f78c274c0f",
  "agentRole": "00a69a2638f0d4369a48a200c7f7219b4c524ecd4870fcb692635af6b067dd2e31ca121220ef66f1e7c095078e340141f1bc77cd364f2d6da17b552f85b1d007b0dd40c8cb",
  "owner": "Owner::122089ed8bca2c59686f78ff92e653d0d6d5cebd0e90b95c2edcae3ea5f78c274c0f"
}
[exit 0]
```
（全文: logs/ch14/04-sandbox-initialize.txt）

### --input-file で結果を受け取り、件数を確かめる

```text
# cwd: book2-sample/ch14/collateral-app
$ dpm script --dar test/.daml/dist/collateral-app-test-0.0.1.dar --script-name Init:summarize --ledger-host localhost --ledger-port 6865 --input-file <book2-sample>/logs/ch14/out/sandbox-init-result.json --output-file <book2-sample>/logs/ch14/out/sandbox-summary.json 2>&1 | grep -v CoordinatedShutdown; echo "[dpm script exit ${PIPESTATUS[0]}]"; cat <book2-sample>/logs/ch14/out/sandbox-summary.json
[dpm script exit 0]
{
  "ownerAssets": 2,
  "pledgeeRequests": 1,
  "agentRoles": 1
}
[exit 0]
```
（全文: logs/ch14/05-sandbox-summarize.txt）

### 同じ台帳で2回目の初期投入 → 実行時に失敗

`Party already exists`。[exit 0] は echo の終了コードで、dpm script の終了コードは 1。

```text
# cwd: book2-sample/ch14/collateral-app
$ dpm script --dar test/.daml/dist/collateral-app-test-0.0.1.dar --script-name Init:initialize --ledger-host localhost --ledger-port 6865 2>&1 | grep -v CoordinatedShutdown; echo "[dpm script exit ${PIPESTATUS[0]}]"
Init:initialize FAILURE (com.digitalasset.daml.lf.engine.script.Script$FailedCmd: Command AllocateParty failed: INVALID_ARGUMENT: INVALID_ARGUMENT(8,1220f3ce): The submitted request has invalid arguments: Party already exists: party Custodian::122089ed8bca... is already allocated on this node
Daml stacktrace:
allocatePartyByHint at f93a74a549c14935214b092989b77b74ed7624cc5278cb4ccac8fcf5fff7e79e:Init:44)
[dpm script exit 1]
[exit 0]
```
（全文: logs/ch14/06-sandbox-initialize-again.txt）

### sandbox を再起動して initializeWith に入力ファイルを渡す

入力: ch14/collateral-app/test/init-input.json

```text
# cwd: book2-sample/ch14/collateral-app
$ dpm script --dar test/.daml/dist/collateral-app-test-0.0.1.dar --script-name Init:initializeWith --ledger-host localhost --ledger-port 6865 --input-file test/init-input.json --output-file <book2-sample>/logs/ch14/out/sandbox-initwith-result.json 2>&1 | grep -v CoordinatedShutdown; echo "[dpm script exit ${PIPESTATUS[0]}]"; cat <book2-sample>/logs/ch14/out/sandbox-initwith-result.json
[dpm script exit 0]
{
  "pledgee": "Pledgee::1220dd031adb358571000914aac31eb06e9d87810d9ca1465840e8c524de7e911447",
  "assets": ["000c703ad075d16c674a2f8f99c827f842c835f528fff6670dd58c9fe3eaa46db6ca121220b793db4318eafc86ec93cc38b228c5583015757113550f1bdf52c3c66dde1ca3", "009471ccd2e92278a79b7a542c820362b085fc07f328493e0a9283599294fcf42cca121220ef433d8f8ef01d9bfd05c909ebe5d19f98dfca9268ff679537624ab8c1e5ce47"],
  "agent": "Agent::1220dd031adb358571000914aac31eb06e9d87810d9ca1465840e8c524de7e911447",
  "requestCid": "004caab99dedf3afc66e66987315215da8ca5c9b518340c9b6c82c6a12387e8f7bca12122049098dec6460c0d704b03210096d2711dc596311e012343fb844edf284f84d6e",
  "custodian": "Custodian::1220dd031adb358571000914aac31eb06e9d87810d9ca1465840e8c524de7e911447",
  "agentRole": "00eb0a8d9d1cd0fca1a231abc48a57c74d4b5772aae8e09bbad890230efd35b96bca121220ee31b28fd1da2e4140a77dd7df53f244622207886de4441e438660a64b21221c",
  "owner": "Owner::1220dd031adb358571000914aac31eb06e9d87810d9ca1465840e8c524de7e911447"
}
[exit 0]
```
（全文: logs/ch14/08-sandbox-initializeWith.txt）

### 入力ファイルで投入した結果の件数

```text
# cwd: book2-sample/ch14/collateral-app
$ dpm script --dar test/.daml/dist/collateral-app-test-0.0.1.dar --script-name Init:summarize --ledger-host localhost --ledger-port 6865 --input-file <book2-sample>/logs/ch14/out/sandbox-initwith-result.json --output-file <book2-sample>/logs/ch14/out/sandbox-summary-2.json 2>&1 | grep -v CoordinatedShutdown; echo "[dpm script exit ${PIPESTATUS[0]}]"; cat <book2-sample>/logs/ch14/out/sandbox-summary-2.json
[dpm script exit 0]
{
  "ownerAssets": 2,
  "pledgeeRequests": 1,
  "agentRoles": 1
}
[exit 0]
```
（全文: logs/ch14/09-sandbox-summarize-2.txt）

### 第IV部へ渡す main の DAR

main のソースは第8章から変わっていないので、ID は第8〜14章で同じ 10a0688e…。

```text
# cwd: book2-sample/ch14/collateral-app
$ dpm inspect-dar --json main/.daml/dist/collateral-app-main-0.0.1.dar | jq -r '.main_package_id'; dpm damlc inspect main/.daml/dist/collateral-app-main-0.0.1.dar | grep -E '^(package|daml-lf|metadata)|template |choice ' | sed 's/^ *//'
10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d
package 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d
daml-lf 2.3
metadata collateral-app-main-0.0.1
```
（先頭 6 行。全文: logs/ch14/10-inspect-main-dar.txt）

### （取り直し）dpm sandbox --help と dpm script の --upload-dar

dpm sandbox --help は Canton 全体の help（先頭が `Canton v3.8.0`）を出し、sandbox 固有のオプションは `Command: sandbox [options]` の節にある。--upload-dar は dpm script のオプションで、既定は false（`Only available over GRPC`）。

```text
# cwd: book2-sample/ch14/collateral-app
$ dpm sandbox --help 2>&1 | head -2; echo "…（共通オプションは省略）"; dpm sandbox --help 2>&1 | sed -n "/^Command: sandbox \[options\]/,/^$/p"
dpm script --help 2>&1 | grep -A1 -- "--upload-dar"
Canton v3.8.0
Usage: canton [daemon|run|generate|sandbox|sandbox-interactive|sandbox-console] [options] <args>...
…（共通オプションは省略）
Command: sandbox [options]
Run Canton sandbox
  --dev                    Run sandbox with dev version of the protocol
  --nuck                   Run sandbox with NUCK support
  --multi-sync             Run sandbox in a multi-synchronizer constellation
  --ledger-api-port <value>
                           Port for the sandbox Ledger API
  --admin-api-port <value>
                           Port for the sandbox Admin API
  --json-api-port <value>  Port for the sandbox Json API
  --sequencer-public-port <value>
                           Port for the sequencer Public API
  --sequencer-admin-port <value>
                           Port for the sequencer Admin API
  --mediator-admin-port <value>
                           Port for the mediator Admin API
  --canton-port-file <value>
                           File that will contain the canton sandbox ports when ready
  --static-time            Time on the sandbox should advance only when requested through the time service
  --dar <value>            DAR file to upload to sandbox

  --upload-dar <value>     Upload the dar before running. Only available over GRPC. Defaults to false
  --json-test-summary <value>
[exit 0]
```
（全文: logs/ch14/11-sandbox-help.txt）

### （取り直し）--dar なしで sandbox を起動し、/v2/dars で DAR を入れる

POST /v2/dars（Content-Type: application/octet-stream）は成功すると `{}` と HTTP 200。同じ DAR の再投入も 200。パッケージ数は 34 → 37（main と依存2つ）。dpm script --upload-dar true は test の DAR（daml-script を含む）を入れて 80 になった。

```text
# cwd: book2-sample/ch14/collateral-app
$ <book2-sample>/tools/sandbox-dars.sh
$ dpm sandbox   # --dar なし
sandbox listening at ports: 6865(gRPC) and 6864(HTTP)
Canton sandbox is ready.
# ready まで 12 秒
$ curl -s localhost:6864/v2/packages | jq ".packageIds | length"
34
$ curl -s -X POST localhost:6864/v2/dars -H "Content-Type: application/octet-stream" --data-binary @main/.daml/dist/collateral-app-main-0.0.1.dar
{}
[HTTP 200]
$ curl -s localhost:6864/v2/packages | jq ".packageIds | length"; ... | grep 10a0688e
37
10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d
$ curl -s localhost:6864/v2/packages/10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d/status
{"packageStatus":"PACKAGE_STATUS_REGISTERED"}
# 同じ DAR をもう一度入れる
{}
[HTTP 200]
$ dpm script --dar test/.daml/dist/collateral-app-test-0.0.1.dar --script-name Init:initialize --ledger-host localhost --ledger-port 6865 --upload-dar true
Init:initialize SUCCESS
[dpm script exit 0]
$ curl -s localhost:6864/v2/packages | jq ".packageIds | length"
80
# sandbox を SIGINT で停止（2 秒）
[exit 0]
```
（全文: logs/ch14/12-sandbox-dars-upload.txt）

### （取り直し）forA_ の import 漏れ

`import DA.Foldable (forA_)` を消すと test パッケージのビルドで `Variable not in scope: forA_`（Source: typecheck）。main・keys は先にビルドされて DAR ができる。

```text
# 変更: variants/ch14/missing-forA-import を ch14/collateral-app に上書きした複製で実行
# 差分:
--- ch14/collateral-app/./test/daml/Init.daml	2026-12-12 15:24:20
+++ ./test/daml/Init.daml	2026-12-12 18:28:17
@@ -1,7 +1,6 @@
 module Init where
 
 import Daml.Script
-import DA.Foldable (forA_)
 import Collateral.Asset
 import Collateral.Pledge
 import Collateral.Agent
$ <book2-sample>/tools/bt.sh
$ dpm build
daml/Init.daml:50:3: error:
  error, called at compiler/damlc/lib/DA/Cli/Damlc.hs:1134:44 in compilerZSdamlcZSdamlc-lib:DA.Cli.Damlc
[dpm build exit 1]
----- dpm build の出力全文 -----
daml/Init.daml:50:3: error:
    Variable not in scope:
      forA_
        : [(Text, Party)] -> ((Text, Party) -> Script ()) -> Script a0
  error, called at compiler/damlc/lib/DA/Cli/Damlc.hs:1134:44 in compilerZSdamlcZSdamlc-lib:DA.Cli.Damlc
[exit 1]
```
（差分のあとは `(^[-+@]|^\$|error|Variable not in scope|forA_|: \[|exit)` に合う行だけを抜いたもの。全文: logs/ch14/variant-missing-forA-import.txt）

### （2026-12-13）sandbox を動かしたまま2つ目を起動する、Ctrl+C で止める

2つ目はポートを取れず終了コード 117。SIGINT で2秒で止まり、6865 の待ち受けが無くなる。

```text
# cwd: ~/canton-book2/collateral-app に相当（DAR は book2-sample/ch14/collateral-app のもの。sandbox の作業ファイルは <scratchpad> に置いた）
$ dpm sandbox --dar main/.daml/dist/collateral-app-main-0.0.1.dar   # 1つ目のターミナル
sandbox listening at ports: 6865(gRPC) and 6864(HTTP)
Canton sandbox is ready.
$ dpm sandbox --dar main/.daml/dist/collateral-app-main-0.0.1.dar   # 1つ目を止めずに、別のターミナルでもう1つ起動
# 出力のうち ERROR の行と終了コードだけを抜き出した（スタックトレースは省略）
2026-12-13 14:55:01,182 [canton-env-ec-23] ERROR c.d.c.e.CantonNodeBootstrapImpl$SetupAdminApi:sequencer=sequencer1 - Attempting to run Stage Admin API failed with Failed to bind to address /127.0.0.1:6868
2026-12-13 14:55:01,186 [canton-env-ec-23] ERROR c.d.c.s.s.SequencerNodeBootstrap:sequencer=sequencer1 - Fatal error occurred, crashing the node to recover from invalid state: startup of node sequencer1 failed
[exit 117]
$ （1つ目のターミナルで Ctrl+C。記録では java のプロセスに SIGINT を送った）
# 停止まで 2 秒
$ lsof -nP -iTCP:6865 -sTCP:LISTEN | wc -l
       0
```
（全文: logs/ch14/13-sandbox-port-conflict-and-stop.txt）

## 第8・10章 補足 readAs と明示的開示（複数 participant）

スナップショット：`ch18/collateral-app/`

### （取り直し）代行者の評価：readAs なし → 見えない、readAs あり → 通る

participant2 上の代行者（agent）が、participant1 側の保有者の Asset を評価する。readAs なしは CONTRACT_NOT_FOUND（HTTP 404）。readAs に担保権者を足すと通り、ExercisedEvent の結果 9850 が返る。担保権者は Asset の観察者なので、その participant2 に Asset が保存されているため。

```text
# cwd: book2-sample/ch18/collateral-app
$ source api/env.sh; ROLE=$(api/cid.sh $P2 $AGENT Collateral.Agent:CollateralAgent); LOCKED=$(api/cid.sh $P2 $PLEDGEE Collateral.Asset:Asset ".lock != null")
echo "--- readAs なし"; api/agent-valuate.sh $ROLE $LOCKED 98.5
echo "--- readAs に担保権者"; api/agent-valuate.sh $ROLE $LOCKED 98.5 $PLEDGEE
--- readAs なし
{"code":"CONTRACT_NOT_FOUND","cause":"Contract could not be found with id 006af63b2d81b7815188000cc25dc78a64334d57d876c8ad26eec1a6354ce72e3dca1212204b53fee5ea3402f71e1d992f83c9153f70f637aecbe8be6edcc0ec7f906bf4e9"}
HTTP 404
--- readAs に担保権者
ExercisedEvent Collateral.Agent:CollateralAgent 00fc8584461b944d75aa… 9850.0000000000
HTTP 200
[exit 0]
```
（全文: logs/ch18/08-agent-valuate.txt）

### （取り直し）開示：開示なし／依頼だけ開示／両方開示

readAs を使わず、開示（disclosedContracts）で渡す場合。必要な2件（依頼と Asset）の両方を渡したときだけ HTTP 200。開示はその提出に限って見せるもので、代行者のイベントは返らない（代行者は依然として当事者ではない）。sandbox（1 participant・認証なし）では readAs と開示の差がこの形では出ないため、第IV部の2台構成で取った。

```text
# cwd: book2-sample/ch18/collateral-app
$ source api/env.sh; ROLE=$(api/cid.sh $P2 $AGENT Collateral.Agent:CollateralAgent); REQ=$(api/cid.sh $P2 $PLEDGEE Collateral.Pledge:WithdrawalRequest); LOCKED=$(api/cid.sh $P2 $PLEDGEE Collateral.Asset:Asset ".lock != null")
echo "--- 開示なし"; api/agent-approve.sh $ROLE $REQ
echo "--- 担保権者が依頼だけを開示"; api/disclose.sh $REQ > api/out/disclosed1.json; jq -c ".[] | {templateId, contractId: (.contractId[0:20]), blobBytes: (.createdEventBlob | length), synchronizerId: (.synchronizerId[0:20])}" api/out/disclosed1.json; api/agent-approve.sh $ROLE $REQ api/out/disclosed1.json
echo "--- 担保権者が依頼と担保の2件を開示"; api/disclose.sh $REQ $LOCKED > api/out/disclosed2.json; jq -c ".[] | {templateId, contractId: (.contractId[0:20]), blobBytes: (.createdEventBlob | length)}" api/out/disclosed2.json; api/agent-approve.sh $ROLE $REQ api/out/disclosed2.json
--- 開示なし
{"code":"CONTRACT_NOT_FOUND","cause":"Contract could not be found with id 00897ed1172120310c1477917cf2d77b2bdfe5e36fbfe270cb2c9784d1284f68ccca1212208b1a43dad5c39bbf684b7a3270e1cf806784aab86672b476e26c09a42677356f"}
HTTP 404
--- 担保権者が依頼だけを開示
{"templateId":"10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Pledge:WithdrawalRequest","contractId":"00897ed1172120310c14","blobBytes":884,"synchronizerId":"local::1220c5b6a8097"}
{"code":"CONTRACT_NOT_FOUND","cause":"Contract could not be found with id 006af63b2d81b7815188000cc25dc78a64334d57d876c8ad26eec1a6354ce72e3dca1212204b53fee5ea3402f71e1d992f83c9153f70f637aecbe8be6edcc0ec7f906bf4e9"}
HTTP 404
--- 担保権者が依頼と担保の2件を開示
{"templateId":"10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Asset:Asset","contractId":"006af63b2d81b7815188","blobBytes":1064}
{"templateId":"10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Pledge:WithdrawalRequest","contractId":"00897ed1172120310c14","blobBytes":884}
HTTP 200
[exit 0]
```
（全文: logs/ch18/09-agent-approve-disclosure.txt）

## 第15章 ノードの構成と起動

スナップショット：`ch15/collateral-app/`

### （2026-12-13）JDK 21 と Canton 3.8.1 の取得と展開（本文 15.2 のコマンド、一時 HOME）

HOME を一時ディレクトリにして本文 15.2 の8行をそのまま流した。sha256 は2つとも本文と一致、tarball は 320430855 バイト、展開すると bin/canton と examples/ がある。所要 48 秒。

```text
# HOME を一時ディレクトリ <dist-home> にして、本文 15.2 のコマンドを1行ずつそのまま流した
$ mkdir -p ~/canton-book2/dist
$ cd ~/canton-book2/dist
$ curl -sSLO https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.13.1%2B2/OpenJDK21U-jdk_aarch64_mac_hotspot_21.0.13.1_2.tar.gz
$ shasum -a 256 OpenJDK21U-jdk_aarch64_mac_hotspot_21.0.13.1_2.tar.gz
$ tar xzf OpenJDK21U-jdk_aarch64_mac_hotspot_21.0.13.1_2.tar.gz
$ curl -sSLO https://github.com/digital-asset/canton/releases/download/v3.8.1/canton-open-source-3.8.1.tar.gz
$ shasum -a 256 canton-open-source-3.8.1.tar.gz
$ tar xzf canton-open-source-3.8.1.tar.gz
48067f2b7c958ed104a9d8a5749be7d25220b0a356b4d2d1bcfaab3e16ad0b14  OpenJDK21U-jdk_aarch64_mac_hotspot_21.0.13.1_2.tar.gz
11a50e38e322a9a8302ff489716e0a96dc9308a07e9584e69217cd92a8e1ca89  canton-open-source-3.8.1.tar.gz
[exit 0]
# 取得と展開にかかった時間: 48 秒（計測は記録用のスクリプトによる）
$ ls ~/canton-book2/dist; ls ~/canton-book2/dist/canton-open-source-3.8.1 ~/canton-book2/dist/canton-open-source-3.8.1/bin; ls -l ~/canton-book2/dist/canton-open-source-3.8.1.tar.gz | awk "{print \$5}"
OpenJDK21U-jdk_aarch64_mac_hotspot_21.0.13.1_2.tar.gz
canton-open-source-3.8.1
canton-open-source-3.8.1.tar.gz
jdk-21.0.13.1+2
<dist-home>/canton-book2/dist/canton-open-source-3.8.1:
LICENSE.txt
README.md
RELEASE-NOTES.md
bin
canton-json.lnav.json
canton.lnav.json
config
daml
dars
examples
json-api
lib
openapi
protobuf
scripts
third-party-licenses.html

<dist-home>/canton-book2/dist/canton-open-source-3.8.1/bin:
canton
canton.bat
320430855
[exit 0]
```
（全文: logs/ch15/00-dist.txt）

### 版の確認

ノードは Canton 3.8.1 のタールボールを JDK 21 で動かした（dpm 同梱の Canton は 3.8.0）。対応するプロトコルは 36・37・38。

```text
# cwd: book2-sample/ch15/collateral-app
$ java -version 2>&1 | head -1; canton --version; echo "JAVA_HOME=${JAVA_HOME/#$HOME/~}"; which canton | sed "s#$HOME#~#"
openjdk version "21.0.13.1" 2026-11-17 LTS
Canton: 3.8.1
Daml Libraries: 3.8.0-snapshot.20261120.14936.0.vb226c32a
Stable Canton protocol versions: List(36, 37, 38)
Preview Canton protocol versions: List()
Compatible LF versions: ListMap(36 -> List(2.4, 2.3, 2.2, 2.1), 37 -> List(2.4, 2.3, 2.2, 2.1), 38 -> List(2.4, 2.3, 2.2, 2.1))
JAVA_HOME=<book2-env>/dist/jdk-21.0.13.1+2/Contents/Home
<book2-env>/dist/canton-open-source-3.8.1/bin/canton
[exit 0]
```
（全文: logs/ch15/01-versions.txt）

### ビルド

```text
# cwd: book2-sample/ch15/collateral-app
$ dpm build 2>&1 | grep -E "Created|error"; dpm damlc inspect-dar --json main/.daml/dist/collateral-app-main-0.0.1.dar | jq -r .main_package_id
Created .daml/dist/collateral-app-main-0.0.1.dar
Created .daml/dist/collateral-app-keys-0.0.1.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d
[exit 0]
```
（全文: logs/ch15/02-build.txt）

### run モードで起動（startup.canton）

synchronizer の作成、2台の接続、ping（4.6秒）、status まで。

```text
# cwd: book2-sample/ch15/collateral-app
$ canton run node/startup.canton -c node/canton.conf --log-file-name=log/canton-run.log
connected(p1): List(ListConnectedSynchronizersResult(Synchronizer 'collateral',local::1220b1b51a09...::38-0,true))
ping p1 -> p2: 4642 milliseconds
sequencer1: Sequencer id: sequencer1::1220349c123eea12da7ab098b25cfb9ce28d35da407ba84a00b32d93be9ec1f03440
Synchronizer id: local::1220b1b51a09d1598612581e677a5182a6da4f5a5defa131ea98a50acf5bf4708876::38-0
Uptime: 14.9301s
Ports: 
	public: 5001
	admin: 5002
Connected participants: 
	PAR::participant1::122069560304...
	PAR::participant2::12203a44ee27...
Connected mediators: 
	MED::mediator1::122088dbe27f...
Sequencer: SequencerHealthStatus(active = true)
details-extra: None
Components: 
	memory_storage : Ok()
	sequencer : Ok()
	sequencer : Ok()
Accepts admin changes: true
Version: 3.8.1
Protocol version: 38
participant2: Participant id: PAR::participant2::12203a44ee2722a96e12f7bed18a8b64f721c31d694a9f6f319df0399750e1fb5cec
Uptime: 17.847348s
Ports: 
	ledger: 5021
	admin: 5022
	json: 5023
Connected synchronizers: 
	local::1220b1b51a09...::38-0
Unhealthy synchronizers: None
Active: true
Components: 
	memory_storage : Ok()
	acs-commitment-processor-manager : Ok()
	ledger api indexer : Ok()
	Synchronizers:
		local::1220b1b51a09...::38-0
			connected-synchronizer : Ok()
			sync-ephemeral-state : Ok()
			sequencer-client : Ok()
			acs-commitment-processor : Ok()
			sequencer-connection-pool : Ok()
			sequencer-subscription-pool : Ok()
			internal-sequencer-connection-sequencer1-0 : Ok()
			subscription-sequencer-connection-sequencer1-0 : Ok()
Version: 3.8.1
Supported protocol version(s): 36, 37, 38
[exit 0]
```
（全文: logs/ch15/03-run-startup.txt）

### daemon モードで起動

BOOTSTRAP-DONE まで 25 秒。以降の第16〜25章はこの daemon（メモリ保存）に対して流した。

```text
# cwd: book2-sample/ch15/collateral-app
$ canton daemon -c node/canton.conf --bootstrap node/bootstrap.canton
BOOTSTRAP-DONE
# BOOTSTRAP-DONE まで 25 秒（計測は記録用のスクリプトによる）
```
（全文: logs/ch15/04-daemon-start.txt）

### LISTEN しているポート

すべて 127.0.0.1 で受けている。

```text
# cwd: book2-sample/ch15/collateral-app
$ lsof -nP -iTCP -sTCP:LISTEN | awk "NR==1 || /java/" | awk "{print \$1, \$9}" | sort -t: -k2 -n | uniq
COMMAND NAME
java 127.0.0.1:5001
java 127.0.0.1:5002
java 127.0.0.1:5011
java 127.0.0.1:5012
java 127.0.0.1:5013
java 127.0.0.1:5021
java 127.0.0.1:5022
java 127.0.0.1:5023
java 127.0.0.1:5202
[exit 0]
```
（全文: logs/ch15/05-ports.txt）

### 失敗例：sequencer.type = reference

設定ファイルは読めるが、起動時に `Sequencer of type reference is no longer supported`。3.8 は BFT だけ。

```text
# 変更: variants/ch15/sequencer-reference を ch15/collateral-app に上書きした複製で実行
# 差分:
--- ch15/collateral-app/./node/canton.conf	2026-12-12 15:39:13
+++ ./node/canton.conf	2026-12-12 15:40:19
@@ -7,7 +7,7 @@
       storage.type = memory
       public-api.port = 5001   // participant がつなぐ口
       admin-api.port = 5002    // 管理用（Console がつなぐ）
-      sequencer.type = BFT     // 3.8 で選べるのは BFT だけ
+      sequencer.type = reference
     }
   }
   mediators {
$ source <book2-env>/node/env.sh; canton run node/startup.canton -c node/canton.conf --log-file-name=<scratchpad>/b2s/v-seqref.log
2026-12-12 15:40:32,783 [canton-env-ec-44] ERROR c.d.c.l.a.ApiRequestLogger:sequencer=sequencer1 tid:d3b6e9bee048f5d4e9d7a02d280847a2 - Request c.d.c.s.a.v.SequencerInitializationService/InitializeSequencerFromGenesisStateV2 by grpc:/127.0.0.1:54477: failed with UNKNOWN/Sequencer of type reference is no longer supported. Please use a supported sequencer type instead.
java.lang.RuntimeException: Sequencer of type reference is no longer supported. Please use a supported sequencer type instead.
2026-12-12 15:40:32,826 [main] ERROR c.d.c.c.CantonConsoleEnvironment - Request failed for sequencer1.
  GrpcServerError: UNKNOWN/Sequencer of type reference is no longer supported. Please use a supported sequencer type instead.
2026-12-12 15:40:32,830 [main] ERROR c.d.canton.ConsoleScriptRunner - Script execution failed: com.digitalasset.canton.console.CommandFailure: Command execution failed.
[exit 1]
```
（差分のあとは `(^[-+@]|^\$|ERROR|no longer supported|exit)` に合う行だけを抜いたもの。全文: logs/ch15/variant-sequencer-reference.txt）

### 失敗例：ポートの重複

`name already registered: inprocess-grpc-5011`、終了コード 117。

```text
# 変更: variants/ch15/port-conflict を ch15/collateral-app に上書きした複製で実行
# 差分:
--- ch15/collateral-app/./node/canton.conf	2026-12-12 15:39:13
+++ ./node/canton.conf	2026-12-12 15:40:19
@@ -27,7 +27,7 @@
     // 担保権者側（担保権者と代行者をホストする）
     participant2 {
       storage.type = memory
-      ledger-api.port = 5021
+      ledger-api.port = 5011
       http-ledger-api.port = 5023
       admin-api.port = 5022
     }
$ source <book2-env>/node/env.sh; canton run node/startup.canton -c node/canton.conf --log-file-name=<scratchpad>/b2s/v-port.log
2026-12-12 15:40:46,644 [canton-env-ec-41] ERROR c.d.c.p.a.LedgerApiService$:participant=participant2 - Failed to create LedgerApiServer
java.io.IOException: name already registered: inprocess-grpc-5011
2026-12-12 15:40:46,651 [canton-env-ec-38] ERROR c.d.c.e.CantonNodeBootstrapImpl$GenerateOrAwaitNodeTopologyTx:participant=participant2 - .start() failed with exception!
java.io.IOException: name already registered: inprocess-grpc-5011
2026-12-12 15:40:46,658 [canton-env-ec-38] ERROR c.d.c.p.ParticipantNodeBootstrapFactoryImpl$$anon$1:participant=participant2 - Fatal error occurred, crashing the node to recover from invalid state: startup of node participant2 failed
    app//com.digitalasset.canton.error.FatalError$.exitOnFatalError(FatalError.scala:21)
    app//com.digitalasset.canton.error.FatalError$.exitOnFatalError(FatalError.scala:48)
[exit 117]
```
（差分のあとは `(^[-+@]|^\$|ERROR|already|exit)` に合う行だけを抜いたもの。全文: logs/ch15/variant-port-conflict.txt）

## 第16章 Console と DAR

スナップショット：`ch16/collateral-app/`

### Console を対話で使う

remote.conf で daemon につなぐ。標準入力からスクリプトを流し、最後に exit。

```text
# cwd: book2-sample/ch16/collateral-app
$ printf 'participants.all\nparticipant1.health.status\nparticipant1.synchronizers.list_connected()\nexit\n' | canton -c node/remote.conf --no-tty --log-file-name=<scratchpad>/b2s/console.log
Compiling (synthetic)/ammonite/predef/ArgsPredef.sc
Compiling <book2-sample>/ch16/collateral-app/(console)
   _____            _
  / ____|          | |
 | |     __ _ _ __ | |_ ___  _ __
 | |    / _` | '_ \| __/ _ \| '_ \
 | |___| (_| | | | | || (_) | | | |
  \_____\__,_|_| |_|\__\___/|_| |_|

  Welcome to Canton!
  Type `help` to get started. `exit` to leave.


@ res0: Seq[com.digitalasset.canton.console.ParticipantReference] = List(
  Participant 'participant1',
  Participant 'participant2'
)

@ res1: NodeStatus[ParticipantStatus] = Participant id: PAR::participant1::122078e36361dcbd74139ea6ef10f020776de4cbd09e166dcc94a8b20d93d500b45c
Uptime: 51.23407s
Ports: 
	ledger: 5011
	admin: 5012
	json: 5013
Connected synchronizers: 
	local::1220c5b6a809...::38-0
Unhealthy synchronizers: None
Active: true
Components: 
	memory_storage : Ok()
	acs-commitment-processor-manager : Ok()
	ledger api indexer : Ok()
	Synchronizers:
		local::1220c5b6a809...::38-0
			connected-synchronizer : Ok()
			sync-ephemeral-state : Ok()
			sequencer-client : Ok()
			acs-commitment-processor : Ok()
```
（先頭 40 行。全文: logs/ch16/01-console-interactive.txt）

### DAR の投入と確認

upload は participant → パッケージ ID の Map を返す。vetting は両方の participant で期限なし。

```text
# cwd: book2-sample/ch16/collateral-app
$ (cat node/dars.sc; echo exit) | canton -c node/remote.conf --no-tty --log-file-name=<scratchpad>/b2s/console.log
   _____            _
  / ____|          | |
 | |     __ _ _ __ | |_ ___  _ __
 | |    / _` | '_ \| __/ _ \| '_ \
 | |___| (_| | | | | || (_) | | | |
  \_____\__,_|_| |_|\__\___/|_| |_|

  Welcome to Canton!
  Type `help` to get started. `exit` to leave.


@ res0: Seq[String] = List(
  "canton-builtin-admin-workflow-ping",
  "canton-builtin-admin-workflow-acs-replication-alpha"
)

@ res1: Map[com.digitalasset.canton.console.ParticipantReference, String] = Map(
  Participant 'participant1' -> "10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d",
  Participant 'participant2' -> "10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d"
)

@ res2: Seq[DarDescription] = List(
  DarDescription(
    mainPackageId = "10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d",
    name = "collateral-app-main",
    version = "0.0.1",
    description = "collateral-app-main-0.0.1"
  )
)

@ res3: Seq[DarDescription] = List(
  DarDescription(
    mainPackageId = "10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d",
    name = "collateral-app-main",
    version = "0.0.1",
    description = "collateral-app-main-0.0.1"
  )
)

@ res4: Seq[PackageDescription] = List(
  PackageDescription(
    packageId = 10a0688ef52d...,
    name = collateral-app-main,
    version = 0.0.1,
    uploadedAt = 2026-12-12T06:42:22.474055Z,
    size = 113612
  )
)

@ res5: Seq[(ParticipantId, Seq[VettedPackage])] = List(
  (
    PAR::participant1::122078e36361...,
    List(
      VettedPackage(
        packageId = 10a0688ef52d...,
        unbounded
      )
    )
  ),
  (
    PAR::participant2::1220e85f3851...,
    List(
      VettedPackage(
        packageId = 10a0688ef52d...,
        unbounded
      )
    )
  )
)

@ Bye!
[exit 0]
```
（全文: logs/ch16/02-dars-upload.txt）

### パッケージの一覧・再投入

37 パッケージ。同じ DAR の再投入はエラーにならない。`help("dars")` はエラー。

```text
# cwd: book2-sample/ch16/collateral-app
$ (cat node/dars-more.sc; echo exit) | canton -c node/remote.conf --no-tty --log-file-name=<scratchpad>/b2s/console.log
   _____            _
  / ____|          | |
 | |     __ _ _ __ | |_ ___  _ __
 | |    / _` | '_ \| __/ _ \| '_ \
 | |___| (_| | | | | || (_) | | | |
  \_____\__,_|_| |_|\__\___/|_| |_|

  Welcome to Canton!
  Type `help` to get started. `exit` to leave.


@ res0: Int = 37

@ res1: Seq[String] = List(
  "canton-builtin-admin-workflow-acs-replication-alpha",
  "canton-builtin-admin-workflow-ping",
  "collateral-app-main",
  "daml-prim",
  "daml-prim-DA-Exception-ArithmeticError",
  "daml-prim-DA-Exception-AssertionFailed",
  "daml-prim-DA-Exception-GeneralError",
  "daml-prim-DA-Exception-PreconditionFailed",
  "daml-prim-DA-Internal-Erased",
  "daml-prim-DA-Internal-NatSyn",
  "daml-prim-DA-Internal-PromotedText",
  "daml-prim-DA-Types",
  "daml-prim-GHC-Prim",
  "daml-prim-GHC-Stack-Types",
  "daml-prim-GHC-Tuple",
  "daml-prim-GHC-Types",
  "daml-stdlib",
  "daml-stdlib-DA-Action-State-Type",
  "daml-stdlib-DA-Date-Types",
  "daml-stdlib-DA-Internal-Down",
  "daml-stdlib-DA-Internal-Fail-Types",
  "daml-stdlib-DA-Internal-Interface-AnyView-Types",
  "daml-stdlib-DA-Logic-Types",
  "daml-stdlib-DA-Monoid-Types",
  "daml-stdlib-DA-NonEmpty-Types",
  "daml-stdlib-DA-Random-Types",
  "daml-stdlib-DA-Semigroup-Types",
  "daml-stdlib-DA-Set-Types",
  "daml-stdlib-DA-Stack-Types",
  "daml-stdlib-DA-Time-Types",
  "daml-stdlib-DA-Validation-Types",
  "ghc-stdlib-DA-Internal-Any",
  "ghc-stdlib-DA-Internal-Template"
)

@ res2: String = "10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d"

@ res3: Int = 1

@ Error: method dars not found; are you looking for one of the following?
  $participant.dars
  $participant.dars.download
  $participant.dars.get_contents
  $participant.dars.help
  $participant.dars.list
  $participant.dars.upload
  $participant.dars.upload_many
  $participant.dars.validate
  $participant.dars.vetting
  $participant.dars.vetting.disable


@ Bye!
[exit 0]
```
（全文: logs/ch16/03-dars-more.txt）

## 第17章 party・ユーザー・Daml Script をノードへ

スナップショット：`ch17/collateral-app/`

### party とユーザーの作成

parties.enable は PartyId を返す。agent は actAs Agent・readAs Pledgee。

```text
# cwd: book2-sample/ch17/collateral-app
$ (cat node/parties.sc; echo exit) | canton -c node/remote.conf --no-tty --log-file-name=<scratchpad>/b2s/console.log
   _____            _
  / ____|          | |
 | |     __ _ _ __ | |_ ___  _ __
 | |    / _` | '_ \| __/ _ \| '_ \
 | |___| (_| | | | | || (_) | | | |
  \_____\__,_|_| |_|\__\___/|_| |_|

  Welcome to Canton!
  Type `help` to get started. `exit` to leave.


@ custodian: PartyId = Custodian::122078e36361...

@ owner: PartyId = Owner::122078e36361...

@ pledgee: PartyId = Pledgee::1220e85f3851...

@ agent: PartyId = Agent::1220e85f3851...

@ res4: Seq[PartyId] = List(
  participant1::122078e36361...,
  Custodian::122078e36361...,
  Owner::122078e36361...
)

@ res5: Seq[PartyId] = List(
  participant2::1220e85f3851...,
  Pledgee::1220e85f3851...,
  Agent::1220e85f3851...
)

@ res6: Seq[ListPartiesResult] = List(
  ListPartiesResult(
    partyResult = Pledgee::1220e85f3851...,
    participants = List(
      ParticipantSynchronizers(
        participant = PAR::participant2::1220e85f3851...,
        synchronizers = List(
          SynchronizerPermission(
            synchronizerId = local::1220c5b6a809...,
            permission = Submission
          )
        )
      )
    )
  )
)

@ res7: User = User(
  id = "custodian",
  primaryParty = Some(
    value = Custodian::122078e36361...
  ),
  isDeactivated = false,
  annotations = Map(
  ),
  identityProviderId = "",
  primaryPartyAuthentication = false
```
（先頭 60 行。全文: logs/ch17/01-parties-users.txt）

### party ID をシェル変数に

同じ participant にホストされる party は ID の後半（名前空間）が同じ。

```text
# cwd: book2-sample/ch17/collateral-app
$ node/parties.sh
CUSTODIAN=Custodian::122078e36361dcbd74139ea6ef10f020776de4cbd09e166dcc94a8b20d93d500b45c
OWNER=Owner::122078e36361dcbd74139ea6ef10f020776de4cbd09e166dcc94a8b20d93d500b45c
AGENT=Agent::1220e85f385188a53ecb3af9b3a83e0583c3c2074c5872c28f178b7673932b375bce
PLEDGEE=Pledgee::1220e85f385188a53ecb3af9b3a83e0583c3c2074c5872c28f178b7673932b375bce
[exit 0]
```
（全文: logs/ch17/02-parties-env.txt）

### ビルドとテスト（NodeInit を追加）

```text
[dpm build exit 0]
Test Summary (collateral-app-test): 21 passed
[dpm test exit 0]
[exit 0]
```
（差分のあとは `(Test Summary|exit)` に合う行だけを抜いたもの。全文: logs/ch17/03-build-test.txt）

### participant-config と input-file

```text
# cwd: book2-sample/ch17/collateral-app
$ node/make-script-config.sh && cat node/participants.json node/parties.json
{
  "default_participant": {
    "host": "localhost",
    "port": 5011
  },
  "participants": {
    "participant1": {
      "host": "localhost",
      "port": 5011
    },
    "participant2": {
      "host": "localhost",
      "port": 5021
    }
  },
  "party_participants": {
    "Custodian::122078e36361dcbd74139ea6ef10f020776de4cbd09e166dcc94a8b20d93d500b45c": "participant1",
    "Owner::122078e36361dcbd74139ea6ef10f020776de4cbd09e166dcc94a8b20d93d500b45c": "participant1",
    "Pledgee::1220e85f385188a53ecb3af9b3a83e0583c3c2074c5872c28f178b7673932b375bce": "participant2",
    "Agent::1220e85f385188a53ecb3af9b3a83e0583c3c2074c5872c28f178b7673932b375bce": "participant2"
  }
}
{
  "custodian": "Custodian::122078e36361dcbd74139ea6ef10f020776de4cbd09e166dcc94a8b20d93d500b45c",
  "owner": "Owner::122078e36361dcbd74139ea6ef10f020776de4cbd09e166dcc94a8b20d93d500b45c",
  "pledgee": "Pledgee::1220e85f385188a53ecb3af9b3a83e0583c3c2074c5872c28f178b7673932b375bce",
  "agent": "Agent::1220e85f385188a53ecb3af9b3a83e0583c3c2074c5872c28f178b7673932b375bce"
}
[exit 0]
```
（全文: logs/ch17/04-script-config.txt）

### 2台に向けて Daml Script を流す

```text
# cwd: book2-sample/ch17/collateral-app/test
$ dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name NodeInit:initializeOnNodes --participant-config ../node/participants.json --input-file ../node/parties.json --output-file ../node/init-result.json; echo "[dpm script exit $?]"; cat ../node/init-result.json
[INFO] [12/12/2026 15:45:04.754] [RunnerMain-pekko.actor.default-dispatcher-8] [CoordinatedShutdown(pekko://RunnerMain)] Running CoordinatedShutdown with reason [ActorSystemTerminateReason]
[dpm script exit 0]
{
  "assets": ["007dc6bdd679d04191792aef0b7164d4767a3cc56ee5100536a6527d211ac4de4dca1212206b2dcc41df3356b4a7f6b43766270d7211d0ab24b641d2fb17103306fc08c15f", "00fa0acd79e9078da791ef101a383c4ceb39be34194a3652df098244ab0569ce52ca121220ae385d9229da4a759c7a08e91c9fde7dbd62c8af3db4707f8c503db70ef94790"],
  "requestCid": "00f35abfe4f2585004d8c4d89bb4dbfd23d6cb854576e201283f7e611220614e47ca1212205c61840beb8a7ee7a425ba662166b01140cd212929bb670082e0f01e51123d10",
  "agentRole": "00fc8584461b944d75aaad810788d9ec7f6d456ed8eb8ec01168aadefd86f32541ca121220625076ef38a7766e5a206aa3a70ce77ff0c4338ab2b6375bacbb0c2413650e26"
}
[exit 0]
```
（全文: logs/ch17/05-script-on-nodes.txt）

### participant ごとの ACS

participant1 には Asset 2件と PledgeRequest、participant2 には PledgeRequest と CollateralAgent。

```text
# cwd: book2-sample/ch17/collateral-app
$ (cat node/acs.sc; echo exit) | canton -c node/remote.conf --no-tty --log-file-name=<scratchpad>/b2s/console.log
   _____            _
  / ____|          | |
 | |     __ _ _ __ | |_ ___  _ __
 | |    / _` | '_ \| __/ _ \| '_ \
 | |___| (_| | | | | || (_) | | | |
  \_____\__,_|_| |_|\__\___/|_| |_|

  Welcome to Canton!
  Type `help` to get started. `exit` to leave.


@ 
@ defined function show

@ participant1: Asset JGB-10Y witnesses=Custodian,Owner
participant1: Asset JGB-5Y witnesses=Custodian,Owner
participant1: PledgeRequest JGB-10Y witnesses=Owner


@ participant2: PledgeRequest JGB-10Y witnesses=Pledgee
participant2: CollateralAgent - witnesses=Agent,Pledgee


@ Bye!
[exit 0]
```
（全文: logs/ch17/06-acs-per-node.txt）

### 別の participant から提出 → 失敗

`NO_SYNCHRONIZER_ON_WHICH_ALL_SUBMITTERS_CAN_SUBMIT`、HTTP 404。

```text
# cwd: book2-sample/ch17/collateral-app
$ eval "$(node/parties.sh)"
jq -n --arg p "$PLEDGEE" --arg a "$AGENT" "{commands:{commands:[{CreateCommand:{templateId:\"#collateral-app-main:Collateral.Agent:CollateralAgent\",createArguments:{pledgee:\$p,agent:\$a}}}],commandId:\"wrong-node-1\",userId:\"pledgee\",actAs:[\$p]}}" \
| curl -s -w "\nHTTP %{http_code}\n" -X POST localhost:5013/v2/commands/submit-and-wait-for-transaction -H "Content-Type: application/json" -d @-
{"code":"NO_SYNCHRONIZER_ON_WHICH_ALL_SUBMITTERS_CAN_SUBMIT","cause":"This participant cannot submit as the given submitter on any connected synchronizer","correlationId":null,"traceId":"07eb487500b4901351a522b5e0690514","context":{"participant":"participant1","unknownSubmitter":"Pledgee::1220e85f385188a53ecb3af9b3a83e0583c3c2074c5872c28f178b7673932b375bce","category":"11","tid":"07eb487500b4901351a522b5e0690514","definite_answer":"false"},"resources":[],"errorCategory":11,"grpcCodeValue":5,"retryInfo":null,"definiteAnswer":null}
HTTP 404
[exit 0]
```
（全文: logs/ch17/07-submit-on-wrong-node.txt）

### プロトコルの版

38。connect_local は Unit を返す。

```text
# cwd: book2-sample/ch17/collateral-app
$ printf 'participant1.synchronizers.list_connected()\nparticipant1.synchronizers.list_connected().map(_.physicalSynchronizerId.protocolVersion)\nsequencer1.synchronizer_parameters.static.get().protocolVersion\nexit\n' | canton -c node/remote.conf --no-tty --log-file-name=<scratchpad>/b2s/console.log
   _____            _
  / ____|          | |
 | |     __ _ _ __ | |_ ___  _ __
 | |    / _` | '_ \| __/ _ \| '_ \
 | |___| (_| | | | | || (_) | | | |
  \_____\__,_|_| |_|\__\___/|_| |_|

  Welcome to Canton!
  Type `help` to get started. `exit` to leave.


@ res0: Seq[ListConnectedSynchronizersResult] = List(
  ListConnectedSynchronizersResult(
    synchronizerAlias = Synchronizer 'collateral',
    physicalSynchronizerId = local::1220c5b6a809...::38-0,
    healthy = true
  )
)

@ res1: Seq[ProtocolVersion] = List(
  38
)

@ res2: ProtocolVersion = 38

@ Bye!
[exit 0]
```
（全文: logs/ch17/08-protocol-version.txt）

## 第18章 JSON Ledger API

スナップショット：`ch18/collateral-app/`

### （2026-12-13）daemon を動かしたまま --dar なしの sandbox を起動して 18.2 の curl を流す

daemon（5001〜5202）と sandbox（6864〜6869）のポートは重ならず、同時に動く。18.2 の出力は daemon なしで取った ch14/12-sandbox-dars-upload.txt と同じ。sandbox を止めた後も daemon は応答する。

```text
# cwd: book2-sample/ch18/collateral-app
# daemon のターミナル：第15章の daemon
$ canton daemon -c node/canton.conf --bootstrap node/bootstrap.canton
BOOTSTRAP-DONE
# BOOTSTRAP-DONE まで 30 秒（計測は記録用のスクリプトによる）
# sandbox のターミナル（本文 18.2 の1つ目）：--dar なしの sandbox（canton のログは scratchpad に出すため、起動したディレクトリは scratchpad）
$ dpm sandbox
sandbox listening at ports: 6865(gRPC) and 6864(HTTP)
Canton sandbox is ready.
# ready まで 29 秒
# curl のターミナル（本文 18.2 の2つ目）：本文 18.2 のコマンド
$ curl -s localhost:6864/v2/packages | jq '.packageIds | length'
34
$ curl -s -w '\n[HTTP %{http_code}]\n' -X POST localhost:6864/v2/dars -H "Content-Type: application/octet-stream" --data-binary @main/.daml/dist/collateral-app-main-0.0.1.dar
{}
[HTTP 200]
$ curl -s localhost:6864/v2/packages | jq '.packageIds | length'
37
$ curl -s localhost:6864/v2/packages | jq -r '.packageIds[]' | grep '^10a0688e'
10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d
$ curl -s localhost:6864/v2/packages/10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d/status; echo
{"packageStatus":"PACKAGE_STATUS_REGISTERED"}
$ curl -s -w '\n[HTTP %{http_code}]\n' -X POST localhost:6864/v2/dars -H "Content-Type: application/octet-stream" --data-binary @main/.daml/dist/collateral-app-main-0.0.1.dar
{}
[HTTP 200]
# sandbox を動かしたまま daemon 側の JSON Ledger API に問い合わせる
$ curl -s localhost:5013/v2/state/ledger-end; echo
{"offset":18,"synchronizerTimes":[]}
$ curl -s localhost:5023/v2/state/ledger-end; echo
{"offset":13,"synchronizerTimes":[]}
$ lsof -nP -iTCP -sTCP:LISTEN | awk 'NR==1 || /java/' | awk '{print $1, ($2=="14271" ? "daemon" : ($2=="15655" ? "sandbox" : "other")), $9}' | sort -t: -k2 -n | uniq
COMMAND other NAME
java daemon 127.0.0.1:5001
java daemon 127.0.0.1:5002
java daemon 127.0.0.1:5011
java daemon 127.0.0.1:5012
java daemon 127.0.0.1:5013
java daemon 127.0.0.1:5021
java daemon 127.0.0.1:5022
java daemon 127.0.0.1:5023
java daemon 127.0.0.1:5202
java sandbox 127.0.0.1:6864
java sandbox 127.0.0.1:6865
java sandbox 127.0.0.1:6866
java sandbox 127.0.0.1:6867
java sandbox 127.0.0.1:6868
java sandbox 127.0.0.1:6869
$ （sandbox のターミナルで Ctrl+C）
# sandbox を SIGINT で停止（2 秒）
$ curl -s localhost:5013/v2/state/ledger-end; echo
{"offset":18,"synchronizerTimes":[]}
$ kill <canton daemon の pid>
# daemon を停止した（2 秒）
[exit 0]
```
（全文: logs/ch18/00-daemon-and-sandbox.txt）

### ledger-end

participant ごとに offset は別。

```text
# cwd: book2-sample/ch18/collateral-app
$ curl -s localhost:5013/v2/state/ledger-end; echo; curl -s localhost:5023/v2/state/ledger-end; echo
{"offset":43,"synchronizerTimes":[]}
{"offset":33,"synchronizerTimes":[]}
[exit 0]
```
（全文: logs/ch18/01-ledger-end.txt）

### ACS の生の JSON

None の lock は createArgument から省かれる。templateId はパッケージ ID 形式で返る。

```text
# cwd: book2-sample/ch18/collateral-app
$ cat api/acs-raw.sh; api/acs-raw.sh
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
{
  "workflowId": "",
  "contractEntry": {
    "JsActiveContract": {
      "createdEvent": {
        "offset": 35,
        "nodeId": 0,
        "contractId": "007dc6bdd679d04191792aef0b7164d4767a3cc56ee5100536a6527d211ac4de4dca1212206b2dcc41df3356b4a7f6b43766270d7211d0ab24b641d2fb17103306fc08c15f",
        "templateId": "10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Asset:Asset",
        "contractKey": null,
        "contractKeyHash": "",
        "createArgument": {
          "custodian": "Custodian::122078e36361dcbd74139ea6ef10f020776de4cbd09e166dcc94a8b20d93d500b45c",
          "owner": "Owner::122078e36361dcbd74139ea6ef10f020776de4cbd09e166dcc94a8b20d93d500b45c",
          "instrumentId": "JGB-10Y",
          "amount": "100.0000000000"
        },
        "createdEventBlob": "",
        "interfaceViews": [],
        "witnessParties": [
          "Owner::122078e36361dcbd74139ea6ef10f020776de4cbd09e166dcc94a8b20d93d500b45c"
        ],
        "signatories": [
          "Custodian::122078e36361dcbd74139ea6ef10f020776de4cbd09e166dcc94a8b20d93d500b45c",
          "Owner::122078e36361dcbd74139ea6ef10f020776de4cbd09e166dcc94a8b20d93d500b45c"
        ],
        "observers": [],
        "createdAt": "2026-12-12T06:44:57.718334Z",
        "packageName": "collateral-app-main",
        "representativePackageId": "10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d",
        "acsDelta": true
      },
      "synchronizerId": "local::1220c5b6a8097a048c7e43289805306fa7cc1dbbc45d8d264f304d65077204019bfd",
      "reassignmentCounter": 0,
      "recordTime": "2026-12-12T06:44:59.489643Z"
    }
  },
  "streamContinuationToken": "CgIIChIEYWBghg=="
}
[exit 0]
```
（全文: logs/ch18/02-acs-raw.txt）

### 2つの party で ACS を引く

```text
# cwd: book2-sample/ch18/collateral-app
$ source api/env.sh; api/acs.sh $P1 $OWNER; api/acs.sh $P2 $PLEDGEE; api/acs.sh $P2 $AGENT; echo "--- p2 に Owner を問い合わせる"; api/acs.sh $P2 $OWNER
ledger-end: 43
Collateral.Asset:Asset 007dc6bdd679d0419179… {"instrumentId":"JGB-10Y","amount":"100.0000000000"}
Collateral.Asset:Asset 00fa0acd79e9078da791… {"instrumentId":"JGB-5Y","amount":"50.0000000000"}
Collateral.Pledge:PledgeRequest 00f35abfe4f2585004d8… {"pledgeId":"PLEDGE-001","instrumentId":"JGB-10Y","minAmount":"50.0000000000"}
ledger-end: 33
Collateral.Pledge:PledgeRequest 00f35abfe4f2585004d8… {"pledgeId":"PLEDGE-001","instrumentId":"JGB-10Y","minAmount":"50.0000000000"}
Collateral.Agent:CollateralAgent 00fc8584461b944d75aa… {}
ledger-end: 33
Collateral.Agent:CollateralAgent 00fc8584461b944d75aa… {}
--- p2 に Owner を問い合わせる
ledger-end: 33
Collateral.Pledge:PledgeRequest 00f35abfe4f2585004d8… {"pledgeId":"PLEDGE-001","instrumentId":"JGB-10Y","minAmount":"50.0000000000"}
[exit 0]
```
（全文: logs/ch18/03-acs-two-parties.txt）

### commands を1段で書く → 400

`Missing required field at 'commands.commands'`。

```text
# cwd: book2-sample/ch18/collateral-app
$ api/flat-commands.sh
Invalid value for: body (Missing required field at 'commands.commands', Missing required field at 'commands.commandId', Missing required field at 'commands.actAs')
HTTP 400
[exit 0]
```
（全文: logs/ch18/04-flat-commands.txt）

### 担保の差し入れ（AcceptPledge）

```text
# cwd: book2-sample/ch18/collateral-app
$ cat api/accept-pledge.sh; REQ=$(jq -r .requestCid node/init-result.json); ASSET=$(jq -r '.assets[0]' node/init-result.json); api/accept-pledge.sh $REQ $ASSET
#!/bin/bash
# 保有者が participant1 から、担保の依頼（PledgeRequest）に資産を指定して応じる（AcceptPledge）
# 使い方: api/accept-pledge.sh <PledgeRequest の contractId> <Asset の contractId>
source api/env.sh
jq -n --arg tid "$PKG:Collateral.Pledge:PledgeRequest" --arg cid "$1" --arg asset "$2" --arg owner "$OWNER" '{
  commands: {
    commands: [ { ExerciseCommand: { templateId: $tid, contractId: $cid, choice: "AcceptPledge", choiceArgument: { assetCid: $asset } } } ],
    commandId: ("accept-" + (now | tostring)),
    userId: "owner",
    actAs: [ $owner ]
  }
}' | curl -s -X POST $P1/v2/commands/submit-and-wait-for-transaction -H 'Content-Type: application/json' -d @- | events
ArchivedEvent Collateral.Pledge:PledgeRequest 00f35abfe4f2585004d8… 
ArchivedEvent Collateral.Asset:Asset 007dc6bdd679d0419179… 
CreatedEvent Collateral.Asset:Asset 006af63b2d81b7815188… 
[exit 0]
```
（全文: logs/ch18/05-accept-pledge.txt）

### 差し入れ後の ACS

```text
# cwd: book2-sample/ch18/collateral-app
$ source api/env.sh; api/acs.sh $P1 $OWNER; api/acs.sh $P2 $PLEDGEE
ledger-end: 48
Collateral.Asset:Asset 00fa0acd79e9078da791… {"instrumentId":"JGB-5Y","amount":"50.0000000000"}
Collateral.Asset:Asset 006af63b2d81b7815188… {"instrumentId":"JGB-10Y","amount":"100.0000000000","lock":{"pledgee":"Pledgee::1220e85f385188a53ecb3af9b3a83e0583c3c2074c5872c28f178b7673932b375bce","pledgeId":"PLEDGE-001"}}
ledger-end: 38
Collateral.Agent:CollateralAgent 00fc8584461b944d75aa… {}
Collateral.Asset:Asset 006af63b2d81b7815188… {"instrumentId":"JGB-10Y","amount":"100.0000000000","lock":{"pledgee":"Pledgee::1220e85f385188a53ecb3af9b3a83e0583c3c2074c5872c28f178b7673932b375bce","pledgeId":"PLEDGE-001"}}
[exit 0]
```
（全文: logs/ch18/06-acs-after-pledge.txt）

### 返却の依頼

```text
# cwd: book2-sample/ch18/collateral-app
$ source api/env.sh; LOCKED=$(api/cid.sh $P1 $OWNER Collateral.Asset:Asset ".lock != null"); echo "LOCKED=${LOCKED:0:20}…"; api/request-withdrawal.sh $LOCKED; echo "--- 担保権者（p2）から見た依頼"; api/acs.sh $P2 $PLEDGEE
LOCKED=006af63b2d81b7815188…
CreatedEvent Collateral.Pledge:WithdrawalRequest 00897ed1172120310c14… 
--- 担保権者（p2）から見た依頼
ledger-end: 40
Collateral.Agent:CollateralAgent 00fc8584461b944d75aa… {}
Collateral.Asset:Asset 006af63b2d81b7815188… {"instrumentId":"JGB-10Y","amount":"100.0000000000","lock":{"pledgee":"Pledgee::1220e85f385188a53ecb3af9b3a83e0583c3c2074c5872c28f178b7673932b375bce","pledgeId":"PLEDGE-001"}}
Collateral.Pledge:WithdrawalRequest 00897ed1172120310c14… {"assetCid":"006af63b2d81b7815188000cc25dc78a64334d57d876c8ad26eec1a6354ce72e3dca1212204b53fee5ea3402f71e1d992f83c9153f70f637aecbe8be6edcc0ec7f906bf4e9"}
[exit 0]
```
（全文: logs/ch18/07-request-withdrawal.txt）

### 代行者の評価（readAs）

```text
# cwd: book2-sample/ch18/collateral-app
$ source api/env.sh; ROLE=$(api/cid.sh $P2 $AGENT Collateral.Agent:CollateralAgent); LOCKED=$(api/cid.sh $P2 $PLEDGEE Collateral.Asset:Asset ".lock != null")
echo "--- readAs なし"; api/agent-valuate.sh $ROLE $LOCKED 98.5
echo "--- readAs に担保権者"; api/agent-valuate.sh $ROLE $LOCKED 98.5 $PLEDGEE
--- readAs なし
{"code":"CONTRACT_NOT_FOUND","cause":"Contract could not be found with id 006af63b2d81b7815188000cc25dc78a64334d57d876c8ad26eec1a6354ce72e3dca1212204b53fee5ea3402f71e1d992f83c9153f70f637aecbe8be6edcc0ec7f906bf4e9"}
HTTP 404
--- readAs に担保権者
ExercisedEvent Collateral.Agent:CollateralAgent 00fc8584461b944d75aa… 9850.0000000000
HTTP 200
[exit 0]
```
（全文: logs/ch18/08-agent-valuate.txt）

### 開示のための blob：cumulative に wildcardFilter を直接書いた形では空

identifierFilter で包まずに wildcardFilter を書いた形。blob が空で MISSING_FIELD 400。

```text
# cwd: book2-sample/ch18/collateral-app
$ source api/env.sh; ROLE=$(api/cid.sh $P2 $AGENT Collateral.Agent:CollateralAgent); REQ=$(api/cid.sh $P2 $PLEDGEE Collateral.Pledge:WithdrawalRequest); LOCKED=$(api/cid.sh $P2 $PLEDGEE Collateral.Asset:Asset ".lock != null")
echo "--- 開示なし"; api/agent-approve.sh $ROLE $REQ
echo "--- 担保権者が依頼だけを開示"; api/disclose.sh $REQ > /tmp/b2-disclosed1.json; jq -c ".[] | {templateId, contractId: (.contractId[0:20]), blobBytes: (.createdEventBlob | length), synchronizerId: (.synchronizerId[0:20])}" /tmp/b2-disclosed1.json; api/agent-approve.sh $ROLE $REQ /tmp/b2-disclosed1.json
echo "--- 担保権者が依頼と担保の2件を開示"; api/disclose.sh $REQ $LOCKED > /tmp/b2-disclosed2.json; jq -c ".[] | {templateId, contractId: (.contractId[0:20]), blobBytes: (.createdEventBlob | length)}" /tmp/b2-disclosed2.json; api/agent-approve.sh $ROLE $REQ /tmp/b2-disclosed2.json
--- 開示なし
{"code":"CONTRACT_NOT_FOUND","cause":"Contract could not be found with id 00897ed1172120310c1477917cf2d77b2bdfe5e36fbfe270cb2c9784d1284f68ccca1212208b1a43dad5c39bbf684b7a3270e1cf806784aab86672b476e26c09a42677356f"}
HTTP 404
--- 担保権者が依頼だけを開示
{"templateId":"10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Pledge:WithdrawalRequest","contractId":"00897ed1172120310c14","blobBytes":0,"synchronizerId":"local::1220c5b6a8097"}
{"code":"MISSING_FIELD","cause":"The submitted command is missing a mandatory field: DisclosedContract.createdEventBlob"}
HTTP 400
--- 担保権者が依頼と担保の2件を開示
{"templateId":"10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Asset:Asset","contractId":"006af63b2d81b7815188","blobBytes":0}
{"templateId":"10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Pledge:WithdrawalRequest","contractId":"00897ed1172120310c14","blobBytes":0}
{"code":"MISSING_FIELD","cause":"The submitted command is missing a mandatory field: DisclosedContract.createdEventBlob"}
HTTP 400
[exit 0]
```
（全文: logs/ch18/note-wildcard-filter-blob-empty.txt）

### （2026-12-13）filter の2つの形の比較（sandbox）

identifierFilter.WildcardFilter なら blob が入る。直接書いた形はエラーにならず同じ3件を blob 0 で返す。blob=false のときの結果は2つの形で同じ。

```text
# cwd: book2-sample/ch14/collateral-app。新しい sandbox（main の DAR）に Init:initialize を流した後、保有者の ACS を2つの形の filter で取った
# misplaced: cumulative の要素に wildcardFilter を直接書いた形（第18章の旧コード）。identifierFilter: cumulative の要素の identifierFilter に WildcardFilter を書いた形
$ wild.sh http://localhost:6864 $OWNER
--- misplaced includeCreatedEventBlob=false
{"template":"Collateral.Asset:Asset","contractId":"004069d74dcefcf7c58d","blobChars":0}
{"template":"Collateral.Asset:Asset","contractId":"007095e4b2b55e658187","blobChars":0}
{"template":"Collateral.Pledge:PledgeRequest","contractId":"00880cb28587b78b1a69","blobChars":0}
--- misplaced includeCreatedEventBlob=true
{"template":"Collateral.Asset:Asset","contractId":"004069d74dcefcf7c58d","blobChars":0}
{"template":"Collateral.Asset:Asset","contractId":"007095e4b2b55e658187","blobChars":0}
{"template":"Collateral.Pledge:PledgeRequest","contractId":"00880cb28587b78b1a69","blobChars":0}
--- identifierFilter includeCreatedEventBlob=false
{"template":"Collateral.Asset:Asset","contractId":"004069d74dcefcf7c58d","blobChars":0}
{"template":"Collateral.Asset:Asset","contractId":"007095e4b2b55e658187","blobChars":0}
{"template":"Collateral.Pledge:PledgeRequest","contractId":"00880cb28587b78b1a69","blobChars":0}
--- identifierFilter includeCreatedEventBlob=true
{"template":"Collateral.Asset:Asset","contractId":"004069d74dcefcf7c58d","blobChars":816}
{"template":"Collateral.Asset:Asset","contractId":"007095e4b2b55e658187","blobChars":812}
{"template":"Collateral.Pledge:PledgeRequest","contractId":"00880cb28587b78b1a69","blobChars":840}
[exit 0]
```
（全文: logs/ch18/note-wildcard-filter-forms.txt）

### 開示で返却を承認

```text
# cwd: book2-sample/ch18/collateral-app
$ source api/env.sh; ROLE=$(api/cid.sh $P2 $AGENT Collateral.Agent:CollateralAgent); REQ=$(api/cid.sh $P2 $PLEDGEE Collateral.Pledge:WithdrawalRequest); LOCKED=$(api/cid.sh $P2 $PLEDGEE Collateral.Asset:Asset ".lock != null")
echo "--- 開示なし"; api/agent-approve.sh $ROLE $REQ
echo "--- 担保権者が依頼だけを開示"; api/disclose.sh $REQ > api/out/disclosed1.json; jq -c ".[] | {templateId, contractId: (.contractId[0:20]), blobBytes: (.createdEventBlob | length), synchronizerId: (.synchronizerId[0:20])}" api/out/disclosed1.json; api/agent-approve.sh $ROLE $REQ api/out/disclosed1.json
echo "--- 担保権者が依頼と担保の2件を開示"; api/disclose.sh $REQ $LOCKED > api/out/disclosed2.json; jq -c ".[] | {templateId, contractId: (.contractId[0:20]), blobBytes: (.createdEventBlob | length)}" api/out/disclosed2.json; api/agent-approve.sh $ROLE $REQ api/out/disclosed2.json
--- 開示なし
{"code":"CONTRACT_NOT_FOUND","cause":"Contract could not be found with id 00897ed1172120310c1477917cf2d77b2bdfe5e36fbfe270cb2c9784d1284f68ccca1212208b1a43dad5c39bbf684b7a3270e1cf806784aab86672b476e26c09a42677356f"}
HTTP 404
--- 担保権者が依頼だけを開示
{"templateId":"10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Pledge:WithdrawalRequest","contractId":"00897ed1172120310c14","blobBytes":884,"synchronizerId":"local::1220c5b6a8097"}
{"code":"CONTRACT_NOT_FOUND","cause":"Contract could not be found with id 006af63b2d81b7815188000cc25dc78a64334d57d876c8ad26eec1a6354ce72e3dca1212204b53fee5ea3402f71e1d992f83c9153f70f637aecbe8be6edcc0ec7f906bf4e9"}
HTTP 404
--- 担保権者が依頼と担保の2件を開示
{"templateId":"10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Asset:Asset","contractId":"006af63b2d81b7815188","blobBytes":1064}
{"templateId":"10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Pledge:WithdrawalRequest","contractId":"00897ed1172120310c14","blobBytes":884}
HTTP 200
[exit 0]
```
（全文: logs/ch18/09-agent-approve-disclosure.txt）

### 返却後の ACS

```text
# cwd: book2-sample/ch18/collateral-app
$ source api/env.sh; api/acs.sh $P1 $OWNER; api/acs.sh $P2 $PLEDGEE
ledger-end: 59
Collateral.Asset:Asset 00fa0acd79e9078da791… {"instrumentId":"JGB-5Y","amount":"50.0000000000"}
Collateral.Asset:Asset 0015a0ed18d251a58538… {"instrumentId":"JGB-10Y","amount":"100.0000000000"}
ledger-end: 48
Collateral.Agent:CollateralAgent 00fc8584461b944d75aa… {}
[exit 0]
```
（全文: logs/ch18/10-acs-after-release.txt）

## 第19章 Java コード生成

スナップショット：`ch19/collateral-app/`

### Maven 3.9.16 の入手と sha512 の照合（book2-env の記録の写し）

```text
# 出どころ: book2-env/logs/14-maven.log（2026-12-12、book2-env/RUNLOG-env.md 14-maven）をそのまま写した。第19章 19.2 の Maven の入手。cwd は book2-env
$ cd dist && curl -sSLO https://dlcdn.apache.org/maven/maven-3/3.9.16/binaries/apache-maven-3.9.16-bin.tar.gz && curl -sSL https://dlcdn.apache.org/maven/maven-3/3.9.16/binaries/apache-maven-3.9.16-bin.tar.gz.sha512 && echo && shasum -a 512 apache-maven-3.9.16-bin.tar.gz && tar xzf apache-maven-3.9.16-bin.tar.gz && ./apache-maven-3.9.16/bin/mvn -v
831a8591fe20c8243b1dbe7d71e3244f31d1665b0804b2e825e38cbbe5ce0cafb8338851f90780735568773e0a6cd07bbec107cda0b896b008b861075358b6f6
831a8591fe20c8243b1dbe7d71e3244f31d1665b0804b2e825e38cbbe5ce0cafb8338851f90780735568773e0a6cd07bbec107cda0b896b008b861075358b6f6  apache-maven-3.9.16-bin.tar.gz
Apache Maven 3.9.16 (2bdd9fddda4b155ebf8000e807eb73fd829a51d5)
Maven home: <book2-env>/dist/apache-maven-3.9.16
Java version: 17.0.6, vendor: Azul Systems, Inc., runtime: /Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home
Default locale: en_JP, platform encoding: UTF-8
OS name: "mac os x", version: "15.2", arch: "aarch64", family: "mac"
[exit 0, 1s]
```
（全文: logs/ch19/00-maven-install.txt）

### codegen

18 ファイル。

```text
# cwd: book2-sample/ch19/collateral-app
$ dpm codegen-java main/.daml/dist/collateral-app-main-0.0.1.dar=com.example -o clients/java/src/main/java; echo "[codegen exit $?]"; find clients/java/src/main/java -name "*.java" | sort | head -40; find clients/java/src/main/java -name "*.java" | wc -l
Reading configuration from command line input: main/.daml/dist/collateral-app-main-0.0.1.dar=com.example,-o,clients/java/src/main/java
[codegen exit 0]
clients/java/src/main/java/com/example/collateral/agent/AgentApproveWithdrawal.java
clients/java/src/main/java/com/example/collateral/agent/AgentValuate.java
clients/java/src/main/java/com/example/collateral/agent/CollateralAgent.java
clients/java/src/main/java/com/example/collateral/asset/Asset.java
clients/java/src/main/java/com/example/collateral/asset/Merge.java
clients/java/src/main/java/com/example/collateral/asset/Pledge.java
clients/java/src/main/java/com/example/collateral/asset/PledgeLock.java
clients/java/src/main/java/com/example/collateral/asset/Release.java
clients/java/src/main/java/com/example/collateral/asset/Split.java
clients/java/src/main/java/com/example/collateral/asset/Valuate.java
clients/java/src/main/java/com/example/collateral/pledge/AcceptPledge.java
clients/java/src/main/java/com/example/collateral/pledge/ApproveWithdrawal.java
clients/java/src/main/java/com/example/collateral/pledge/PledgeRequest.java
clients/java/src/main/java/com/example/collateral/pledge/RejectPledge.java
clients/java/src/main/java/com/example/collateral/pledge/RejectWithdrawal.java
clients/java/src/main/java/com/example/collateral/pledge/WithdrawalRequest.java
clients/java/src/main/java/com/example/da/internal/template/Archive.java
clients/java/src/main/java/com/example/da/types/Tuple2.java
      18
[exit 0]
```
（全文: logs/ch19/01-codegen-java.txt）

### mvn compile

Filter の定数は HIDE_CREATED_EVENT_BLOB（EXCLUDE_… ではない）。StatusProto には grpc-protobuf の依存が要る。

```text
$ mvn -B -q compile; echo "[mvn exit $?]"
[mvn exit 0]
[exit 0]
```
（差分のあとは `(^\$|BUILD|ERROR|exit)` に合う行だけを抜いたもの。全文: logs/ch19/02-mvn-compile.txt）

### 実行

消費する exercise は LEDGER_EFFECTS では Exercised だけで Archived イベントは出ない。assert の失敗は FAILED_PRECONDITION / DAML_FAILURE、アーカイブ済みは NOT_FOUND / CONTRACT_NOT_FOUND。

```text
# cwd: book2-sample/ch19/collateral-app
$ eval "$(node/parties.sh)"; export CUSTODIAN OWNER PLEDGEE; cd clients/java && mvn -B -q exec:java 2>&1 | grep -v SLF4J; echo "[mvn exit ${PIPESTATUS[0]}]"
1. create  : offset=62 | Created Asset
2. split   : offset=65 | Exercised Asset.Split | Created Asset | Created Asset
   result  : _1=00b60cd2835929b9… _2=002ab84461f72a69…
3. valuate : offset=69 | Exercised Asset.Valuate → 4960.0000000000
4. request : offset=51 | Created PledgeRequest
5. accept  : offset=74 | Exercised PledgeRequest.AcceptPledge | Exercised Asset.Pledge | Created Asset
6. withdraw: offset=77 | Created WithdrawalRequest
7. approve : offset=60 | Exercised WithdrawalRequest.ApproveWithdrawal | Exercised Asset.Release | Created Asset → 001127373268ce06…
8a. split 100 of 30: status=FAILED_PRECONDITION reason=DAML_FAILURE
    DAML_FAILURE(9,3394900b): Interpretation error: Error: User failure: UNHANDLED_EXCEPTION/DA.Exception.AssertionFailed:AssertionFailed (error category 9): 分割する数量…
8b. split archived : status=NOT_FOUND reason=CONTRACT_NOT_FOUND
    CONTRACT_NOT_FOUND(11,3df77066): Contract could not be found with id 00c59403d6b0c3bd53c3cb6429543efd167a528c5ddc31bc0a3a997656c4cafe10ca1212205ebba241191ca4c14…
[mvn exit 0]
[exit 0]
```
（全文: logs/ch19/03-run.txt）

## 第20章 TypeScript コード生成と画面

スナップショット：`ch20/collateral-app/`

### codegen js

生成された package.json の版は 3.8.0、@daml/types は 3.8.1。

```text
# cwd: book2-sample/ch20/collateral-app
$ dpm codegen-js main/.daml/dist/collateral-app-main-0.0.1.dar -o clients/ts/daml.js; echo "[codegen exit $?]"; ls clients/ts/daml.js; cat clients/ts/daml.js/collateral-app-main-0.0.1/package.json
Reading configuration from command line input: main/.daml/dist/collateral-app-main-0.0.1.dar,-o,clients/ts/daml.js
[codegen exit 0]
collateral-app-main-0.0.1
daml-prim-DA-Exception-ArithmeticError-1.0.0
daml-prim-DA-Exception-AssertionFailed-1.0.0
daml-prim-DA-Exception-GeneralError-1.0.0
daml-prim-DA-Exception-PreconditionFailed-1.0.0
daml-prim-DA-Types-1.0.0
daml-prim-GHC-Tuple-1.0.0
daml-prim-GHC-Types-1.0.0
daml-stdlib-DA-Date-Types-1.0.0
daml-stdlib-DA-Internal-Down-1.0.0
daml-stdlib-DA-Logic-Types-1.0.0
daml-stdlib-DA-Monoid-Types-1.0.0
daml-stdlib-DA-NonEmpty-Types-1.0.0
daml-stdlib-DA-Random-Types-1.0.0
daml-stdlib-DA-Semigroup-Types-1.0.0
daml-stdlib-DA-Set-Types-1.0.0
daml-stdlib-DA-Stack-Types-1.0.0
daml-stdlib-DA-Time-Types-1.0.0
daml-stdlib-DA-Validation-Types-1.0.0
ghc-stdlib-DA-Internal-Template-1.0.0
{
  "private": true,
  "name": "@daml.js/collateral-app-main-0.0.1",
  "version": "3.8.0",
  "license": "UNLICENSED",
  "main": "lib/index.js",
  "types": "lib/index.d.ts",
  "description": "Generated by `dpm codegen-js` from SDK 3.8.0",
  "dependencies": {
    "@mojotech/json-type-validation": "^3.1.0",
    "@daml.js/daml-prim-DA-Types-1.0.0": "file:../daml-prim-DA-Types-1.0.0",
    "@daml.js/ghc-stdlib-DA-Internal-Template-1.0.0": "file:../ghc-stdlib-DA-Internal-Template-1.0.0"
  },
  "peerDependencies": {
    "@daml/types": "3.8.1"
  }
}
[exit 0]
```
（全文: logs/ch20/01-codegen-js.txt）

### npm install

```text
# cwd: book2-sample/ch20/collateral-app/clients/ts
$ npm install --no-audit --no-fund 2>&1 | tail -5; echo "[npm exit ${PIPESTATUS[0]}]"; npm ls --depth=1 2>/dev/null | head -20
npm warn deprecated lodash.isequal@4.5.0: This package is deprecated. Use require('node:util').isDeepStrictEqual instead.

added 11 packages in 1s
[npm exit 0]
collateral-ts-client@ <book2-sample>/ch20/collateral-app/clients/ts
├─┬ @daml.js/collateral-app-main-0.0.1@3.8.0 -> ./daml.js/collateral-app-main-0.0.1
│ ├── @daml.js/daml-prim-DA-Types-1.0.0@3.8.0 -> ./daml.js/daml-prim-DA-Types-1.0.0
│ ├── @daml.js/ghc-stdlib-DA-Internal-Template-1.0.0@3.8.0 -> ./daml.js/ghc-stdlib-DA-Internal-Template-1.0.0
│ ├── @daml/types@3.8.1 deduped
│ └── @mojotech/json-type-validation@3.1.0
├─┬ @daml/types@3.8.1
│ ├── @mojotech/json-type-validation@3.1.0 deduped
│ ├── @types/lodash@4.17.28
│ └── lodash@4.18.1
├─┬ @types/node@22.20.8
│ └── undici-types@6.21.0
└── typescript@5.9.3

[exit 0]
```
（全文: logs/ch20/02-npm-install.txt）

### tsc

```text
# cwd: book2-sample/ch20/collateral-app/clients/ts
$ npx tsc; echo "[tsc exit $?]"; ls dist
[tsc exit 0]
ledger.js
server.js
[exit 0]
```
（全文: logs/ch20/03-tsc.txt）

### サーバの起動と画面

省かれた lock はデコーダが null として受ける。

```text
# cwd: book2-sample/ch20/collateral-app
$ eval "$(node/parties.sh)"; export OWNER
(cd clients/ts && node dist/server.js > ../../api/out/server.log 2>&1 &) ; sleep 2; cat api/out/server.log
echo "--- curl /api/assets"; curl -s 127.0.0.1:8080/api/assets
echo; echo "--- curl /"; curl -s 127.0.0.1:8080/
echo; pkill -f "node dist/server.js"; echo "# サーバを止めた"
Registered template #collateral-app-main:Collateral.Asset:Asset.
Registered template 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Asset:Asset.
Registered template #collateral-app-main:Collateral.Pledge:PledgeRequest.
Registered template 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Pledge:PledgeRequest.
Registered template #collateral-app-main:Collateral.Pledge:WithdrawalRequest.
Registered template 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Pledge:WithdrawalRequest.
Registered template #collateral-app-main:Collateral.Agent:CollateralAgent.
Registered template 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d:Collateral.Agent:CollateralAgent.
listening on http://127.0.0.1:8080 (templateId #collateral-app-main:Collateral.Asset:Asset)
--- curl /api/assets
[
  {
    "contractId": "00fa0acd79e9078d…",
    "custodian": "Custodian",
    "owner": "Owner",
    "instrumentId": "JGB-5Y",
    "amount": "50.0000000000",
    "lock": null
  },
  {
    "contractId": "0015a0ed18d251a5…",
    "custodian": "Custodian",
    "owner": "Owner",
    "instrumentId": "JGB-10Y",
    "amount": "100.0000000000",
    "lock": null
  },
  {
    "contractId": "00b60cd2835929b9…",
    "custodian": "Custodian",
    "owner": "Owner",
    "instrumentId": "JGB-2Y",
    "amount": "30.0000000000",
    "lock": null
```
（先頭 40 行。全文: logs/ch20/04-server-run.txt）

### （2026-12-13）escapeHtml を足したサーバで、タグを含む担保の番号を表示する

別に起動したノードの台帳。`<b>` が `&lt;b&gt;` で出る。

```text
# 2026-12-13。cwd: <scratchpad>/c21/collateral-app（新しく起動した daemon に第16章の dars.sc・第17章の parties.sc・NodeInit:initializeOnNodes を流した台帳）。clients/ts は 20.4 の server.ts に escapeHtml を足したもの（npx tsc は終了コード 0）
$ eval "$(node/parties.sh)"; export OWNER; source api/env.sh
(cd clients/ts && node dist/server.js > ../../api/out/server.log 2>&1 &) ; sleep 2; tail -1 api/out/server.log
echo "--- curl /"; curl -s 127.0.0.1:8080/
listening on http://127.0.0.1:8080 (templateId #collateral-app-main:Collateral.Asset:Asset)
--- curl /
<!DOCTYPE html><html lang="ja"><meta charset="utf-8"><title>保有資産</title>
<h1>保有資産（Owner）</h1>
<table><tr><th>銘柄</th><th>数量</th><th>担保</th></tr>
<tr><td>JGB-10Y</td><td>100.0000000000</td><td>-</td></tr>
<tr><td>JGB-5Y</td><td>50.0000000000</td><td>-</td></tr>
</table></html>
# 担保の番号に HTML のタグを含む依頼を作り（api/request-pledge-raw.sh は request-pledge.sh の commandId だけを固定の接頭辞にしたもの）、保有者が JGB-10Y で応じてから、もう一度表を取る
$ api/request-pledge-raw.sh "<b>PLEDGE-X</b>" JGB-10Y 50.0
CreatedEvent Collateral.Pledge:PledgeRequest 00fa89455a350af5d5c4… 
$ REQ=$(api/cid.sh $P1 $OWNER Collateral.Pledge:PledgeRequest ".pledgeId == \"<b>PLEDGE-X</b>\""); A=$(api/cid.sh $P1 $OWNER Collateral.Asset:Asset ".instrumentId == \"JGB-10Y\" and .lock == null"); api/accept-pledge.sh $REQ $A
ArchivedEvent Collateral.Pledge:PledgeRequest 00fa89455a350af5d5c4… 
ArchivedEvent Collateral.Asset:Asset 00f43408cd785ea7a88c… 
CreatedEvent Collateral.Asset:Asset 00bd3034500ca133efc3… 
$ curl -s 127.0.0.1:8080/
<!DOCTYPE html><html lang="ja"><meta charset="utf-8"><title>保有資産</title>
<h1>保有資産（Owner）</h1>
<table><tr><th>銘柄</th><th>数量</th><th>担保</th></tr>
<tr><td>JGB-5Y</td><td>50.0000000000</td><td>-</td></tr>
<tr><td>JGB-10Y</td><td>100.0000000000</td><td>担保中（&lt;b&gt;PLEDGE-X&lt;/b&gt;）</td></tr>
</table></html>
$ kill <サーバの pid>
# サーバを止めた
```
（全文: logs/ch20/05-server-html-escape.txt）

## 第21章 更新の購読と自動化

スナップショット：`ch21/collateral-app/`

### mvn compile

```text
$ mvn -B -q compile; echo "[mvn exit $?]"
[mvn exit 0]
[exit 0]
```
（差分のあとは `(^\$|BUILD|ERROR|exit)` に合う行だけを抜いたもの。全文: logs/ch21/01-mvn-compile.txt）

### -Dexec.mainClass が効かなかった

pom に mainClass を直書きしていたため。プロパティにして直した。

```text
# cwd: book2-sample/ch21/collateral-app
$ eval "$(node/parties.sh)"; export PLEDGEE AGENT
(cd clients/java && mvn -B -q exec:java -Dexec.mainClass=com.example.client.Subscriber -Dexec.args="25" > ../../api/out/subscriber-1.log 2>&1 &)
sleep 8
echo "--- 担保権者が依頼（p2）"; api/request-pledge.sh PLEDGE-003 JGB-5Y 40.0
sleep 2
echo "--- 保有者が JGB-5Y で応じる（p1）"; source api/env.sh; REQ=$(api/cid.sh $P1 $OWNER Collateral.Pledge:PledgeRequest ".pledgeId == \"PLEDGE-003\""); A5=$(api/cid.sh $P1 $OWNER Collateral.Asset:Asset ".instrumentId == \"JGB-5Y\" and .lock == null"); api/accept-pledge.sh $REQ $A5
sleep 20
echo "--- 購読側の出力（subscriber-1.log）"; grep -v SLF4J api/out/subscriber-1.log; echo "--- 保存された offset"; cat clients/java/subscriber.offset; echo
--- 担保権者が依頼（p2）
CreatedEvent Collateral.Pledge:PledgeRequest 000193423d417abce1ca… 
--- 保有者が JGB-5Y で応じる（p1）
ArchivedEvent Collateral.Pledge:PledgeRequest 000193423d417abce1ca… 
ArchivedEvent Collateral.Asset:Asset 00fa0acd79e9078da791… 
CreatedEvent Collateral.Asset:Asset 00c9d20abdb114a320d2… 
--- 購読側の出力（subscriber-1.log）
[ERROR] Failed to execute goal org.codehaus.mojo:exec-maven-plugin:3.5.0:java (default-cli) on project collateral-java-client: An exception occurred while executing the Java class. null: NullPointerException -> [Help 1]
[ERROR] 
[ERROR] To see the full stack trace of the errors, re-run Maven with the -e switch.
[ERROR] Re-run Maven using the -X switch to enable full debug logging.
[ERROR] 
[ERROR] For more information about the errors and possible solutions, please read the following articles:
[ERROR] [Help 1] http://cwiki.apache.org/confluence/display/MAVEN/MojoExecutionException
--- 保存された offset
cat: clients/java/subscriber.offset: No such file or directory

[exit 0]
```
（全文: logs/ch21/note-exec-mainclass-fixed-in-pom.txt）

### 購読しながら差し入れ → 自動評価

```text
# cwd: book2-sample/ch21/collateral-app
$ eval "$(node/parties.sh)"; export PLEDGEE AGENT
(cd clients/java && mvn -B -q exec:java -Dexec.mainClass=com.example.client.Subscriber -Dexec.args="25" > ../../api/out/subscriber-1.log 2>&1 &)
sleep 8
echo "--- 担保権者が依頼（p2）"; api/request-pledge.sh PLEDGE-004 JGB-2Y 50.0
sleep 2
echo "--- 保有者が JGB-2Y（50）で応じる（p1）"; source api/env.sh; REQ=$(api/cid.sh $P1 $OWNER Collateral.Pledge:PledgeRequest ".pledgeId == \"PLEDGE-004\""); A2=$(api/cid.sh $P1 $OWNER Collateral.Asset:Asset ".instrumentId == \"JGB-2Y\" and .amount == \"50.0000000000\" and .lock == null"); api/accept-pledge.sh $REQ $A2
sleep 20
echo "--- 購読側の出力（subscriber-1.log）"; grep -v SLF4J api/out/subscriber-1.log; echo "--- 保存された offset"; cat clients/java/subscriber.offset; echo
--- 担保権者が依頼（p2）
CreatedEvent Collateral.Pledge:PledgeRequest 008c0b8ccae4d8cdd364… 
--- 保有者が JGB-2Y（50）で応じる（p1）
ArchivedEvent Collateral.Pledge:PledgeRequest 008c0b8ccae4d8cdd364… 
ArchivedEvent Collateral.Asset:Asset 001127373268ce065ab1… 
CreatedEvent Collateral.Asset:Asset 00836a7888766b6680ed… 
--- 購読側の出力（subscriber-1.log）
snapshot at offset 69
  active CollateralAgent 00fc8584461b944d… 
  active Asset 00c9d20abdb114a3… JGB-5Y
update offset 70 (1 events)
  created  PledgeRequest 008c0b8ccae4d8cd… JGB-2Y
update offset 74 (2 events)
  archived PledgeRequest 008c0b8ccae4d8cd…
  created  Asset 00836a7888766b66… JGB-2Y
  → AgentValuate 50.0000000000 x 99.0 = 4950.0000000000
stop. saved offset 74
--- 保存された offset
74
[exit 0]
```
（全文: logs/ch21/02-subscribe-and-pledge.txt）

### 保存した offset から再開

```text
# cwd: book2-sample/ch21/collateral-app
$ eval "$(node/parties.sh)"; export PLEDGEE AGENT; source api/env.sh
echo "--- 購読を止めている間に、保有者が引き出しを依頼し（p1）、担保権者が承認する（p2）"
L=$(api/cid.sh $P1 $OWNER Collateral.Asset:Asset ".instrumentId == \"JGB-2Y\" and .lock != null"); api/request-withdrawal.sh $L
W=$(api/cid.sh $P2 $PLEDGEE Collateral.Pledge:WithdrawalRequest); api/approve-withdrawal.sh $W
echo "--- 購読を再開する"
cd clients/java && mvn -B -q exec:java -Dexec.mainClass=com.example.client.Subscriber -Dexec.args="6" 2>&1 | grep -v SLF4J
--- 購読を止めている間に、保有者が引き出しを依頼し（p1）、担保権者が承認する（p2）
CreatedEvent Collateral.Pledge:WithdrawalRequest 00c479172defff9cadff… 
ArchivedEvent Collateral.Pledge:WithdrawalRequest 00c479172defff9cadff… 
ArchivedEvent Collateral.Asset:Asset 00836a7888766b6680ed… 
--- 購読を再開する
resume from saved offset 74
update offset 81 (1 events)
  created  WithdrawalRequest 00c479172defff9c… 
update offset 83 (2 events)
  archived WithdrawalRequest 00c479172defff9c…
  archived Asset 00836a7888766b66…
stop. saved offset 83
[exit 0]
```
（全文: logs/ch21/03-resume-from-offset.txt）

### contract-id フィルタ × LEDGER_EFFECTS → エラー

`Contract id filter is supported only for ACS_DELTA transaction shape`。

```text
# cwd: book2-sample/ch21/collateral-app
$ CID=$(jq -r ".assets[0]" node/init-result.json); echo "CID=${CID:0:20}… （第17章で作った JGB-10Y。第18章で担保に入ってアーカイブ済み）"
cd clients/java && mvn -B -q exec:java -Dexec.mainClass=com.example.client.History -Dexec.args="5011 $CID" 2>&1 | grep -v SLF4J
echo "--- 担保権者側（p2）で同じ contractId"; mvn -B -q exec:java -Dexec.mainClass=com.example.client.History -Dexec.args="5021 $CID" 2>&1 | grep -v SLF4J | head -5
CID=007dc6bdd679d0419179… （第17章で作った JGB-10Y。第18章で担保に入ってアーカイブ済み）
[ERROR] Failed to execute goal org.codehaus.mojo:exec-maven-plugin:3.5.0:java (default-cli) on project collateral-java-client: An exception occurred while executing the Java class. INVALID_ARGUMENT: INVALID_ARGUMENT(8,24d6792e): The submitted request has invalid arguments: Contract id filter is supported only for ACS_DELTA transaction shape -> [Help 1]
[ERROR] 
[ERROR] To see the full stack trace of the errors, re-run Maven with the -e switch.
[ERROR] Re-run Maven using the -X switch to enable full debug logging.
[ERROR] 
[ERROR] For more information about the errors and possible solutions, please read the following articles:
[ERROR] [Help 1] http://cwiki.apache.org/confluence/display/MAVEN/MojoExecutionException
--- 担保権者側（p2）で同じ contractId
[ERROR] Failed to execute goal org.codehaus.mojo:exec-maven-plugin:3.5.0:java (default-cli) on project collateral-java-client: An exception occurred while executing the Java class. INVALID_ARGUMENT: INVALID_ARGUMENT(8,417b6062): The submitted request has invalid arguments: Contract id filter is supported only for ACS_DELTA transaction shape -> [Help 1]
[ERROR] 
[ERROR] To see the full stack trace of the errors, re-run Maven with the -e switch.
[ERROR] Re-run Maven using the -X switch to enable full debug logging.
[ERROR] 
[exit 0]
```
（全文: logs/ch21/note-contract-id-filter-ledger-effects.txt）

### コントラクト1件の履歴

participant2 には何も出ない（その Asset を保存していない）。

```text
# cwd: book2-sample/ch21/collateral-app
$ CID=$(jq -r ".assets[0]" node/init-result.json); echo "CID=${CID:0:20}… （第17章で作った JGB-10Y。第18章で担保に入ってアーカイブ済み）"
cd clients/java && mvn -B -q compile && mvn -B -q exec:java -Dexec.mainClass=com.example.client.History -Dexec.args="5011 $CID" 2>&1 | grep -v SLF4J
echo "--- 担保権者側（p2）で同じ contractId"; mvn -B -q exec:java -Dexec.mainClass=com.example.client.History -Dexec.args="5021 $CID" 2>&1 | grep -v SLF4J | head -5
CID=007dc6bdd679d0419179… （第17章で作った JGB-10Y。第18章で担保に入ってアーカイブ済み）
offset=35 | Created Asset
offset=44 | Archived Asset
--- 担保権者側（p2）で同じ contractId
[exit 0]
```
（全文: logs/ch21/04-history-by-contract-id.txt）

### （2026-12-13）停止中に担保に入りアーカイブされた資産と再開（修正前後）

修正前は NOT_FOUND で同じ offset から繰り返す。修正後は評価を飛ばして先へ進む。

```text
# 2026-12-13。cwd: <scratchpad>/c21/collateral-app（ch21/collateral-app の複製。daemon を新しく起動し、第16章の dars.sc・第17章の parties.sc・NodeInit:initializeOnNodes を流した台帳）
# 購読を止めている間に、担保に入った資産が作られてアーカイブされた場合の再開。前半は修正前の Subscriber（評価の拒否を購読の障害として扱う）、後半は修正後（評価の拒否を記録して次へ進む）
$ eval "$(node/parties.sh)"; export PLEDGEE AGENT; source api/env.sh
$ (cd clients/java && rm -f subscriber.offset && mvn -B -q exec:java -Dexec.mainClass=com.example.client.Subscriber -Dexec.args="5" 2>&1 | grep -v SLF4J)
snapshot at offset 33
  active PledgeRequest 00cd562c18678707… JGB-10Y
  active CollateralAgent 004c0e18f77eb361… 
stop. saved offset 33
$ api/request-pledge.sh PLEDGE-009 JGB-5Y 50.0
CreatedEvent Collateral.Pledge:PledgeRequest 009321710fb68fb2922a… 
$ REQ=$(api/cid.sh $P1 $OWNER Collateral.Pledge:PledgeRequest ".pledgeId == \"PLEDGE-009\""); A=$(api/cid.sh $P1 $OWNER Collateral.Asset:Asset ".instrumentId == \"JGB-5Y\" and .lock == null"); api/accept-pledge.sh $REQ $A
ArchivedEvent Collateral.Pledge:PledgeRequest 009321710fb68fb2922a… 
ArchivedEvent Collateral.Asset:Asset 00e67c0ac011f559602c… 
CreatedEvent Collateral.Asset:Asset 00ce10c6037ec9fd622f… 
$ L=$(api/cid.sh $P1 $OWNER Collateral.Asset:Asset ".instrumentId == \"JGB-5Y\" and .lock != null"); api/request-withdrawal.sh $L
CreatedEvent Collateral.Pledge:WithdrawalRequest 003b570fa118b720fe1a… 
$ W=$(api/cid.sh $P2 $PLEDGEE Collateral.Pledge:WithdrawalRequest); api/approve-withdrawal.sh $W
ArchivedEvent Collateral.Pledge:WithdrawalRequest 003b570fa118b720fe1a… 
ArchivedEvent Collateral.Asset:Asset 00ce10c6037ec9fd622f… 
# --- 修正前の Subscriber で再開（10 秒）
$ cd clients/java && mvn -B -q exec:java -Dexec.mainClass=com.example.client.Subscriber -Dexec.args="10" 2>&1 | grep -v SLF4J; cat subscriber.offset
resume from saved offset 33
update offset 34 (1 events)
  created  PledgeRequest 009321710fb68fb2… JGB-5Y
update offset 37 (2 events)
  archived PledgeRequest 009321710fb68fb2…
  created  Asset 00ce10c6037ec9fd… JGB-5Y
stream failed: NOT_FOUND → retry from offset 34
update offset 37 (2 events)
  archived PledgeRequest 009321710fb68fb2…
  created  Asset 00ce10c6037ec9fd… JGB-5Y
stream failed: NOT_FOUND → retry from offset 34
update offset 37 (2 events)
  archived PledgeRequest 009321710fb68fb2…
  created  Asset 00ce10c6037ec9fd… JGB-5Y
stream failed: NOT_FOUND → retry from offset 34
update offset 37 (2 events)
  archived PledgeRequest 009321710fb68fb2…
  created  Asset 00ce10c6037ec9fd… JGB-5Y
stream failed: NOT_FOUND → retry from offset 34
update offset 37 (2 events)
  archived PledgeRequest 009321710fb68fb2…
  created  Asset 00ce10c6037ec9fd… JGB-5Y
stream failed: NOT_FOUND → retry from offset 34
stop. saved offset 34
34
# --- 修正後の Subscriber（mvn -B -q compile の後）で再開（8 秒）
$ mvn -B -q exec:java -Dexec.mainClass=com.example.client.Subscriber -Dexec.args="8" 2>&1 | grep -v SLF4J; cat subscriber.offset
resume from saved offset 34
update offset 37 (2 events)
  archived PledgeRequest 009321710fb68fb2…
  created  Asset 00ce10c6037ec9fd… JGB-5Y
  → AgentValuate skipped: NOT_FOUND CONTRACT_NOT_FOUND
update offset 40 (1 events)
  created  WithdrawalRequest 003b570fa118b720… 
update offset 42 (2 events)
  archived WithdrawalRequest 003b570fa118b720…
  archived Asset 00ce10c6037ec9fd…
stop. saved offset 42
42
# --- 修正後の Subscriber を動かしたまま差し入れる（25 秒）。評価が通る経路は変わらない
$ (cd clients/java && mvn -B -q exec:java -Dexec.mainClass=com.example.client.Subscriber -Dexec.args="25" > ../api/out/live.log 2>&1 &); sleep 8; api/request-pledge.sh PLEDGE-010 JGB-10Y 50.0; sleep 2; （依頼と JGB-10Y の資産の ID を api/cid.sh で引いて）api/accept-pledge.sh $REQ $A; sleep 20; grep -v SLF4J api/out/live.log
resume from saved offset 42
update offset 47 (1 events)
  created  PledgeRequest 004b21833e0ab30b… JGB-10Y
update offset 50 (2 events)
  archived PledgeRequest 004b21833e0ab30b…
  created  Asset 0024795acdbd1d6e… JGB-10Y
  → AgentValuate 100.0000000000 x 99.0 = 9900.0000000000
stop. saved offset 50
```
（全文: logs/ch21/05-resume-after-archived-pledge.txt）

## 第22章 PQS

スナップショット：`ch22/collateral-app/`

### PostgreSQL の起動

コンテナ名 b2run-pqs-pg、127.0.0.1:55432。手元にあった postgres:17 を使い pull はしていない。

```text
# cwd: book2-sample/ch22/collateral-app
$ docker ps -a --format "{{.Names}}" | grep -c "^b2run-pqs-pg$"; pqs/start-postgres.sh; sleep 6; docker exec b2run-pqs-pg psql -U pqs -d pqs -c "select version()"
0
3aab0b4ea5b8df1cfc1ea903913408c552afd8b2472488dfafe56c9634ab266c
                                                          version                                                           
----------------------------------------------------------------------------------------------------------------------------
 PostgreSQL 17.12 (Debian 17.12-1.pgdg13+1) on aarch64-unknown-linux-gnu, compiled by gcc (Debian 14.2.0-19) 14.2.0, 64-bit
(1 row)

[exit 0]
```
（全文: logs/ch22/01-postgres-start.txt）

### PQS の起動（抜粋）

TransactionTreeStream・Oldest で既存分から取り込む。

```text
# cwd: book2-sample/ch22/collateral-app
$ pqs/run-pqs.sh
17:53:41.225 I [zio-fiber-1987403458] com.digitalasset.zio.daml.ledgerapi.UpdateService:111 Received update responses at offsets: 13  application=pqs
17:53:41.230 I [zio-fiber-1987403458] com.digitalasset.zio.daml.ledgerapi.UpdateService:111 Received update responses at offsets: 16, 35, 38, 41, 44, 49, 57, 62, 65, 69, 72, 74, 77, 80, 83, 86, 89, 92, 99, 102  application=pqs
17:54:20.672 I [zio-fiber-1987403458] com.digitalasset.zio.daml.ledgerapi.UpdateService:111 Received update responses at offsets: 105  application=pqs
17:54:40.186 I [zio-fiber-1987403458] com.digitalasset.zio.daml.ledgerapi.UpdateService:111 Received update responses at offsets:   application=pqs
# PQS を止めた（kill）
```
（差分のあとは `(^\$|^#|Oldest|offsets|exit)` に合う行だけを抜いたもの。全文: logs/ch22/02-pqs-start.txt）

### 未処理の依頼を1件作る

```text
# cwd: book2-sample/ch22/collateral-app
$ api/request-pledge.sh PLEDGE-005 JGB-10Y 60.0; sleep 3
CreatedEvent Collateral.Pledge:PledgeRequest 0029c097aea43a46c830… 
[exit 0]
```
（全文: logs/ch22/03-pending-request.txt）

### SQL での照会

```text
# cwd: book2-sample/ch22/collateral-app
$ docker exec -i b2run-pqs-pg psql -U pqs -d pqs -e < pqs/queries.sql
select instrument, amount, pledge_id
from (select payload->>'instrumentId' as instrument, (payload->>'amount')::numeric as amount,
             payload->'lock'->>'pledgeId' as pledge_id
      from active('collateral-app-main:Collateral.Asset:Asset')) a
order by instrument, amount;
 instrument |     amount     | pledge_id  
------------+----------------+------------
 JGB-10Y    | 100.0000000000 | 
 JGB-2Y     |  30.0000000000 | 
 JGB-2Y     |  50.0000000000 | 
 JGB-5Y     |  50.0000000000 | PLEDGE-003
(4 rows)

select split_part(payload->>'owner', '::', 1) as owner,
       sum((payload->>'amount')::numeric) as pledged_amount, count(*) as assets
from active('collateral-app-main:Collateral.Asset:Asset')
where jsonb_typeof(payload->'lock') = 'object'
group by 1;
 owner | pledged_amount | assets 
-------+----------------+--------
 Owner |  50.0000000000 |      1
(1 row)

select split_part(payload->>'pledgee', '::', 1) as pledgee, 'PledgeRequest' as kind, count(*)
from active('collateral-app-main:Collateral.Pledge:PledgeRequest') group by 1
union all
select split_part(payload->>'pledgee', '::', 1), 'WithdrawalRequest', count(*)
from active('collateral-app-main:Collateral.Pledge:WithdrawalRequest') group by 1;
 pledgee |     kind      | count 
---------+---------------+-------
 Pledgee | PledgeRequest |     1
(1 row)

[exit 0]
```
（全文: logs/ch22/04-queries.txt）

### 履歴の照会

summary_active は関数なので () が要る。

```text
# cwd: book2-sample/ch22/collateral-app
$ docker exec -i b2run-pqs-pg psql -U pqs -d pqs -e < pqs/history.sql
select activated_at_offset, activated_at_ix, activation_type, payload->>'instrumentId' as instrument,
       payload->>'amount' as amount, left(contract_id, 12) as cid
from activations('collateral-app-main:Collateral.Asset:Asset') order by activated_at_offset;
 activated_at_offset | activated_at_ix | activation_type | instrument |     amount     |     cid      
---------------------+-----------------+-----------------+------------+----------------+--------------
                  35 |               3 | create          | JGB-10Y    | 100.0000000000 | 007dc6bdd679
                  38 |               4 | create          | JGB-5Y     | 50.0000000000  | 00fa0acd79e9
                  44 |               6 | create          | JGB-10Y    | 100.0000000000 | 006af63b2d81
                  57 |               8 | create          | JGB-10Y    | 100.0000000000 | 0015a0ed18d2
                  62 |               9 | create          | JGB-2Y     | 80.0000000000  | 00c59403d6b0
                  65 |              10 | create          | JGB-2Y     | 50.0000000000  | 002ab84461f7
                  65 |              10 | create          | JGB-2Y     | 30.0000000000  | 00b60cd28359
                  74 |              13 | create          | JGB-2Y     | 50.0000000000  | 0067cbcf3dc7
                  80 |              15 | create          | JGB-2Y     | 50.0000000000  | 001127373268
                  86 |              17 | create          | JGB-5Y     | 50.0000000000  | 00c9d20abdb1
                  92 |              19 | create          | JGB-2Y     | 50.0000000000  | 00836a788876
                 102 |              21 | create          | JGB-2Y     | 50.0000000000  | 00996499b97d
(12 rows)

select deactivated_at_offset, deactivation_type, left(contract_id, 12) as cid
from deactivations('collateral-app-main:Collateral.Asset:Asset') order by deactivated_at_offset;
 deactivated_at_offset | deactivation_type |     cid      
-----------------------+-------------------+--------------
                    44 | archive           | 007dc6bdd679
                    57 | archive           | 006af63b2d81
                    65 | archive           | 00c59403d6b0
                    74 | archive           | 002ab84461f7
                    80 | archive           | 0067cbcf3dc7
                    86 | archive           | 00fa0acd79e9
                    92 | archive           | 001127373268
                   102 | archive           | 00836a788876
(8 rows)

select exercised_at_offset, choice, consuming, left(contract_id, 12) as cid, argument, result
from exercises('collateral-app-main:Collateral.Asset:Asset:Pledge') order by exercised_at_offset;
 exercised_at_offset | choice | consuming |     cid      |                                                        argument                                                        |                                                                    result                                                                    
---------------------+--------+-----------+--------------+------------------------------------------------------------------------------------------------------------------------+----------------------------------------------------------------------------------------------------------------------------------------------
                  44 | Pledge | t         | 007dc6bdd679 | {"pledgee": "Pledgee::1220e85f385188a53ecb3af9b3a83e0583c3c2074c5872c28f178b7673932b375bce", "pledgeId": "PLEDGE-001"} | "006af63b2d81b7815188000cc25dc78a64334d57d876c8ad26eec1a6354ce72e3dca1212204b53fee5ea3402f71e1d992f83c9153f70f637aecbe8be6edcc0ec7f906bf4e9"
                  74 | Pledge | t         | 002ab84461f7 | {"pledgee": "Pledgee::1220e85f385188a53ecb3af9b3a83e0583c3c2074c5872c28f178b7673932b375bce", "pledgeId": "PLEDGE-002"} | "0067cbcf3dc793d8307e2eef09c86f14a8472a7a17cd42eb912542dc051fe5067dca121220eb8f00779e43b4f4bbf5737eb7e0dc550815e3bcea5125c2ac5380729a7a0286"
                  86 | Pledge | t         | 00fa0acd79e9 | {"pledgee": "Pledgee::1220e85f385188a53ecb3af9b3a83e0583c3c2074c5872c28f178b7673932b375bce", "pledgeId": "PLEDGE-003"} | "00c9d20abdb114a320d2cb94732ae18e27e59b659f484fb4b883c432a3eab791b1ca1212200d7632bf042a2b789f9dfdcd3670d52c1b4fc645324e05302ca2e74b434a6610"
                  92 | Pledge | t         | 001127373268 | {"pledgee": "Pledgee::1220e85f385188a53ecb3af9b3a83e0583c3c2074c5872c28f178b7673932b375bce", "pledgeId": "PLEDGE-004"} | "00836a7888766b6680edea001c6531a56ff5f0261d0892914b46446ee898d7378eca12122029007bb847a3f9f3a010a1b8ab5f7db69be2f1f7e9e2a12c33a27a430f1fc693"
(4 rows)

select * from summary_active();
                    template_fqn                     | payload_type | count 
-----------------------------------------------------+--------------+-------
 collateral-app-main:Collateral.Asset:Asset          | template     |     4
 collateral-app-main:Collateral.Pledge:PledgeRequest | template     |     1
(2 rows)

[exit 0]
```
（全文: logs/ch22/05-history.txt）

### 列の一覧

created_at_ix は無い。テンプレート名に # を付けると `Identifier not found`。

```text
# cwd: book2-sample/ch22/collateral-app
$ docker exec -i b2run-pqs-pg psql -U pqs -d pqs -e < pqs/columns.sql
select string_agg(attname, ', ' order by attnum) as activation_columns from pg_attribute where attrelid = 'activation'::regclass and attnum > 0;
                                                                                                                                                                                         activation_columns                                                                                                                                                                                         
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
 template_fqn, payload_type, contract_id, payload, contract_key, metadata, created_effective_at, redaction_id, package_name, package_version, package_id, signatories, observers, creation_package_id, contract_key_hash, activate_event_pk, activate_event_id, activated_at_ix, activated_at_offset, activated_at_record_time, activation_type, witnesses, source_synchronizer_id, synchronizer_id
(1 row)

select string_agg(attname, ', ' order by attnum) as deactivation_columns from pg_attribute where attrelid = 'deactivation'::regclass and attnum > 0;
                                                                                                                                                                                                         deactivation_columns                                                                                                                                                                                                          
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
 template_fqn, payload_type, contract_id, payload, contract_key, metadata, created_effective_at, archived_effective_at, redaction_id, package_name, package_version, package_id, signatories, observers, creation_package_id, contract_key_hash, deactivate_event_pk, deactivate_event_id, deactivated_at_ix, deactivated_at_offset, deactivated_at_record_time, deactivation_type, witnesses, synchronizer_id, target_synchronizer_id
(1 row)

select created_at_ix, domain_id from activations('collateral-app-main:Collateral.Asset:Asset') limit 1;
ERROR:  column "created_at_ix" does not exist
LINE 1: select created_at_ix, domain_id from activations('collateral...
               ^
select count(*) as creates from creates('collateral-app-main:Collateral.Asset:Asset');
 creates 
---------
      12
(1 row)

select count(*) as archives from archives('collateral-app-main:Collateral.Asset:Asset');
 archives 
----------
        8
(1 row)

select count(*) from active('#collateral-app-main:Collateral.Asset:Asset');
ERROR:  Identifier not found: #collateral-app-main:Collateral.Asset:Asset
CONTEXT:  PL/pgSQL function __contract_tpe4name(text) line 7 at RAISE
[exit 0]
```
（全文: logs/ch22/06-columns.txt）

### daml-shell

終了は quit（exit は unknown command）。

```text
# cwd: book2-sample/ch22/collateral-app
$ printf "help\nactive\nactive collateral-app-main:Collateral.Asset:Asset\nexit\n" | dpm daml-shell --no-tty --disable-color --postgres-port 55432 --postgres-username pqs --postgres-password pqs --postgres-database pqs 2>&1 | head -120
Connecting to jdbc:postgresql://localhost:55432/pqs...

Connected to jdbc:postgresql://localhost:55432/pqs

NAME
    help - Display usage instructions

SYNOPSIS
    help [<command>]

DESCRIPTION
    CLI to interact with a PQS database.
    
    Available commands:
      * active - active contracts
      * archives - archived contracts
      * compare-contracts - compare two contracts
      * connect - connect to JDBC URL
      * contract - contract by ID
      * creates - created contracts
      * disconnect - close database connection
      * exercise - choice by event-id
      * exercises - exercised choices
      * go - upper offset bound
      * help - Display usage instructions
      * net-changes - net contract counts
      * quit - quit the shell
      * set - configure application settings
      * transaction - transaction details
    
    Available filters:
      * csv - transform table data to csv format
      * export - write output to local file
      * grep - filter output by pattern
      * head - take first n lines
      * tail - take last n lines
    
    In addition to above built-in filters, any of the available system binaries
    can be used as filters and will receive the command output as stdin.

┌─────────────────────────────────────────────────────┬──────────┬───────┐
│ Identifier                                          │ Type     │ Count │
╞═════════════════════════════════════════════════════╪══════════╪═══════╡
│ collateral-app-main:Collateral.Asset:Asset          │ Template │     4 │
├─────────────────────────────────────────────────────┼──────────┼───────┤
│ collateral-app-main:Collateral.Pledge:PledgeRequest │ Template │     1 │
└─────────────────────────────────────────────────────┴──────────┴───────┘

```
（先頭 50 行。全文: logs/ch22/07-daml-shell.txt）

### （2026-12-13）完全な party ID と銘柄で束ねる集計（Homebrew の PostgreSQL 14）と PQS の停止

ch21 の検証と同じ台帳。Docker は使っていない。

```text
# 2026-12-13。cwd: <scratchpad>/c21/collateral-app（ch21 の検証と同じ台帳。第21章の操作の後、participant1 には JGB-10Y の担保中の資産が1件、PLEDGE-001 の依頼が1件ある）
# PostgreSQL は Docker を使わず、Homebrew の PostgreSQL 14.18 を 127.0.0.1:55432（利用者 pqs）で動かした。PQS は pqs/run-pqs.sh（第22章と同じ）で起動した
$ pqs/run-pqs.sh   # 別の端末。取り込んだ offset の行と開始の行だけ抜き出す
15:02:50.916 I [zio-fiber-1699203353] com.digitalasset.pqs.pipeline.pipeline.Impl:88 Starting from Genesis  trace_id=00000000000000000000000000000000 application=pqs
15:02:51.036 I [zio-fiber-1997825079] com.digitalasset.zio.daml.ledgerapi.UpdateService:111 Received update responses at offsets: 13  application=pqs
15:02:51.043 I [zio-fiber-1997825079] com.digitalasset.zio.daml.ledgerapi.UpdateService:111 Received update responses at offsets: 16, 35, 38, 41, 43, 45, 48, 51, 56, 58  application=pqs
$ psql -h localhost -p 55432 -U pqs -d pqs -e < pqs/queries-by-party.sql
select split_part(payload->>'owner', '::', 1) as owner_name,
       split_part(payload->>'custodian', '::', 1) as custodian_name,
       payload->>'instrumentId' as instrument,
       sum((payload->>'amount')::numeric) as pledged_amount, count(*) as assets,
       payload->>'owner' as owner
from active('collateral-app-main:Collateral.Asset:Asset')
where jsonb_typeof(payload->'lock') = 'object'
group by payload->>'owner', payload->>'custodian', payload->>'instrumentId'
order by owner_name, instrument;
 owner_name | custodian_name | instrument | pledged_amount | assets |                                    owner                                    
------------+----------------+------------+----------------+--------+-----------------------------------------------------------------------------
 Owner      | Custodian      | JGB-10Y    | 100.0000000000 |      1 | Owner::12209b6c32c16ee8e486894620aee649b29049221cc449da6c4963efadc68085986f
(1 row)

select split_part(pledgee, '::', 1) as pledgee_name, kind, count(*), pledgee
from (select payload->>'pledgee' as pledgee, 'PledgeRequest' as kind
      from active('collateral-app-main:Collateral.Pledge:PledgeRequest')
      union all
      select payload->>'pledgee', 'WithdrawalRequest'
      from active('collateral-app-main:Collateral.Pledge:WithdrawalRequest')) r
group by pledgee, kind
order by pledgee_name, kind;
 pledgee_name |     kind      | count |                                    pledgee                                    
--------------+---------------+-------+-------------------------------------------------------------------------------
 Pledgee      | PledgeRequest |     1 | Pledgee::12209171a6cff0d75550fb55eebc3a9ab2df519ab486a1c7f4984435412d4c14ae68
(1 row)

$ （PQS の端末で Ctrl+C。記録では java のプロセスに SIGINT を送った）
[diagnostics] Diagnostics server shutting down now...
[diagnostics] Shutting down Micrometer to OpenMetrics bridge
[diagnostics] Shutting down thread dumps collector
# 停止まで 1 秒
```
（全文: logs/ch22/08-queries-by-party-localpg.txt）

## 第23章 CIP-0056 Holding

スナップショット：`ch23/collateral-app/`

### （2026-12-13）配布物の取得と3つの DAR の展開

GitHub のリリースから取得し、SHA-256 が 01 の値と一致。

```text
# cwd: ~/canton-book2 に相当する <scratchpad>/ch23dl/canton-book2（curl の取得はこの記録の直前に同じコマンドで実行済み。ここでは取得済みのファイルを使い、残りを本文の順に流した）
$ curl -fsSLO https://github.com/digital-asset/decentralized-canton-sync/releases/download/v0.11.0/0.11.0_splice-node.tar.gz
$ ls -l 0.11.0_splice-node.tar.gz | awk "{print \$5, \$9}"
$ tar -xzf 0.11.0_splice-node.tar.gz splice-node/dars/splice-api-token-holding-v1-1.0.0.dar splice-node/dars/splice-api-token-metadata-v1-1.0.0.dar splice-node/dars/splice-api-token-allocation-v1-1.0.0.dar
$ mkdir -p collateral-app/token-dars
$ cp splice-node/dars/splice-api-token-*-v1-1.0.0.dar collateral-app/token-dars/
$ cd collateral-app
$ ls token-dars
$ shasum -a 256 token-dars/*.dar
967849261 0.11.0_splice-node.tar.gz
splice-api-token-allocation-v1-1.0.0.dar
splice-api-token-holding-v1-1.0.0.dar
splice-api-token-metadata-v1-1.0.0.dar
c3f3b447142577ea4fa7d912ca11cd6821de7588e324e8877425932a02fccaa1  token-dars/splice-api-token-allocation-v1-1.0.0.dar
ef75f8eb41a65810221784fdb78bb9dfac7cb22245aba14fa7cb7f69c34e0175  token-dars/splice-api-token-holding-v1-1.0.0.dar
455eb160cb5abd4ae9918a6fbb9dad471f721adda39f0e5c76feef08d05637fc  token-dars/splice-api-token-metadata-v1-1.0.0.dar
[exit 0]
```
（全文: logs/ch23/00-token-dars-download.txt）

### token-standard の DAR

splice-node 0.11.0 の束から holding-v1・metadata-v1・allocation-v1 の 1.0.0 を取り出した。

```text
# cwd: book2-sample/ch23/collateral-app
$ echo "# 入手元: Splice 0.11.0 の 0.11.0_splice-node.tar.gz（book2-env/localnet/bundle）の splice-node/dars/ から v1 の API を3つ取り出した"; ls token-dars; shasum -a 256 token-dars/*.dar | sed "s# .*/# #"; for d in token-dars/*.dar; do unzip -p $d META-INF/MANIFEST.MF | grep -E "^(Name|Sdk-Version):"; done; echo "holding-v1 の package id: $(dpm damlc inspect-dar --json token-dars/splice-api-token-holding-v1-1.0.0.dar | jq -r .main_package_id)"
# 入手元: Splice 0.11.0 の 0.11.0_splice-node.tar.gz（book2-env/localnet/bundle）の splice-node/dars/ から v1 の API を3つ取り出した
splice-api-token-allocation-v1-1.0.0.dar
splice-api-token-holding-v1-1.0.0.dar
splice-api-token-metadata-v1-1.0.0.dar
c3f3b447142577ea4fa7d912ca11cd6821de7588e324e8877425932a02fccaa1 splice-api-token-allocation-v1-1.0.0.dar
ef75f8eb41a65810221784fdb78bb9dfac7cb22245aba14fa7cb7f69c34e0175 splice-api-token-holding-v1-1.0.0.dar
455eb160cb5abd4ae9918a6fbb9dad471f721adda39f0e5c76feef08d05637fc splice-api-token-metadata-v1-1.0.0.dar
Name: splice-api-token-allocation-v1-1.0.0
Sdk-Version: 3.3.0-snapshot.20250502.13767.0.v2fc6c7e2
Name: splice-api-token-holding-v1-1.0.0
Sdk-Version: 3.3.0-snapshot.20250502.13767.0.v2fc6c7e2
Name: splice-api-token-metadata-v1-1.0.0
Sdk-Version: 3.3.0-snapshot.20250502.13767.0.v2fc6c7e2
holding-v1 の package id: 718a0f77e505a8de22f188bd4c87fe74101274e9d4cb1bfac7d09aec7158d35b
[exit 0]
```
（全文: logs/ch23/01-token-dars.txt）

### ビルドとテスト

24 本。

```text
[dpm build exit 0]
Test Summary (collateral-app-test): 24 passed
daml/Test/TokenTest.daml: 3 tests passed
[dpm test exit 0]
[exit 0]
```
（差分のあとは `(Test Summary|Token|exit)` に合う行だけを抜いたもの。全文: logs/ch23/02-build-test.txt）

### transferFlow を script で

```text
# cwd: book2-sample/ch23/collateral-app/test
$ dpm script --ide-ledger --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.TokenTest:transferFlow 2>&1 | grep -v CoordinatedShutdown
[DA.Internal.Prelude:557]: HoldingView {owner = 'Owner-t-4f1df03a', instrumentId = InstrumentId {admin = 'Custodian-t-d4d95138', id = \"JGB-10Y\"}, amount = 100.0, lock = None, meta = Metadata {values = TextMap []}}
Test.TokenTest:transferFlow SUCCESS
[exit 0]
```
（全文: logs/ch23/03-transferFlow-script.txt）

### 失敗例：開示なしで受け取る

```text
# 変更: variants/ch23/accept-without-disclosure を ch23/collateral-app に上書きした複製で実行
# 差分:
--- ch23/collateral-app/./test/daml/Test/TokenTest.daml	2026-12-12 17:57:48
+++ ./test/daml/Test/TokenTest.daml	2026-12-12 17:57:48
@@ -44,11 +44,9 @@
   v.meta === emptyMetadata
   debug v
 
-  -- 保有者が申し出て、担保権者が承諾する。担保権者はトークンの stakeholder ではないので、
-  -- 保有者がトークンを開示して渡す（明示的開示、第10章）
+  -- 保有者が申し出て、担保権者が承諾する
   offer <- submit owner do createCmd TransferOffer with sender = owner; receiver = pledgee; holdingCid = jgb
-  Some jgbDisclosure <- queryDisclosure owner jgb
-  moved <- submit (actAs pledgee <> disclose jgbDisclosure) do exerciseCmd offer AcceptTransfer
+  moved <- submit pledgee do exerciseCmd offer AcceptTransfer
   Some h <- queryContractId pledgee moved
   h.owner === pledgee
   ownerViews <- queryInterface @Holding owner
@@ -75,5 +73,4 @@
   [(_, Some v)] <- queryInterface @Holding owner
   assertMsg "lock が view に出る" (isSome v.lock)
   offer <- submit owner do createCmd TransferOffer with sender = owner; receiver = pledgee; holdingCid = locked
-  -- ロックの holders に担保権者がいるので、担保権者はこのトークンを見える。開示なしで承諾を試み、ロックで止まる
   submitMustFail pledgee do exerciseCmd offer AcceptTransfer
$ <book2-sample>/tools/bt.sh --test-pattern transferFlow
$ dpm build
[dpm build exit 0]
$ cd test && dpm test --test-pattern transferFlow
  Attempt to fetch or exercise a contract not visible to the reading parties.
Test Summary (collateral-app-test): 1 failed, 0 passed
[dpm test exit 1]
[exit 1]
```
（差分のあとは `(^\$|exit|FAILURE|SUCCESS|not visible|requires authorizers|Attempt to|AssertionFailed|Test Summary|ContractNotFound)` に合う行だけを抜いたもの。全文: logs/ch23/variant-accept-without-disclosure.txt）

### 失敗例：ロック中のトークンを移す

```text
# 変更: variants/ch23/locked-submit を ch23/collateral-app に上書きした複製で実行
# 差分:
--- ch23/collateral-app/./test/daml/Test/TokenTest.daml	2026-12-12 17:57:48
+++ ./test/daml/Test/TokenTest.daml	2026-12-12 17:58:55
@@ -76,4 +76,5 @@
   assertMsg "lock が view に出る" (isSome v.lock)
   offer <- submit owner do createCmd TransferOffer with sender = owner; receiver = pledgee; holdingCid = locked
   -- ロックの holders に担保権者がいるので、担保権者はこのトークンを見える。開示なしで承諾を試み、ロックで止まる
-  submitMustFail pledgee do exerciseCmd offer AcceptTransfer
+  submit pledgee do exerciseCmd offer AcceptTransfer
+  pure ()
$ <book2-sample>/tools/bt.sh --test-pattern lockedCannotMove
$ dpm build
[dpm build exit 0]
$ cd test && dpm test --test-pattern lockedCannotMove
  Failed with status: UNHANDLED_EXCEPTION/DA.Exception.AssertionFailed:AssertionFailed: ロックされたトークンは移せない
Test Summary (collateral-app-test): 1 failed, 0 passed
[dpm test exit 1]
[exit 1]
```
（差分のあとは `(^\$|exit|FAILURE|SUCCESS|not visible|requires authorizers|Attempt to|AssertionFailed|Test Summary|ContractNotFound)` に合う行だけを抜いたもの。全文: logs/ch23/variant-locked-submit.txt）

## 第24章 CIP-0056 Allocation と DvP

スナップショット：`ch24/collateral-app/`

### ビルドとテスト

28 本。

```text
[dpm build exit 0]
Test Summary (collateral-app-test): 28 passed
daml/Test/DvpTest.daml: 4 tests passed
daml/Test/TokenTest.daml: 3 tests passed
[dpm test exit 0]
[exit 0]
```
（差分のあとは `(Test Summary|Dvp|Token|exit)` に合う行だけを抜いたもの。全文: logs/ch24/01-build-test.txt）

### dvpFlow

```text
# cwd: book2-sample/ch24/collateral-app/test
$ dpm script --ide-ledger --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.DvpTest:dvpFlow 2>&1 | grep -v CoordinatedShutdown
[DA.Internal.Prelude:557]: (\"owner\",[(\"JPY\",9850.0)])
[DA.Internal.Prelude:557]: (\"pledgee\",[(\"JGB-10Y\",100.0)])
Test.DvpTest:dvpFlow SUCCESS
[exit 0]
```
（全文: logs/ch24/02-script-dvpFlow.txt）

### settleAfterDeadline（--static-time）

passTime を使う script は dpm script --ide-ledger では --static-time が要る（無いと `setTime is not supported in wallclock mode`）。dpm test では不要。

```text
# cwd: book2-sample/ch24/collateral-app/test
$ dpm script --ide-ledger --static-time --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.DvpTest:settleAfterDeadline 2>&1 | grep -v CoordinatedShutdown; echo '# 参考: --static-time を付けないと passTime が失敗する'; dpm script --ide-ledger --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.DvpTest:settleAfterDeadline 2>&1 | grep -v CoordinatedShutdown | head -2
[DA.Internal.Prelude:557]: \"settleBefore \\12434\\36942\\12366\\12390\\12356\\12427\"
Test.DvpTest:settleAfterDeadline SUCCESS
# 参考: --static-time を付けないと passTime が失敗する
Test.DvpTest:settleAfterDeadline FAILURE (com.digitalasset.daml.lf.engine.script.Script$FailedCmd: Command SetTime failed: setTime is not supported in wallclock mode
Daml stacktrace:
[exit 0]
```
（全文: logs/ch24/02-script-settleAfterDeadline.txt）

### executorAlone

```text
# cwd: book2-sample/ch24/collateral-app/test
$ dpm script --ide-ledger --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.DvpTest:executorAlone 2>&1 | grep -v CoordinatedShutdown
[DA.Internal.Prelude:557]: \"node NodeId(0) (e96e0da10e927a5afb70d95073c90b3ef7d351a5d50cdc96aa7cf74c66a5c15d:Token.Holding:TokenAllocation) requires authorizers Agent-a-c812a76d,Owner-a-4f1df03a,Pledgee-a-1df42503, but only Agent-a-c812a76d were given\"
Test.DvpTest:executorAlone SUCCESS
[exit 0]
```
（全文: logs/ch24/02-script-executorAlone.txt）

### withdrawBeforeSettle

```text
# cwd: book2-sample/ch24/collateral-app/test
$ dpm script --ide-ledger --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name Test.DvpTest:withdrawBeforeSettle 2>&1 | grep -v CoordinatedShutdown
[DA.Internal.Prelude:557]: \"ContractNotFound\"
Test.DvpTest:withdrawBeforeSettle SUCCESS
[exit 0]
```
（全文: logs/ch24/02-script-withdrawBeforeSettle.txt）

### 失敗例：開示なしで決済

```text
# 変更: variants/ch24/settle-without-disclosure を ch24/collateral-app に上書きした複製で実行
# 差分:
--- ch24/collateral-app/./test/daml/Test/DvpTest.daml	2026-12-12 18:02:59
+++ ./test/daml/Test/DvpTest.daml	2026-12-12 18:04:11
@@ -90,7 +90,7 @@
 dvpFlow = do
   ps@DvpParties{..} <- allocateDvpParties "-d"
   Prepared{..} <- prepareDvp ps
-  (rb, rc) <- submit (actAs agent <> discloseMany disclosures) do
+  (rb, rc) <- submit agent do
     exerciseCmd agreementCid Settle with
       bondAllocation = toInterfaceContractId bondAlloc
       cashAllocation = toInterfaceContractId cashAlloc
$ <book2-sample>/tools/bt.sh --test-pattern dvpFlow
$ dpm build
[dpm build exit 0]
$ cd test && dpm test --test-pattern dvpFlow
  Attempt to fetch or exercise a contract not visible to the reading parties.
Test Summary (collateral-app-test): 1 failed, 0 passed
[dpm test exit 1]
[exit 1]
```
（差分のあとは `(^\$|exit|FAILURE|SUCCESS|not visible|requires authorizers|Attempt to|AssertionFailed|Test Summary|ContractNotFound)` に合う行だけを抜いたもの。全文: logs/ch24/variant-settle-without-disclosure.txt）

### token の DAR を入れ、Bank を participant2 に

```text
# cwd: book2-sample/ch24/collateral-app
$ (cat node/token-dar.sc; echo exit) | canton -c node/remote.conf --no-tty --log-file-name=<scratchpad>/b2s/console.log
Compiling <book2-sample>/ch24/collateral-app/(console)
   _____            _
  / ____|          | |
 | |     __ _ _ __ | |_ ___  _ __
 | |    / _` | '_ \| __/ _ \| '_ \
 | |___| (_| | | | | || (_) | | | |
  \_____\__,_|_| |_|\__\___/|_| |_|

  Welcome to Canton!
  Type `help` to get started. `exit` to leave.


@ res0: Map[com.digitalasset.canton.console.ParticipantReference, String] = Map(
  Participant 'participant1' -> "e96e0da10e927a5afb70d95073c90b3ef7d351a5d50cdc96aa7cf74c66a5c15d",
  Participant 'participant2' -> "e96e0da10e927a5afb70d95073c90b3ef7d351a5d50cdc96aa7cf74c66a5c15d"
)

@ res1: Seq[String] = List(
  "collateral-app-token 0.0.1",
  "collateral-app-main 0.0.1"
)

@ res2: Seq[String] = List(
  "splice-api-token-holding-v1 1.0.0",
  "splice-api-token-allocation-v1 1.0.0",
  "splice-api-token-metadata-v1 1.0.0"
)

@ bank: PartyId = Bank::1220e85f3851...

@ Bye!
[exit 0]
```
（全文: logs/ch24/03-token-dar-and-bank.txt）

### 2台のノードで DvP

5者を2台に分けて合意・割り当て・決済まで通った。現金側は Amulet ではなく自前の TokenHolding（JPY）。

```text
# cwd: book2-sample/ch24/collateral-app
$ node/make-dvp-config.sh && jq -c ".party_participants | to_entries[] | {party: (.key | split(\"::\")[0]), participant: .value}" node/participants-dvp.json
cd test && dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name NodeDvp:dvpOnNodes --participant-config ../node/participants-dvp.json --input-file ../node/parties-dvp.json --output-file ../node/dvp-result.json 2>&1 | grep -v CoordinatedShutdown; echo "[dpm script exit ${PIPESTATUS[0]}]"; cat ../node/dvp-result.json
{"party":"Custodian","participant":"participant1"}
{"party":"Owner","participant":"participant1"}
{"party":"Pledgee","participant":"participant2"}
{"party":"Agent","participant":"participant2"}
{"party":"Bank","participant":"participant2"}
[dpm script exit 0]
{
  "before": [{
    "_1": "owner",
    "_2": [{
      "_1": "JGB-10Y",
      "_2": 100.0000000000
    }]
  }, {
    "_1": "pledgee",
    "_2": [{
      "_1": "JPY",
      "_2": 9850.0000000000
    }]
  }],
  "after": [{
    "_1": "owner",
    "_2": [{
      "_1": "JPY",
      "_2": 9850.0000000000
    }]
  }, {
    "_1": "pledgee",
    "_2": [{
      "_1": "JGB-10Y",
      "_2": 100.0000000000
    }]
  }]
}
[exit 0]
```
（全文: logs/ch24/04-dvp-on-nodes.txt）

### DvP 後の ACS

```text
# cwd: book2-sample/ch24/collateral-app
$ (cat node/acs-token.sc; echo exit) | canton -c node/remote.conf --no-tty --log-file-name=<scratchpad>/b2s/console.log
   _____            _
  / ____|          | |
 | |     __ _ _ __ | |_ ___  _ __
 | |    / _` | '_ \| __/ _ \| '_ \
 | |___| (_| | | | | || (_) | | | |
  \_____\__,_|_| |_|\__\___/|_| |_|

  Welcome to Canton!
  Type `help` to get started. `exit` to leave.


@ 
@ defined function show

@ participant1: TokenHolding JGB-10Y 100.0000000000 witnesses=Custodian
participant1: TokenHolding JPY 9850.0000000000 witnesses=Owner


@ participant2: TokenHolding JGB-10Y 100.0000000000 witnesses=Pledgee
participant2: TokenHolding JPY 9850.0000000000 witnesses=Bank


@ Bye!
[exit 0]
```
（全文: logs/ch24/05-acs-after-dvp.txt）

## 第25章 アップグレード（SCU）

スナップショット：`ch25/collateral-app/`

### ビルドとテスト（main-v2 を追加）

main-v2 の daml.yaml に `upgrades:` で v1 の DAR を指定。

```text
# cwd: book2-sample/ch25/collateral-app
$ ../../tools/bt.sh
$ dpm build
Created .daml/dist/collateral-app-main-0.0.2.dar
Created .daml/dist/collateral-app-test-0.0.1.dar
[dpm build exit 0]
$ cd test && dpm test 
Running tests (collateral-app-test) ...
Test Summary (collateral-app-test): 28 passed
daml/Init.daml: 1 test passed
daml/Test/AgentTest.daml: 2 tests passed
daml/Test/AssetTest.daml: 2 tests passed
daml/Test/DisclosureTest.daml: 2 tests passed
daml/Test/DvpTest.daml: 4 tests passed
daml/Test/FailureTest.daml: 6 tests passed
daml/Test/Fixtures.daml: 1 test passed
daml/Test/KeysTest.daml: 2 tests passed
daml/Test/PledgeTest.daml: 5 tests passed
daml/Test/TokenTest.daml: 3 tests passed
[dpm test exit 0]
[exit 0]
```
（全文: logs/ch25/01-build-test.txt）

### upgrade-check

```text
# cwd: book2-sample/ch25/collateral-app
$ dpm upgrade-check --both main/.daml/dist/collateral-app-main-0.0.1.dar main-v2/.daml/dist/collateral-app-main-0.0.2.dar 2>&1 | grep -v -E "DEBUG|lineage of package-name (daml-|ghc-)" | sed -e "s/^[0-9:.]* \[main\] //"; echo "[upgrade-check exit ${PIPESTATUS[0]}]"
# 参考: DEBUG 行（パッケージの一覧）と、daml-prim／daml-stdlib の検査の行は grep で省いた
dpm damlc inspect-dar --json main-v2/.daml/dist/collateral-app-main-0.0.2.dar | jq -r .main_package_id
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Typechecking upgrades for lineage of package-name collateral-app-main.
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Package 56a8cd66310a14867d3288f6705909364800e3b7414aca5727d569a02d0bdc14 (collateral-app-main v0.0.2) claims to upgrade package 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d (collateral-app-main v0.0.1)
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Typechecking upgrades for lineage of package-name collateral-app-main succeeded.
[upgrade-check exit 0]
56a8cd66310a14867d3288f6705909364800e3b7414aca5727d569a02d0bdc14
[exit 0]
```
（全文: logs/ch25/02-upgrade-check.txt）

### 失敗例：Optional でない項目の追加

ビルド（upgrades: 付き）で失敗、upgrade-check でも失敗。

```text
# 変更: variants/ch25/add-required-field を ch25/collateral-app に上書きした複製で実行
# 差分:
--- ch25/collateral-app/./main-v2/daml/Collateral/Pledge.daml	2026-12-12 18:07:42
+++ ./main-v2/daml/Collateral/Pledge.daml	2026-12-12 18:09:18
@@ -10,7 +10,7 @@
     pledgeId     : Text     -- 担保の番号
     instrumentId : Text     -- 求める銘柄
     minAmount    : Decimal  -- 求める最低数量
-    deadline     : Optional Time  -- v2 で追加：差し入れの期限（v1 のコントラクトでは None になる）
+    deadline     : Time           -- 失敗例：Optional でないフィールドを足す
   where
     signatory pledgee
     observer owner
@@ -29,7 +29,7 @@
         assertMsg "数量が足りない" (asset.amount >= minAmount)
         -- v2 で追加：期限があれば過ぎていないかを確かめる
         now <- getTime
-        assertMsg "差し入れの期限を過ぎている" (optional True (now <=) deadline)
+        assertMsg "差し入れの期限を過ぎている" (now <= deadline)
         exercise assetCid Pledge with pledgee; pledgeId
 
     -- 保有者が断る
# cwd: collateral-app/.
$ <book2-sample>/tools/upgrade-steps.sh
$ cd main-v2 && dpm build   # daml.yaml に upgrades: ../main/.daml/dist/collateral-app-main-0.0.1.dar
Severity: DsError
error type checking template Collateral.Pledge.PledgeRequest :
  The upgraded template PledgeRequest has added new fields, but the following new fields are not Optional:
    Field 'deadline' with type Timestamp
ERROR: Creation of DAR file failed.
[dpm build exit 1]
$ (upgrades: を外して main-v2 をビルドし直す)
[dpm build exit 0]
$ dpm upgrade-check --both main/.daml/dist/collateral-app-main-0.0.1.dar main-v2/.daml/dist/collateral-app-main-0.0.2.dar
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Typechecking upgrades for lineage of package-name collateral-app-main.
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Package 8eacd67a767dd5afa7c4a4f13c84002b9c94660fef5ffbbd7a9db90346c29e39 (collateral-app-main v0.0.2) claims to upgrade package 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d (collateral-app-main v0.0.1)
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- NOT_VALID_UPGRADE_PACKAGE(8,0): Upgrade checks indicate that 8eacd67a767dd5afa7c4a4f13c84002b9c94660fef5ffbbd7a9db90346c29e39 (collateral-app-main v0.0.2) cannot be an upgrade of 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d (collateral-app-main v0.0.1). Reason: The upgraded template PledgeRequest has added new fields, but those fields are not Optional.
ERROR com.digitalasset.daml.lf.validation.UpgradeCheckMain -- Error while checking two DARs:
Upgrade checks indicate that 8eacd67a767dd5afa7c4a4f13c84002b9c94660fef5ffbbd7a9db90346c29e39 (collateral-app-main v0.0.2) cannot be an upgrade of 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d (collateral-app-main v0.0.1). Reason: The upgraded template PledgeRequest has added new fields, but those fields are not Optional.
Upgrade checking main/.daml/dist/collateral-app-main-0.0.1.dar gave following error(s):
File:     main/.daml/dist/collateral-app-main-0.0.1.dar
Hidden:   no
Range:    6:10-13:24
Source:   Daml-LF typechecker
Severity: DsError
Message: 
error type checking template Collateral.Pledge.PledgeRequest :
  The upgraded template PledgeRequest has added new fields, but the following new fields are not Optional:
    Field 'deadline' with type Timestamp
[upgrade-check exit 1]
[exit 0]
```
（全文: logs/ch25/variant-add-required-field.txt）

### 失敗例：項目の削除

```text
# 変更: variants/ch25/remove-field を ch25/collateral-app に上書きした複製で実行
# 差分:
--- ch25/collateral-app/./main-v2/daml/Collateral/Pledge.daml	2026-12-12 18:07:42
+++ ./main-v2/daml/Collateral/Pledge.daml	2026-12-12 18:09:18
@@ -9,12 +9,10 @@
     owner        : Party    -- 保有者（応じる側）
     pledgeId     : Text     -- 担保の番号
     instrumentId : Text     -- 求める銘柄
-    minAmount    : Decimal  -- 求める最低数量
     deadline     : Optional Time  -- v2 で追加：差し入れの期限（v1 のコントラクトでは None になる）
   where
     signatory pledgee
     observer owner
-    ensure minAmount > 0.0
 
     -- 保有者が資産を指定して応じる。担保権者の権限（signatory）と
     -- 保有者の権限（controller）がここで合わさり、Pledge を行使できる
@@ -26,7 +24,6 @@
         asset <- fetch assetCid
         assertMsg "自分の資産ではない" (asset.owner == owner)
         assertMsg "依頼された銘柄と違う" (asset.instrumentId == instrumentId)
-        assertMsg "数量が足りない" (asset.amount >= minAmount)
         -- v2 で追加：期限があれば過ぎていないかを確かめる
         now <- getTime
         assertMsg "差し入れの期限を過ぎている" (optional True (now <=) deadline)
# cwd: collateral-app/.
$ <book2-sample>/tools/upgrade-steps.sh
$ cd main-v2 && dpm build   # daml.yaml に upgrades: ../main/.daml/dist/collateral-app-main-0.0.1.dar
Severity: DsError
error type checking template Collateral.Pledge.PledgeRequest :
  The upgraded template PledgeRequest is missing some of its original fields: 'minAmount'
ERROR: Creation of DAR file failed.
[dpm build exit 1]
$ (upgrades: を外して main-v2 をビルドし直す)
[dpm build exit 0]
$ dpm upgrade-check --both main/.daml/dist/collateral-app-main-0.0.1.dar main-v2/.daml/dist/collateral-app-main-0.0.2.dar
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Typechecking upgrades for lineage of package-name collateral-app-main.
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Package decc938f81ff4f19281d3fffdfce4192d71a9b48d7bd7b210de29987d9a24194 (collateral-app-main v0.0.2) claims to upgrade package 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d (collateral-app-main v0.0.1)
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- NOT_VALID_UPGRADE_PACKAGE(8,0): Upgrade checks indicate that decc938f81ff4f19281d3fffdfce4192d71a9b48d7bd7b210de29987d9a24194 (collateral-app-main v0.0.2) cannot be an upgrade of 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d (collateral-app-main v0.0.1). Reason: The upgraded template PledgeRequest is missing some of its original fields.
ERROR com.digitalasset.daml.lf.validation.UpgradeCheckMain -- Error while checking two DARs:
Upgrade checks indicate that decc938f81ff4f19281d3fffdfce4192d71a9b48d7bd7b210de29987d9a24194 (collateral-app-main v0.0.2) cannot be an upgrade of 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d (collateral-app-main v0.0.1). Reason: The upgraded template PledgeRequest is missing some of its original fields.
Upgrade checking main/.daml/dist/collateral-app-main-0.0.1.dar gave following error(s):
File:     main/.daml/dist/collateral-app-main-0.0.1.dar
Hidden:   no
Range:    6:10-12:33
Source:   Daml-LF typechecker
Severity: DsError
Message: 
error type checking template Collateral.Pledge.PledgeRequest :
  The upgraded template PledgeRequest is missing some of its original fields: 'minAmount'
[upgrade-check exit 1]
[exit 0]
```
（全文: logs/ch25/variant-remove-field.txt）

### 失敗例：choice の削除

```text
# 変更: variants/ch25/remove-choice を ch25/collateral-app に上書きした複製で実行
# 差分:
--- ch25/collateral-app/./main-v2/daml/Collateral/Pledge.daml	2026-12-12 18:07:42
+++ ./main-v2/daml/Collateral/Pledge.daml	2026-12-12 18:09:18
@@ -32,11 +32,6 @@
         assertMsg "差し入れの期限を過ぎている" (optional True (now <=) deadline)
         exercise assetCid Pledge with pledgee; pledgeId
 
-    -- 保有者が断る
-    choice RejectPledge : ()
-      controller owner
-      do pure ()
-
 -- 保有者が担保権者に、担保から外す（引き出す）ことを求める依頼
 template WithdrawalRequest
   with
# cwd: collateral-app/.
$ <book2-sample>/tools/upgrade-steps.sh
$ cd main-v2 && dpm build   # daml.yaml に upgrades: ../main/.daml/dist/collateral-app-main-0.0.1.dar
Severity: DsError
error type checking template Collateral.Pledge.PledgeRequest :
  Choice RejectPledge appears in package that is being upgraded, but does not appear in this package.
ERROR: Creation of DAR file failed.
[dpm build exit 1]
$ (upgrades: を外して main-v2 をビルドし直す)
[dpm build exit 0]
$ dpm upgrade-check --both main/.daml/dist/collateral-app-main-0.0.1.dar main-v2/.daml/dist/collateral-app-main-0.0.2.dar
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Typechecking upgrades for lineage of package-name collateral-app-main.
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Package 1319cd1ab91f4df4f723aab29e7a3831b2e25c2da36e6d95849afd6bd53f80fb (collateral-app-main v0.0.2) claims to upgrade package 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d (collateral-app-main v0.0.1)
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- NOT_VALID_UPGRADE_PACKAGE(8,0): Upgrade checks indicate that 1319cd1ab91f4df4f723aab29e7a3831b2e25c2da36e6d95849afd6bd53f80fb (collateral-app-main v0.0.2) cannot be an upgrade of 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d (collateral-app-main v0.0.1). Reason: Choice RejectPledge appears in package that is being upgraded, but does not appear in the upgrading package.
ERROR com.digitalasset.daml.lf.validation.UpgradeCheckMain -- Error while checking two DARs:
Upgrade checks indicate that 1319cd1ab91f4df4f723aab29e7a3831b2e25c2da36e6d95849afd6bd53f80fb (collateral-app-main v0.0.2) cannot be an upgrade of 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d (collateral-app-main v0.0.1). Reason: Choice RejectPledge appears in package that is being upgraded, but does not appear in the upgrading package.
Upgrade checking main/.daml/dist/collateral-app-main-0.0.1.dar gave following error(s):
File:     main/.daml/dist/collateral-app-main-0.0.1.dar
Hidden:   no
Range:    6:10-13:33
Source:   Daml-LF typechecker
Severity: DsError
Message: 
error type checking template Collateral.Pledge.PledgeRequest :
  Choice RejectPledge appears in package that is being upgraded, but does not appear in this package.
[upgrade-check exit 1]
[exit 0]
```
（全文: logs/ch25/variant-remove-choice.txt）

### 失敗例：choice の戻り値の型の変更

```text
# 変更: variants/ch25/choice-return-type を ch25/collateral-app に上書きした複製で実行
# 差分:
--- ch25/collateral-app/./main-v2/daml/Collateral/Asset.daml	2026-12-12 15:07:29
+++ ./main-v2/daml/Collateral/Asset.daml	2026-12-12 18:09:18
@@ -50,12 +50,12 @@
         create this with amount = amount + other.amount
 
     -- 単価を渡して評価額を返す。資産はアーカイブされない
-    nonconsuming choice Valuate : Decimal
+    nonconsuming choice Valuate : Int
       with
         price : Decimal
       controller owner
       do
-        pure (amount * price)
+        pure (truncate (amount * price))
 
     -- 担保に入れる。担保権者も signatory に加わるので、保有者と担保権者の両方の権限が要る
     choice Pledge : ContractId Asset
# cwd: collateral-app/.
$ <book2-sample>/tools/upgrade-steps.sh
$ cd main-v2 && dpm build   # daml.yaml に upgrades: ../main/.daml/dist/collateral-app-main-0.0.1.dar
Severity: DsError
error type checking template Collateral.Asset.Asset choice Valuate:
  The upgraded choice Valuate cannot change its return type.
ERROR: Creation of DAR file failed.
[dpm build exit 1]
$ (upgrades: を外して main-v2 をビルドし直す)
[dpm build exit 0]
$ dpm upgrade-check --both main/.daml/dist/collateral-app-main-0.0.1.dar main-v2/.daml/dist/collateral-app-main-0.0.2.dar
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Typechecking upgrades for lineage of package-name collateral-app-main.
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Package ecf5b228698ba072830cc8276f9abc5079e6cab7efe0aa2a6134df71742f96ef (collateral-app-main v0.0.2) claims to upgrade package 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d (collateral-app-main v0.0.1)
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- NOT_VALID_UPGRADE_PACKAGE(8,0): Upgrade checks indicate that ecf5b228698ba072830cc8276f9abc5079e6cab7efe0aa2a6134df71742f96ef (collateral-app-main v0.0.2) cannot be an upgrade of 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d (collateral-app-main v0.0.1). Reason: The upgraded choice Valuate cannot change its return type.
ERROR com.digitalasset.daml.lf.validation.UpgradeCheckMain -- Error while checking two DARs:
Upgrade checks indicate that ecf5b228698ba072830cc8276f9abc5079e6cab7efe0aa2a6134df71742f96ef (collateral-app-main v0.0.2) cannot be an upgrade of 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d (collateral-app-main v0.0.1). Reason: The upgraded choice Valuate cannot change its return type.
Upgrade checking main/.daml/dist/collateral-app-main-0.0.1.dar gave following error(s):
File:     main/.daml/dist/collateral-app-main-0.0.1.dar
Hidden:   no
Range:    14:10-20:39
Source:   Daml-LF typechecker
Severity: DsError
Message: 
error type checking template Collateral.Asset.Asset choice Valuate:
  The upgraded choice Valuate cannot change its return type.
[upgrade-check exit 1]
[exit 0]
```
（全文: logs/ch25/variant-choice-return-type.txt）

### 失敗例：key の削除

```text
# 変更: variants/ch25/key-removal を ch25/collateral-app に上書きした複製で実行
# 差分:
--- ch25/collateral-app/./multi-package.yaml	2026-12-12 18:06:54
+++ ./multi-package.yaml	2026-12-12 18:13:59
@@ -4,5 +4,6 @@
 - ./main
 - ./main-v2
 - ./keys
+- ./keys-v2
 - ./token
 - ./test
# cwd: collateral-app/.
$ (cd keys && dpm build > <scratchpad>/b2s/k1.txt 2>&1); cd keys-v2 && dpm build 2>&1 | sed -e 's/\x1b\[[0-9;]*m//g' | grep -E '(Severity|error type checking|warning while|The upgraded|key|ERROR: Creation)'; echo "[dpm build exit ${PIPESTATUS[0]}]"
Running multi-package build of collateral-app-keys.
<複製>/collateral-app/keys is unchanged.
Building <複製>/collateral-app/keys-v2
Compiling collateral-app-keys to a DAR.
  <複製>/collateral-app/keys-v2/daml/Keys/Account.daml
Severity: DsError
error type checking template Keys.Account.CollateralAccount key:
  The upgraded template CollateralAccount cannot remove its key.
ERROR: Creation of DAR file failed.
* Depends on: BuildMulti; <複製>/collateral-app/keys-v2
[dpm build exit 1]
[exit 0]
```
（全文: logs/ch25/variant-key-removal.txt）

### signatory の変更：ビルドは警告で通る

ビルドも upgrade-check も警告（DsWarning）だけで終了コード 0。

```text
# 変更: variants/ch25/signatory-change を ch25/collateral-app に上書きした複製で実行
# 差分:
--- ch25/collateral-app/./main-v2/daml/Collateral/Pledge.daml	2026-12-12 18:07:42
+++ ./main-v2/daml/Collateral/Pledge.daml	2026-12-12 18:09:18
@@ -12,7 +12,7 @@
     minAmount    : Decimal  -- 求める最低数量
     deadline     : Optional Time  -- v2 で追加：差し入れの期限（v1 のコントラクトでは None になる）
   where
-    signatory pledgee
+    signatory pledgee, owner
     observer owner
     ensure minAmount > 0.0
 
# cwd: collateral-app/.
$ <book2-sample>/tools/upgrade-steps.sh
$ cd main-v2 && dpm build   # daml.yaml に upgrades: ../main/.daml/dist/collateral-app-main-0.0.1.dar
Severity: DsWarning
warning while type checking template Collateral.Pledge.PledgeRequest signatories:
  The upgraded template PledgeRequest has changed the definition of its signatories.
  There is 1 difference in the expression:
    Expression is structurally different.
  Upgrade this warning to an error -Werror=upgraded-template-expression-changed
  Disable this warning entirely with -Wno-upgraded-template-expression-changed
[dpm build exit 0]
$ (upgrades: を外して main-v2 をビルドし直す)
[dpm build exit 0]
$ dpm upgrade-check --both main/.daml/dist/collateral-app-main-0.0.1.dar main-v2/.daml/dist/collateral-app-main-0.0.2.dar
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Typechecking upgrades for lineage of package-name collateral-app-main.
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Package 4d556389018ecbdb78646800c87492c04a9940ca4e102036d8e5eefee822dedd (collateral-app-main v0.0.2) claims to upgrade package 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d (collateral-app-main v0.0.1)
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Typechecking upgrades for lineage of package-name collateral-app-main succeeded.
Upgrade checking main/.daml/dist/collateral-app-main-0.0.1.dar gave following error(s):
File:     main/.daml/dist/collateral-app-main-0.0.1.dar
Hidden:   no
Range:    6:10-13:33
Source:   Daml-LF typechecker
Severity: DsWarning
Message: 
warning while type checking template Collateral.Pledge.PledgeRequest signatories:
  The upgraded template PledgeRequest has changed the definition of its signatories.
  There is 1 difference in the expression:
    Expression is structurally different.
  Upgrade this warning to an error -Werror=upgraded-template-expression-changed
  Disable this warning entirely with -Wno-upgraded-template-expression-changed
[upgrade-check exit 0]
[exit 0]
```
（全文: logs/ch25/variant-signatory-change.txt）

### observer の変更

同じく警告だけ。

```text
# 変更: variants/ch25/observer-change を ch25/collateral-app に上書きした複製で実行
# 差分:
--- ch25/collateral-app/./main-v2/daml/Collateral/Pledge.daml	2026-12-12 18:07:42
+++ ./main-v2/daml/Collateral/Pledge.daml	2026-12-12 18:09:18
@@ -13,7 +13,7 @@
     deadline     : Optional Time  -- v2 で追加：差し入れの期限（v1 のコントラクトでは None になる）
   where
     signatory pledgee
-    observer owner
+    observer owner, pledgee
     ensure minAmount > 0.0
 
     -- 保有者が資産を指定して応じる。担保権者の権限（signatory）と
# cwd: collateral-app/.
$ <book2-sample>/tools/upgrade-steps.sh
$ cd main-v2 && dpm build   # daml.yaml に upgrades: ../main/.daml/dist/collateral-app-main-0.0.1.dar
Severity: DsWarning
warning while type checking template Collateral.Pledge.PledgeRequest observers:
  The upgraded template PledgeRequest has changed the definition of its observers.
  There are 2 differences in the expression, including:
    Name owner and name pledgee differ for the following reason: Nothing
    Expression is structurally different.
  Upgrade this warning to an error -Werror=upgraded-template-expression-changed
  Disable this warning entirely with -Wno-upgraded-template-expression-changed
[dpm build exit 0]
$ (upgrades: を外して main-v2 をビルドし直す)
[dpm build exit 0]
$ dpm upgrade-check --both main/.daml/dist/collateral-app-main-0.0.1.dar main-v2/.daml/dist/collateral-app-main-0.0.2.dar
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Typechecking upgrades for lineage of package-name collateral-app-main.
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Package 1473b600243d43e7564ce47cc29024d43511e59284cd7b36c62d3f4b03a27b5c (collateral-app-main v0.0.2) claims to upgrade package 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d (collateral-app-main v0.0.1)
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Typechecking upgrades for lineage of package-name collateral-app-main succeeded.
Upgrade checking main/.daml/dist/collateral-app-main-0.0.1.dar gave following error(s):
File:     main/.daml/dist/collateral-app-main-0.0.1.dar
Hidden:   no
Range:    6:10-13:33
Source:   Daml-LF typechecker
Severity: DsWarning
Message: 
warning while type checking template Collateral.Pledge.PledgeRequest observers:
  The upgraded template PledgeRequest has changed the definition of its observers.
  There are 2 differences in the expression, including:
    Name owner and name pledgee differ for the following reason: Nothing
    Expression is structurally different.
  Upgrade this warning to an error -Werror=upgraded-template-expression-changed
  Disable this warning entirely with -Wno-upgraded-template-expression-changed
[upgrade-check exit 0]
[exit 0]
```
（全文: logs/ch25/variant-observer-change.txt）

### ensure の変更

同じく警告だけ。

```text
# 変更: variants/ch25/ensure-change を ch25/collateral-app に上書きした複製で実行
# 差分:
--- ch25/collateral-app/./main-v2/daml/Collateral/Pledge.daml	2026-12-12 18:07:42
+++ ./main-v2/daml/Collateral/Pledge.daml	2026-12-12 18:09:18
@@ -14,7 +14,7 @@
   where
     signatory pledgee
     observer owner
-    ensure minAmount > 0.0
+    ensure minAmount >= 1.0
 
     -- 保有者が資産を指定して応じる。担保権者の権限（signatory）と
     -- 保有者の権限（controller）がここで合わさり、Pledge を行使できる
# cwd: collateral-app/.
$ <book2-sample>/tools/upgrade-steps.sh
$ cd main-v2 && dpm build   # daml.yaml に upgrades: ../main/.daml/dist/collateral-app-main-0.0.1.dar
Severity: DsWarning
warning while type checking template Collateral.Pledge.PledgeRequest precondition:
  The upgraded template PledgeRequest has changed the definition of its precondition.
  There are 2 differences in the expression, including:
    Expression is structurally different.
    Expression is structurally different.
  Upgrade this warning to an error -Werror=upgraded-template-expression-changed
  Disable this warning entirely with -Wno-upgraded-template-expression-changed
[dpm build exit 0]
$ (upgrades: を外して main-v2 をビルドし直す)
[dpm build exit 0]
$ dpm upgrade-check --both main/.daml/dist/collateral-app-main-0.0.1.dar main-v2/.daml/dist/collateral-app-main-0.0.2.dar
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Typechecking upgrades for lineage of package-name collateral-app-main.
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Package df2a88845b9cb6b28325170627229b70dc4ca4f72ffafbcf4595f2ba728561a4 (collateral-app-main v0.0.2) claims to upgrade package 10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d (collateral-app-main v0.0.1)
INFO com.digitalasset.canton.platform.apiserver.services.admin.PackageUpgradeValidator -- Typechecking upgrades for lineage of package-name collateral-app-main succeeded.
Upgrade checking main/.daml/dist/collateral-app-main-0.0.1.dar gave following error(s):
File:     main/.daml/dist/collateral-app-main-0.0.1.dar
Hidden:   no
Range:    6:10-13:33
Source:   Daml-LF typechecker
Severity: DsWarning
Message: 
warning while type checking template Collateral.Pledge.PledgeRequest precondition:
  The upgraded template PledgeRequest has changed the definition of its precondition.
  There are 2 differences in the expression, including:
    Expression is structurally different.
    Expression is structurally different.
  Upgrade this warning to an error -Werror=upgraded-template-expression-changed
  Disable this warning entirely with -Wno-upgraded-template-expression-changed
[upgrade-check exit 0]
[exit 0]
```
（全文: logs/ch25/variant-ensure-change.txt）

### v2 をノードに入れる

```text
# cwd: book2-sample/ch25/collateral-app
$ (cat node/upload-v2.sc; echo exit) | canton -c node/remote.conf --no-tty --log-file-name=<scratchpad>/b2s/console.log
Compiling <book2-sample>/ch25/collateral-app/(console)
   _____            _
  / ____|          | |
 | |     __ _ _ __ | |_ ___  _ __
 | |    / _` | '_ \| __/ _ \| '_ \
 | |___| (_| | | | | || (_) | | | |
  \_____\__,_|_| |_|\__\___/|_| |_|

  Welcome to Canton!
  Type `help` to get started. `exit` to leave.


@ 
@ res0: Map[com.digitalasset.canton.console.ParticipantReference, String] = Map(
  Participant 'participant1' -> "56a8cd66310a14867d3288f6705909364800e3b7414aca5727d569a02d0bdc14",
  Participant 'participant2' -> "56a8cd66310a14867d3288f6705909364800e3b7414aca5727d569a02d0bdc14"
)

@ res1: Seq[String] = List(
  "10a0688ef52d 0.0.1",
  "56a8cd66310a 0.0.2"
)

@ res2: Seq[String] = List(
  "10a0688ef52d validFrom=None validUntil=None",
  "56a8cd66310a validFrom=None validUntil=None",
  "10a0688ef52d validFrom=None validUntil=None",
  "56a8cd66310a validFrom=None validUntil=None"
)

@ Bye!
[exit 0]
```
（全文: logs/ch25/03-upload-v2.txt）

### v1 のコントラクトを v2 のもとで読む

templateId は作ったときの v1 のまま。deadline は返らない。

```text
# cwd: book2-sample/ch25/collateral-app
$ api/pledge-requests.sh
{"package":"10a0688ef52d","representativePackageId":"10a0688ef52d","contractId":"0029c097aea43a46c830","createArgument":{"pledgeId":"PLEDGE-005","instrumentId":"JGB-10Y","minAmount":"60.0000000000"}}
[exit 0]
```
（全文: logs/ch25/04-v1-contract-under-v2.txt）

### v2 で作る・v1 の依頼に v2 の choice で応じる

パッケージ名指定では v2 が選ばれる。v1 で作った依頼も v2 の AcceptPledge で処理され、イベントのパッケージは v2。

```text
# cwd: book2-sample/ch25/collateral-app
$ source api/env.sh
api/request-pledge-v2.sh PLEDGE-101 JGB-10Y 10 2026-01-01T00:00:00Z
api/request-pledge-v2.sh PLEDGE-102 JGB-2Y 10 2027-12-31T00:00:00Z
api/pledge-requests.sh
ASSET=$(api/cid.sh $P1 $OWNER Collateral.Asset:Asset ".instrumentId == \"JGB-10Y\" and .lock == null")
echo "# 期限切れの v2 の依頼に応じる"
api/accept-pledge-v.sh $(api/cid.sh $P1 $OWNER Collateral.Pledge:PledgeRequest ".pledgeId == \"PLEDGE-101\"") $ASSET
echo "# v1 で作られた依頼（PLEDGE-005）に応じる。deadline は None として扱われる"
api/accept-pledge-v.sh $(api/cid.sh $P1 $OWNER Collateral.Pledge:PledgeRequest ".pledgeId == \"PLEDGE-005\"") $ASSET
CreatedEvent package=56a8cd66310a Collateral.Pledge:PledgeRequest 0033b8f7e2ecaa46ec2a…
CreatedEvent package=56a8cd66310a Collateral.Pledge:PledgeRequest 00a0e663ce84b2ff8a08…
{"package":"10a0688ef52d","representativePackageId":"10a0688ef52d","contractId":"0029c097aea43a46c830","createArgument":{"pledgeId":"PLEDGE-005","instrumentId":"JGB-10Y","minAmount":"60.0000000000"}}
{"package":"56a8cd66310a","representativePackageId":"56a8cd66310a","contractId":"0033b8f7e2ecaa46ec2a","createArgument":{"pledgeId":"PLEDGE-101","instrumentId":"JGB-10Y","minAmount":"10.0000000000","deadline":"2026-01-01T00:00:00Z"}}
{"package":"56a8cd66310a","representativePackageId":"56a8cd66310a","contractId":"00a0e663ce84b2ff8a08","createArgument":{"pledgeId":"PLEDGE-102","instrumentId":"JGB-2Y","minAmount":"10.0000000000","deadline":"2027-12-31T00:00:00Z"}}
# 期限切れの v2 の依頼に応じる
DAML_FAILURE Interpretation error: Error: User failure: UNHANDLED_EXCEPTION/DA.Exception.AssertionFailed:AssertionFailed (error category 9): 差し入れの期限を過ぎている
# v1 で作られた依頼（PLEDGE-005）に応じる。deadline は None として扱われる
ArchivedEvent package=56a8cd66310a Collateral.Pledge:PledgeRequest 0029c097aea43a46c830…
ArchivedEvent package=56a8cd66310a Collateral.Asset:Asset 0015a0ed18d251a58538…
CreatedEvent package=56a8cd66310a Collateral.Asset:Asset 0011ef06c4b033afe5d1…
[exit 0]
```
（全文: logs/ch25/05-v2-create-and-accept.txt）

### v1 のパッケージ ID を名指しする

v1 の項目だけなら作れる。deadline を渡すと `Unexpected fields: deadline`。

```text
# cwd: book2-sample/ch25/collateral-app
$ V1=10a0688ef52d31bbada5fe0e2525f42cea673692317f220a615213b586df5e6d
echo "# v1 を名指しして、v1 の項目だけで作る"
api/create-pinned.sh $V1 PLEDGE-103
echo "# v1 を名指しして、v2 で足した deadline を渡す"
api/create-pinned.sh $V1 PLEDGE-104 2027-12-31T00:00:00Z
# v1 を名指しして、v1 の項目だけで作る
CreatedEvent package=10a0688ef52d Collateral.Pledge:PledgeRequest 00aabd93b6197798dbd4…
# v1 を名指しして、v2 で足した deadline を渡す
INVALID_ARGUMENT The submitted request has invalid arguments: Unexpected fields: deadline
[exit 0]
```
（全文: logs/ch25/06-pinned-v1-package.txt）

### signatory を変えた v3 を実行時に使う

v3 のビルドと投入は通る。既存の v1・v2 のコントラクトをパッケージ名で行使すると INTERPRETATION_UPGRADE_ERROR_VALIDATION_FAILED。v2 のパッケージ ID を名指しすれば行使できる。新規作成は v3 の signatory に保有者が加わるため DAML_AUTHORIZATION_ERROR。

```text
# 変更: variants/ch25/signatory-change-runtime を ch25/collateral-app に上書きした複製で実行
# 差分:
--- ch25/collateral-app/./multi-package.yaml	2026-12-12 18:06:54
+++ ./multi-package.yaml	2026-12-12 18:15:47
@@ -3,6 +3,7 @@
 packages:
 - ./main
 - ./main-v2
+- ./main-v3
 - ./keys
 - ./token
 - ./test
# cwd: collateral-app/.
$ <book2-sample>/tools/signatory-runtime.sh
$ cd main-v3 && dpm build
Created .daml/dist/collateral-app-main-0.0.2.dar
Severity: DsWarning
warning while type checking template Collateral.Pledge.PledgeRequest signatories:
  The upgraded template PledgeRequest has changed the definition of its signatories.
Created .daml/dist/collateral-app-main-0.0.3.dar
$ canton -c node/remote.conf --no-tty  # participants.all.dars.upload("main-v3/.daml/dist/collateral-app-main-0.0.3.dar")
@ res0: Map[com.digitalasset.canton.console.ParticipantReference, String] = Map(
  Participant 'participant1' -> "bbbb2af877022437590eff08aab16130bf096f80b4cda2dc9d8a5d79bc2feac5",
  Participant 'participant2' -> "bbbb2af877022437590eff08aab16130bf096f80b4cda2dc9d8a5d79bc2feac5"
)
$ api/pledge-requests.sh
{"package":"56a8cd66310a","representativePackageId":"56a8cd66310a","contractId":"0033b8f7e2ecaa46ec2a","createArgument":{"pledgeId":"PLEDGE-101","instrumentId":"JGB-10Y","minAmount":"10.0000000000","deadline":"2026-01-01T00:00:00Z"}}
{"package":"56a8cd66310a","representativePackageId":"56a8cd66310a","contractId":"00a0e663ce84b2ff8a08","createArgument":{"pledgeId":"PLEDGE-102","instrumentId":"JGB-2Y","minAmount":"10.0000000000","deadline":"2027-12-31T00:00:00Z"}}
{"package":"10a0688ef52d","representativePackageId":"10a0688ef52d","contractId":"00aabd93b6197798dbd4","createArgument":{"pledgeId":"PLEDGE-103","instrumentId":"JGB-2Y","minAmount":"10.0000000000"}}
# v2 で作られた依頼（PLEDGE-102）を、パッケージ名で RejectPledge する（v3 が選ばれる）
INTERPRETATION_UPGRADE_ERROR_VALIDATION_FAILED INTERPRETATION_UPGRADE_ERROR_VALIDATION_FAILED(8,48aaa601): Interpretation error: Error: Validation fails when trying to upgrade the contract 00a0e663ce84b2ff8a08d4c0966f85c44c1bccd48bf68b920da53727fbee63bbb2ca1212201c07510e05ae71cfbb4ba063e644492053d192db5d133806103349f2112590e4 from Collateral.Pledge:PledgeRequest@56a8cd66 to Collateral.Pledge:PledgeRequest@bbbb2af8
Verify that neither the signatories, nor the observers, nor the contract key, nor the key's maintainers, nor the package name have changed
original package name is collateral-app-main
original signator...
# v1 で作られた依頼（PLEDGE-103）を、パッケージ名で RejectPledge する
INTERPRETATION_UPGRADE_ERROR_VALIDATION_FAILED INTERPRETATION_UPGRADE_ERROR_VALIDATION_FAILED(8,73d84017): Interpretation error: Error: Validation fails when trying to upgrade the contract 00aabd93b6197798dbd4d67156ac26ea98d4978176ff837724a68419ee4a1a397fca12122067a8c11023e26c2ba22a27241d4721b1eb6999ec6fea570a05fdb6d5e1a7861f from Collateral.Pledge:PledgeRequest@10a0688e to Collateral.Pledge:PledgeRequest@bbbb2af8
Verify that neither the signatories, nor the observers, nor the contract key, nor the key's maintainers, nor the package name have changed
original package name is collateral-app-main
original signator...
# PLEDGE-102 を、v2 のパッケージ ID を名指しして RejectPledge する
ArchivedEvent package=56a8cd66310a Collateral.Pledge:PledgeRequest
# 新しい依頼を、パッケージ名で担保権者だけで作る（v3 では保有者も signatory）
DAML_AUTHORIZATION_ERROR Interpretation error: Error: node NodeId(0) (bbbb2af877022437590eff08aab16130bf096f80b4cda2dc9d8a5d79bc2feac5:Collateral.Pledge:PledgeRequest) requires authorizers Owner::122078e36361dcbd74139ea6ef10f020776de4cbd09e166dcc94a8b20d93d500b45c,Pledgee::1220e85f385188a53ecb3af9b3a83e0583c3c2074c5872c28f178b7673932b375bce, but only Pledgee::1220e85f385188a53ecb3af9b3a83e0583c3c2074c5872c28f178b7673932b375bce were given
[exit 0]
```
（全文: logs/ch25/variant-signatory-change-runtime.txt）

### daemon の停止

```text
$ kill <canton daemon の pid>
# 停止まで 2 秒
# 停止した
```
（全文: logs/ch25/07-daemon-stop.txt）

## 第26章 運用（永続化・バックアップ・監視）

スナップショット：`ch26/collateral-app/`

### （2026-12-13）第25章までの daemon の停止

kill で4秒、5011 の待ち受けが無くなる。

```text
# 2026-12-13。第26章 26.1 の冒頭の停止を、ch21 の検証の台帳（daemon は第15章の node/canton.conf）で確かめた。PQS の停止は logs/ch22/08-queries-by-party-localpg.txt の末尾
$ kill $(pgrep -f 'canton-open-source-3.8.1.*daemon')
# 対象の pid: 59611（この記録の前に起動した daemon 59611 と一致）
# 停止まで 4 秒
$ lsof -nP -iTCP:5011 -sTCP:LISTEN | wc -l
       0
```
（全文: logs/ch26/00-stop-daemon-and-pqs.txt）

### DB の作成

第22章のコンテナに4ノード分の DB を作った。

```text
# cwd: book2-sample/ch26/collateral-app
$ node/create-dbs.sh
CREATE DATABASE
CREATE DATABASE
CREATE DATABASE
CREATE DATABASE
                                                    List of databases
      Name       | Owner | Encoding | Locale Provider |  Collate   |   Ctype    | Locale | ICU Rules | Access privileges 
-----------------+-------+----------+-----------------+------------+------------+--------+-----------+-------------------
 b2_mediator1    | pqs   | UTF8     | libc            | en_US.utf8 | en_US.utf8 |        |           | 
 b2_participant1 | pqs   | UTF8     | libc            | en_US.utf8 | en_US.utf8 |        |           | 
 b2_participant2 | pqs   | UTF8     | libc            | en_US.utf8 | en_US.utf8 |        |           | 
 b2_sequencer1   | pqs   | UTF8     | libc            | en_US.utf8 | en_US.utf8 |        |           | 
(4 rows)

[exit 0]
```
（全文: logs/ch26/01-create-dbs.txt）

### bootstrap の書き方の失敗

is_connected には文字列をそのまま渡す（SynchronizerAlias の完全修飾名は topology パッケージに無い）。

```text
# cwd: book2-sample/ch26/collateral-app
$ canton daemon -c node/canton-pg.conf --bootstrap node/bootstrap-pg.canton
<book2-sample>/ch26/collateral-app/node/bootstrap-pg.canton:2: object SynchronizerAlias is not a member of package com.digitalasset.canton.topology
val res_0 = if (!participant1.synchronizers.is_connected(com.digitalasset.canton.topology.SynchronizerAlias.tryCreate("collateral"))) {
                                                                                          ^
2026-12-12 18:17:48,857 [main] ERROR c.digitalasset.canton.ServerRunner - Bootstrap script terminated with an error: Compilation Failed
# BOOTSTRAP-DONE まで 14 秒（計測は記録用のスクリプトによる）
```
（全文: logs/ch26/note-bootstrap-synchronizer-alias.txt）

### 初回起動

```text
# cwd: book2-sample/ch26/collateral-app
$ canton daemon -c node/canton-pg.conf --bootstrap node/bootstrap-pg.canton
BOOTSTRAP-DONE parties=Agent,Custodian,Owner,Pledgee,participant1,participant2
# BOOTSTRAP-DONE まで 28 秒（計測は記録用のスクリプトによる）
```
（全文: logs/ch26/02-daemon-start-first.txt）

### 初期データ

```text
# cwd: book2-sample/ch26/collateral-app
$ node/make-script-config.sh
cd test && dpm script --dar .daml/dist/collateral-app-test-0.0.1.dar --script-name NodeInit:initializeOnNodes --participant-config ../node/participants.json --input-file ../node/parties.json 2>&1 | grep -v CoordinatedShutdown; echo "[dpm script exit ${PIPESTATUS[0]}]"; cd ..
api/counts.sh
[dpm script exit 0]
participant1 ledger-end=40
   2   Collateral.Asset:Asset
   1   Collateral.Pledge:PledgeRequest
participant2 ledger-end=35
   1   Collateral.Agent:CollateralAgent
   1   Collateral.Pledge:PledgeRequest
[exit 0]
```
（全文: logs/ch26/03-init-contracts.txt）

### pg_dump（動かしたまま）

```text
# cwd: book2-sample/ch26/collateral-app
$ node/backup.sh
349971 b2_mediator1.dump
2911121 b2_participant1.dump
2904816 b2_participant2.dump
702410 b2_sequencer1.dump
b2_participant1.dump の TABLE DATA の数: 125
[exit 0]
```
（全文: logs/ch26/04-pg-dump.txt）

### バックアップ後の変更

```text
# cwd: book2-sample/ch26/collateral-app
$ source api/env.sh
echo "# バックアップの後に、保有者が担保の依頼に応じる（participant1 の DB はこの変更を知らない状態で戻すことになる）"
api/accept-pledge.sh $(api/cid.sh $P1 $OWNER Collateral.Pledge:PledgeRequest) $(api/cid.sh $P1 $OWNER Collateral.Asset:Asset ".instrumentId == \"JGB-10Y\"")
api/counts.sh
# バックアップの後に、保有者が担保の依頼に応じる（participant1 の DB はこの変更を知らない状態で戻すことになる）
ArchivedEvent Collateral.Pledge:PledgeRequest 0089d056b59d41054418… 
ArchivedEvent Collateral.Asset:Asset 006a4f4b120de4f2933a… 
CreatedEvent Collateral.Asset:Asset 00f2b4bd7294b87fceaa… 
participant1 ledger-end=43
   2   Collateral.Asset:Asset
participant2 ledger-end=38
   1   Collateral.Agent:CollateralAgent
   1   Collateral.Asset:Asset
[exit 0]
```
（全文: logs/ch26/05-change-after-backup.txt）

### メトリクス

```text
# cwd: book2-sample/ch26/collateral-app
$ curl -s 127.0.0.1:9000/metrics | wc -l
curl -s 127.0.0.1:9000/metrics | grep -E "^daml_health_status"
echo "# メトリクス名の頭（daml_<ノードの種類>_…）ごとの件数（_bucket などの派生は除く）"
curl -s 127.0.0.1:9000/metrics | grep -v "^#" | sed -e "s/[{ ].*//" -e "s/_\(bucket\|count\|sum\)$//" | sort -u | awk -F_ "{print \$1\"_\"\$2}" | sort | uniq -c
echo "# コマンドの処理件数と所要時間・検証中の数"
curl -s 127.0.0.1:9000/metrics | grep -E "^(daml_participant_api_commands_submissions_duration_seconds_count|daml_participant_api_commands_completion_duration_seconds_count|daml_participant_inflight_validation_requests|daml_participant_api_indexer_updates_total|daml_participant_api_indexer_updates)[{ ]" | cut -c1-220
echo "# JVM のメモリ（ヒープの使用量）"
curl -s 127.0.0.1:9000/metrics | grep -E "^jvm_memory_used_bytes\{.*heap" | head -3
    6327
daml_health_status{component="json_api",node="participant1",otel_scope_name="canton"} 1.0
daml_health_status{component="json_api",node="participant2",otel_scope_name="canton"} 1.0
daml_health_status{component="mediator1",node="mediator1",otel_scope_name="canton"} 1.0
daml_health_status{component="participant1",node="participant1",otel_scope_name="canton"} 1.0
daml_health_status{component="participant2",node="participant2",otel_scope_name="canton"} 1.0
daml_health_status{component="sequencer1",node="sequencer1",otel_scope_name="canton"} 1.0
# メトリクス名の頭（daml_<ノードの種類>_…）ごとの件数（_bucket などの派生は除く）
   6 daml_db
   3 daml_decryption
  15 daml_grpc
   1 daml_health
   4 daml_mediator
  59 daml_participant
   1 daml_pruning
 160 daml_sequencer
   3 daml_signing
  13 db_client
   3 jvm_buffer
   3 jvm_class
   3 jvm_cpu
   2 jvm_file
   3 jvm_gc
   5 jvm_memory
   2 jvm_system
   1 jvm_thread
   3 rpc_client
   1 target_info
# コマンドの処理件数と所要時間・検証中の数
daml_participant_api_commands_completion_duration_seconds_count{completionType="success",component="participant",node="participant1",otel_scope_name="canton"} 4
daml_participant_api_commands_completion_duration_seconds_count{completionType="success",component="participant",node="participant2",otel_scope_name="canton"} 3
daml_participant_api_commands_submissions_duration_seconds_count{component="participant",node="participant1",otel_scope_name="canton"} 4
daml_participant_api_commands_submissions_duration_seconds_count{component="participant",node="participant2",otel_scope_name="canton"} 3
daml_participant_api_indexer_updates{component="participant",node="participant1",otel_scope_name="canton"} 44.0
daml_participant_api_indexer_updates{component="participant",node="participant2",otel_scope_name="canton"} 39.0
daml_participant_inflight_validation_requests{component="participant",node="participant1",otel_scope_name="canton"} 0.0
daml_participant_inflight_validation_requests{component="participant",node="participant2",otel_scope_name="canton"} 0.0
# JVM のメモリ（ヒープの使用量）
jvm_memory_used_bytes{jvm_memory_pool_name="CodeHeap 'non-nmethods'",jvm_memory_type="non_heap",otel_scope_name="io.opentelemetry.runtime-telemetry",otel_scope_schema_url="https://opentelemetry.io/schemas/1.44.0",otel_scope_version="2.33.0-alpha"} 2971264.0
jvm_memory_used_bytes{jvm_memory_pool_name="CodeHeap 'non-profiled nmethods'",jvm_memory_type="non_heap",otel_scope_name="io.opentelemetry.runtime-telemetry",otel_scope_schema_url="https://opentelemetry.io/schemas/1.44.0",otel_scope_version="2.33.0-alpha"} 1.6586368E7
jvm_memory_used_bytes{jvm_memory_pool_name="CodeHeap 'profiled nmethods'",jvm_memory_type="non_heap",otel_scope_name="io.opentelemetry.runtime-telemetry",otel_scope_schema_url="https://opentelemetry.io/schemas/1.44.0",otel_scope_version="2.33.0-alpha"} 4.8205568E7
[exit 0]
```
（全文: logs/ch26/06-metrics.txt）

### 健全性・資源の上限・既定で閉じている操作

秘密鍵の書き出しはノード側で拒否（FAILED_PRECONDITION）。repair は Console 側の設定 `canton.features.enable-repair-commands` で止まる。

```text
# cwd: book2-sample/ch26/collateral-app
$ (cat node/ops.sc; echo exit) | canton -c node/remote.conf --no-tty --log-file-name=<scratchpad>/b2s/console.log
Compiling <book2-sample>/ch26/collateral-app/(console)
   _____            _
  / ____|          | |
 | |     __ _ _ __ | |_ ___  _ __
 | |    / _` | '_ \| __/ _ \| '_ \
 | |___| (_| | | | | || (_) | | | |
  \_____\__,_|_| |_|\__\___/|_| |_|

  Welcome to Canton!
  Type `help` to get started. `exit` to leave.


@ 
@ res0: Boolean = true

@ res1: NodeStatus[ParticipantStatus] = Participant id: PAR::participant1::12207f9f9eb9d061024c14ab0aeef0a4a500922e8ee99e3f202a282c095b7af91ec7
Uptime: 3m 24.372582s
Ports: 
	ledger: 5011
	admin: 5012
	json: 5013
Connected synchronizers: 
	local::1220f266dc72...::38-0
Unhealthy synchronizers: None
Active: true
Components: 
	db-storage : Ok()
	acs-commitment-processor-manager : Ok()
	ledger api indexer : Ok()
	Synchronizers:
		local::1220f266dc72...::38-0
			connected-synchronizer : Ok()
			sync-ephemeral-state : Ok()
			sequencer-client : Ok()
			acs-commitment-processor : Ok()
			sequencer-connection-pool : Ok()
			sequencer-subscription-pool : Ok()
			internal-sequencer-connection-sequencer1-0 : Ok()
			subscription-sequencer-connection-sequencer1-0 : Ok()
Version: 3.8.1
Supported protocol version(s): 36, 37, 38

@ res2: ResourceLimits = ResourceLimits(
  maxInflightValidationRequests = Some(
    value = NonNegativeNumeric(
      value = 500
    )
  ),
  maxSubmissionRate = Some(
    value = NonNegativeNumeric(
      value = 200
    )
  ),
  maxSubmissionBurstFactor = PositiveNumeric(
    value = 0.5
  )
)

@ 

@ res4: ResourceLimits = ResourceLimits(
  maxInflightValidationRequests = Some(
    value = NonNegativeNumeric(
      value = 100
    )
  ),
  maxSubmissionRate = Some(
    value = NonNegativeNumeric(
      value = 200
    )
  ),
  maxSubmissionBurstFactor = PositiveNumeric(
    value = 0.5
  )
)

@ 
@ fp: Fingerprint = 12207f9f9eb9...

@ 2026-12-12 18:21:29,975 [main] ERROR c.d.c.c.CantonConsoleEnvironment - Request failed for participant1.
  GrpcRequestRefusedByServer: FAILED_PRECONDITION/Remote export of private keys only allowed when explicitly enabled
  Request: ExportKeyPair(12207f9f9eb9...,38,None)
  Trailers: Metadata(content-type=application/grpc)
  Command SecretKeyAdministration.download invoked from cmd6.sc:1
com.digitalasset.canton.console.CommandFailure: Command execution failed.



@ 
@ 2026-12-12 18:21:30,048 [main] ERROR c.d.c.c.c.ParticipantRepairAdministration:participant=participant1 - The command is currently disabled.
You need to enable it explicitly by setting `canton.features.enable-repair-commands = yes` in your Canton configuration file (`.conf`).
Call site: com.digitalasset.canton.console.commands.ParticipantRepairAdministration.purge(ParticipantRepairAdministration.scala:87)

com.digitalasset.canton.console.CommandFailure: Command execution failed.



@ Bye!
[exit 0]
```
（全文: logs/ch26/07-ops-console.txt）

### 停止

```text
$ kill <canton daemon の pid>
# 停止まで 2 秒
# 停止した
```
（全文: logs/ch26/08-daemon-stop.txt）

### participant1 だけを pg_restore

```text
# cwd: book2-sample/ch26/collateral-app
$ node/restore-p1.sh
DROP DATABASE
CREATE DATABASE
[pg_restore exit 0]
public スキーマのテーブル数: 132
[exit 0]
```
（全文: logs/ch26/09-pg-restore.txt）

### 復元後の起動

```text
# cwd: book2-sample/ch26/collateral-app
$ canton daemon -c node/canton-pg.conf --bootstrap node/bootstrap-pg.canton
BOOTSTRAP-DONE parties=Agent,Custodian,Owner,Pledgee,participant1,participant2
# BOOTSTRAP-DONE まで 16 秒（計測は記録用のスクリプトによる）
```
（全文: logs/ch26/10-daemon-restart-after-restore.txt）

### 復元後の ACS

バックアップ後に行った差し入れ（ロック済み Asset）が participant1 に戻っている。sequencer から取り直した。

```text
# cwd: book2-sample/ch26/collateral-app
$ echo "# バックアップは ledger-end 40（依頼が残っている時点）。その後 43 まで進めてから participant1 だけを戻した"
api/counts.sh
source api/env.sh; api/acs.sh $P1 $OWNER
# バックアップは ledger-end 40（依頼が残っている時点）。その後 43 まで進めてから participant1 だけを戻した
participant1 ledger-end=53
   2   Collateral.Asset:Asset
participant2 ledger-end=47
   1   Collateral.Agent:CollateralAgent
   1   Collateral.Asset:Asset
ledger-end: 53
Collateral.Asset:Asset 0001afa298ef0fd1bd7f… {"instrumentId":"JGB-5Y","amount":"50.0000000000"}
Collateral.Asset:Asset 00f2b4bd7294b87fceaa… {"instrumentId":"JGB-10Y","amount":"100.0000000000","lock":{"pledgee":"Pledgee::12202a140acbb8a2835d4a7d9e0bac48f8e9e4f963d3ea5d274278a7eeb45d787668","pledgeId":"PLEDGE-001"}}
[exit 0]
```
（全文: logs/ch26/11-acs-after-restore.txt）

### 復元後の起動ログ（抜粋）

```text
# cwd: book2-sample/ch26/collateral-app
$ L=<scratchpad>/b2s/canton-daemon.log
n=$(grep -n "Starting Canton version" $L | tail -1 | cut -d: -f1)
echo "# 復元後の起動以降の WARN/ERROR の件数"; tail -n +$n $L | grep -c -E " (WARN|ERROR) "
echo "# participant1 の再処理に関する行"; tail -n +$n $L | grep -E "participant=participant1" | grep -E "Replaying|initial record time|recoverable indexing" | sed -E "s/ tid:[0-9a-f]+//" | cut -c1-260
# 復元後の起動以降の WARN/ERROR の件数
0
# participant1 の再処理に関する行
2026-12-12 18:21:53,640 [canton-env-ec-79] INFO  c.d.c.p.l.a.LedgerApiIndexer$:participant=participant1 - Ledger API Indexer started, initializing recoverable indexing.
2026-12-12 18:21:55,823 [canton-env-ec-40] INFO  c.d.c.p.p.ParticipantTopologyTerminateProcessing:participant=participant1/psid=local::1220f266dc72::38-0 - Fetching effective state changes after initial record time 2026-12-12T09:20:43.202835Z at synchronizer-s
2026-12-12 18:21:55,939 [canton-env-ec-76] INFO  c.d.c.p.s.ConnectedSynchronizer$EventProcessingMonitor:participant=participant1/psid=local::1220f266dc72::38-0 - Replaying requests 5 up to clean request index 4
2026-12-12 18:21:55,939 [canton-env-ec-76] INFO  c.d.c.p.s.ConnectedSynchronizer$EventProcessingMonitor:participant=participant1/psid=local::1220f266dc72::38-0 - Replaying or processing locally stored events with sequencer counters 33 to 32
[exit 0]
```
（全文: logs/ch26/12-restart-log-excerpt.txt）

### 冗長化：replication.enabled = true

26.1 の daemon を動かしたまま起動し、DbLockedConnectionPool の初期ヘルスチェックが1分でタイムアウトして起動しなかった。理由は次の記録（PostgreSQL の接続数の上限）。

```text
$ (cat node/ha-check.sc; echo exit) | canton -c node/ha-participant.conf --no-tty --log-file-name=<scratchpad>/b2s/ha.log 2>&1 | sed -e 's/\x1b\[[0-9;]*m//g' | cut -c1-300
2026-12-12 18:23:45,472 [canton-env-ec-36] WARN  c.d.c.r.DbLockedConnectionPool:participant=participant3 tid:682d14132937586312cfdf1e4c751f24 - Task initial health check did not complete within 1 minute. Stack traces:
2026-12-12 18:23:45,473 [canton-env-ec-36] ERROR c.d.c.e.CantonNodeBootstrapImpl$CheckDbMigrations:participant=participant3 - .start() failed with exception!
2026-12-12 18:23:45,477 [canton-env-ec-36] ERROR c.d.c.p.ParticipantNodeBootstrapFactoryImpl$$anon$1:participant=participant3 - Fatal error occurred, crashing the node to recover from invalid state: startup of node participant3 failed
    app//com.digitalasset.canton.error.FatalError$.exitOnFatalError(FatalError.scala:21)
    app//com.digitalasset.canton.error.FatalError$.exitOnFatalError(FatalError.scala:48)
2026-12-12 18:23:45,472 [canton-env-ec-36] WARN  c.d.c.r.DbLockedConnectionPool:participant=participant3 tid:682d14132937586312cfdf1e4c751f24 - Task initial health check did not complete within 1 minute. Stack traces:
2026-12-12 18:23:45,473 [canton-env-ec-36] ERROR c.d.c.e.CantonNodeBootstrapImpl$CheckDbMigrations:participant=participant3 - .start() failed with exception!
2026-12-12 18:23:45,477 [canton-env-ec-36] ERROR c.d.c.p.ParticipantNodeBootstrapFactoryImpl$$anon$1:participant=participant3 - Fatal error occurred, crashing the node to recover from invalid state: startup of node participant3 failed
[exit 0]
```
（差分のあとは `(^\$| WARN | ERROR |exit)` に合う行だけを抜いたもの。全文: logs/ch26/13-ha-replication.txt）

### 冗長化の失敗の理由（Canton ログ全文からの抜き出し）

too many clients already。複製そのものは確かめていない。

```text
# 13-ha-replication.txt の実行（2026-12-12 18:22〜18:23）の Canton ログ全文（<scratchpad>/b2s/ha.log）から、DB 接続の結果の行を抜き出した
$ grep -E 'flyway_schema_history|Applied 31 migrations|connId=pool-wait - The operation' ha.log | cut -c1-330 | head -4
2026-12-12 18:22:44,666 [canton-env-ec-36] INFO  o.f.c.i.s.JdbcTableSchemaHistory - Schema history table "public"."flyway_schema_history" does not exist yet
2026-12-12 18:22:44,696 [canton-env-ec-36] INFO  o.f.c.i.s.JdbcTableSchemaHistory - Schema history table "public"."flyway_schema_history" does not exist yet
2026-12-12 18:22:44,704 [canton-env-ec-36] INFO  o.f.c.i.s.JdbcTableSchemaHistory - Creating Schema History table "public"."flyway_schema_history" ...
2026-12-12 18:22:45,159 [canton-env-ec-36] INFO  c.d.c.r.DbMigrations:participant=participant3 - Applied 31 migrations successfully
$ grep -o 'Result: Outcome(Left(Failed to create connection: [^)]*' ha.log | sort | uniq -c
  14 Result: Outcome(Left(Failed to create connection: org.postgresql.util.PSQLException: FATAL: sorry, too many clients already
# 読み方: b2_ha_participant は存在し（スキーマ移行 31 件が成功）、その後の接続が PostgreSQL の接続数の上限（too many clients already）で失敗した。26.1 の4ノードの daemon が同じ PostgreSQL に接続したまま participant3 を起動していた
```
（全文: logs/ch26/note-ha-root-cause.txt）

### （参考 2026-12-13）macOS の PostgreSQL 14 での試行

本文には使わない。

```text
# 2026-12-13 参考：Docker を使わず、Homebrew の PostgreSQL 14.18（macOS、127.0.0.1:55432、利用者 pqs）で 26.7 を試した記録。本文には使わない
# 1) b2_ha_participant を作らずに起動
FATAL: database "b2_ha_participant" does not exist
# 2) create database b2_ha_participant の後に起動（240 秒待っても起動が終わらず、プロセスを止めた）
ERROR: invalid value for parameter "client_connection_check_interval": 5000
client_connection_check_interval must be set to 0 on platforms that lack POLLRDHUP.
接続の失敗の回数: 43
# 読み方: replication を有効にした participant の接続は client_connection_check_interval を設定する。macOS の PostgreSQL はこの設定を受け付けないため、この環境では複製の確認はできない
```
（全文: logs/ch26/note-ha-localpg-macos.txt）

### 停止と片付け

```text
$ kill <canton daemon の pid>
# 停止まで 2 秒
# 停止した
```
（全文: logs/ch26/14-daemon-stop.txt）

### コンテナの片付け

```text
# cwd: book2-sample/ch26/collateral-app
$ docker ps -a --filter name=^b2run- --format "{{.Names}} {{.Status}}"
docker stop b2run-pqs-pg && docker rm b2run-pqs-pg
docker ps -a --filter name=^b2run- --format "{{.Names}} {{.Status}}"; echo "# b2run- で始まるコンテナは残っていない"
b2run-pqs-pg Up 35 minutes
b2run-pqs-pg
b2run-pqs-pg
# b2run- で始まるコンテナは残っていない
[exit 0]
$ docker volume rm 7235c720ca15…   # b2run-pqs-pg の作成時刻（2026-12-12T08:53:26Z）と一致する匿名ボリュームだけを消す
7235c720ca15
[exit 0]
```
（全文: logs/ch26/15-cleanup-container.txt）

## 未実行の項目と本書で収録しない項目

- `dpm studio`（VS Code の起動）：画面操作が要るため流していない
- LocalNet（Docker Compose の Splice 一式）：本書では収録しない。第23・24章のトークン標準は自前のトークンで、IDE 台帳と第15章の2台のノードの上で通した。Amulet を現金側にした DvP、ウォレット、registry のオフレジャー API は本文で扱わず、付録C C.2 から公式の LocalNet の手順へ誘導する
- 第26章の冗長化（participant の複製）：OSS 版の Canton 3.8.1 では起動しなかった（上記ログ）
- 補足：第14章の forA_ の import 漏れは、variants/ch14/missing-forA-import で再現して記録した（上記ログ）
