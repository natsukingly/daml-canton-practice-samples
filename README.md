# daml-canton-practice-samples

技術書『[Canton Network の教科書 2 Daml 金融アプリケーション開発](https://zenn.dev/natsuking/books/daml-canton-practice)』のサンプルコードです。本書で1つずつ育てる担保管理アプリについて、各章の終了時点のコードと、実機で動かしたときの記録を収めています。

> **教育用の教材であり、プロダクトではありません。** 台帳上の国債や JPY などは教材用の識別子です。本番利用、実資産の取り扱い、法的・会計的な効力を想定していません。

## 動作を確認したバージョン

macOS（Apple Silicon）で、2026年12月に次の環境で実行・記録しました。他の OS での実行は未検証です。

| ツール | バージョン |
| --- | --- |
| Daml SDK | 3.8.0（`dpm install 3.8.0`。同梱の damlc・Daml Script は 3.8.1） |
| Canton（第15章以降のノード） | 3.8.1（オープンソース版のタールボール） |
| JDK | 21（Temurin 21.0.13.1）。第2〜14章は JDK 17 でも動作 |
| PQS（第22章） | 3.8.0 |
| Maven（第19章以降） | 3.9.16 |
| Node.js（第20章以降） | 22.23.5 |

詳しい版と入手先は本書の付録Aにあります。

## 章とディレクトリの対応

各章の終了時点のコードは `chNN/collateral-app/` にあります。本文の `~/canton-book2/collateral-app` が、その章を終えたときに `chNN/collateral-app` と同じ内容になります。第1章はコードがありません。

| 章 | ディレクトリ | この章で足すもの |
| --- | --- | --- |
| 2 開発環境とプロジェクト作成 | `ch02/` | `dpm new` のひな形 |
| 3 テンプレートとコントラクト | `ch03/` | `main/daml/Collateral/Asset.daml`、最初のテスト |
| 4 signatory と認可 | `ch04/` | Asset の signatory を2者に |
| 5 choice と状態遷移 | `ch05/` | Split・Merge・Valuate |
| 6 observer と可視性 | `ch06/` | lock と observer、Pledge・Release |
| 7 提案・承諾パターン | `ch07/` | `Collateral/Pledge.daml`（差し入れと引き出しの依頼） |
| 8 権限の委任 | `ch08/` | `Collateral/Agent.daml`（代行者の委任状） |
| 9 contract key と一意性 | `ch09/` | `keys/` パッケージ |
| 10 divulgence と明示的開示 | `ch10/` | `Test/DisclosureTest.daml` |
| 11 Daml Script によるテスト | `ch11/` | `Test/Fixtures.daml` |
| 12 失敗ケースの固定 | `ch12/` | `Test/FailureTest.daml` |
| 13 カバレッジ | `ch13/` | テストの追加 |
| 14 初期データ投入 | `ch14/` | `test/daml/Init.daml`、`init-input.json` |
| 15 canton.conf とノード起動 | `ch15/` | `node/canton.conf`、`startup.canton`、`bootstrap.canton` |
| 16 Canton Console と DAR 配布 | `ch16/` | `node/remote.conf`、`dars.sc` |
| 17 party のホストと Synchronizer 接続 | `ch17/` | `node/parties.sc` ほか、`test/daml/NodeInit.daml` |
| 18 JSON Ledger API | `ch18/` | `api/*.sh`（curl と jq） |
| 19 gRPC Ledger API と Java コード生成 | `ch19/` | `clients/java` |
| 20 TypeScript クライアント | `ch20/` | `clients/ts` |
| 21 イベント購読 | `ch21/` | `Subscriber.java`、`History.java` |
| 22 PQS による照会 | `ch22/` | `pqs/`（起動スクリプトと SQL） |
| 23 CIP-0056 の保有と転送 | `ch23/` | `token/` パッケージ |
| 24 Allocation による DvP | `ch24/` | `token/daml/Token/Dvp.daml`、`test/daml/NodeDvp.daml` |
| 25 パッケージのアップグレード | `ch25/` | `main-v2/`（0.0.2） |
| 26 バックアップ・冗長化・監視 | `ch26/` | `node/canton-pg.conf`、`backup.sh`、`ops.sc` ほか |

ほかのファイルは次のとおりです。

| 場所 | 内容 |
| --- | --- |
| `variants/chNN/<名前>/` | 本文で示す失敗例。その章の `collateral-app/` に上書きするファイルだけを置いています |
| `logs/chNN/` | 各章のコマンドの出力と終了コード（実機の記録） |
| `RUNLOG.md` | `logs/` を章ごとにまとめた実行記録 |
| `DESIGN.md` | アプリの題材、章ごとの追加内容、ビルド時と実行時の失敗の一覧、アップグレードと運用の実測 |
| `tools/` | `bt.sh`（ビルドしてからテスト）、`variant.sh`（失敗例を一時ディレクトリで流す）、`upgrade-steps.sh`（第25章の失敗例用） |

## 使い方

### ビルドとテスト（第2〜14章）

章のディレクトリの `collateral-app/` でビルドし、`test/` でテストします。

```bash
cd ch14/collateral-app
dpm build
cd test && dpm test
```

### 第23章以降の token-dars

第23章以降は、Splice 0.11.0 の配布物から取り出した CIP-0056 の API の DAR を `collateral-app/token-dars/` に置いてからビルドします。このリポジトリには同梱していません。取得の手順は本書の第23章にあります。

```bash
curl -fsSLO https://github.com/digital-asset/decentralized-canton-sync/releases/download/v0.11.0/0.11.0_splice-node.tar.gz
tar -xzf 0.11.0_splice-node.tar.gz splice-node/dars/splice-api-token-holding-v1-1.0.0.dar splice-node/dars/splice-api-token-metadata-v1-1.0.0.dar splice-node/dars/splice-api-token-allocation-v1-1.0.0.dar
mkdir -p ch26/collateral-app/token-dars
cp splice-node/dars/splice-api-token-*-v1-1.0.0.dar ch26/collateral-app/token-dars/
```

### Java と TypeScript のクライアント（第19章以降）

`dpm codegen-java` と `dpm codegen-js` の生成コードは含めていません。`collateral-app/` で `dpm build` のあとに生成してからビルドします。

```bash
cd ch26/collateral-app
dpm codegen-java main/.daml/dist/collateral-app-main-0.0.1.dar=com.example -o clients/java/src/main/java
(cd clients/java && mvn -B -q compile)

dpm codegen-js main/.daml/dist/collateral-app-main-0.0.1.dar -o clients/ts/daml.js
(cd clients/ts && npm install --no-audit --no-fund && npx tsc)
```

ノードの起動、API の呼び出し、PQS などの手順は、本書の各章に従ってください。

### 失敗例を流す

`variants/` の失敗例は、`tools/variant.sh` でその章のコードを一時ディレクトリに複製し、上書きしてから流せます。リポジトリのルートで実行します。出力は `logs/chNN/variant-<名前>.txt` に上書きで保存されます。

```bash
tools/variant.sh ch04 submit-custodian-only . "$PWD/tools/bt.sh"
```

## 記録について

`logs/` と `RUNLOG.md` は実行時の出力そのままです。公開にあたり、手元の絶対パスだけを `<book2-sample>`（このリポジトリのルート）、`<book2-env>`（Canton・JDK・Maven を置いたフォルダ。本文の `~/canton-book2` に当たる）、`<scratchpad>`（一時フォルダ）、`~`（ホームディレクトリ）に置き換えています。party の接尾辞とパッケージ ID は実行のたびに変わるので、手元の値とは一致しません。

`pqs/` と `node/canton-pg.conf` にある PostgreSQL の利用者とパスワード（`pqs`）は、127.0.0.1 だけで受ける手元確認用のコンテナのものです。

## ライセンス

[MIT License](LICENSE)。Daml SDK、Canton、Splice、PQS などの第三者ソフトウェアは同梱していません。各自で取得し、それぞれのライセンスに従ってください。
