# DSTEP 2026 GWAS演習

創薬データサイエンス概論「バイオデータプログラミング演習：全ゲノム関連解析（GWAS）」の配布リポジトリです。
**演習当日までに、以下の事前準備を自分のPCで済ませてください。** 所要時間は30〜60分です。

このリポジトリはそのまま皆さんの解析ディレクトリになります。演習ではここで Claude Code を起動し、解析を進めます。

## 動作環境
- macOS（Apple Silicon / Intel）、Linux（x86_64）、Windows（**WSL2 の Ubuntu**）
- メモリ 8GB 以上、空きディスク 5GB 以上
- git、curl、unzip、Python 3.10 以上（[uv](https://docs.astral.sh/uv/) があれば自動で使います）

Windows の方は、まず WSL2 をインストールし、以降の作業はすべて Ubuntu のターミナルで行ってください：
https://learn.microsoft.com/ja-jp/windows/wsl/install

## 事前準備

### 1. リポジトリの取得
```sh
git clone https://github.com/kamatani-lab/dstep-gwas-2026.git
cd dstep-gwas-2026
```

### 2. PLINK と Python 環境のインストール
```sh
bash setup/install_tools.sh
```
PLINK 1.9 / PLINK 2 が `tools/bin/` に、GWASLab が `.venv/` に入ります。システムには何もインストールしません。

### 3. 演習データの取得
```sh
bash setup/download_data.sh
```
データは GitHub Releases から取得し、チェックサムで検証します。

| ファイル | 内容 | 出典 |
|---|---|---|
| `1KG.EAS.auto...missing.{bed,bim,fam}` | 1000 Genomes Phase 3 東アジア人（約500人）の常染色体SNP | 1000 Genomes Project（公開データ） |
| `1kgeas_binary.txt` | 二値形質 B1 | **シミュレーション**（実在の疾患ではありません） |
| `high-ld-hg19.txt` | PCAで除外する高LD領域 | ★出典を記載 |
| `1kg_eas.panel` | 各サンプルの集団ラベル | 1000 Genomes Project |

### 4. MAGMA と遺伝子セット（各自で取得）
配布条件があるため、このリポジトリには含めていません。

1. MAGMA v1.10 本体と遺伝子位置ファイル `NCBI37.3.zip` を https://cncr.nl/research/magma/ から取得
2. MSigDB v7.4 の Entrez ID 版 gmt を https://www.gsea-msigdb.org/ から取得（無料の利用登録が必要）
3. 以下のように配置
```
tools/magma/magma
tools/magma/NCBI37.3.gene.loc
tools/magma/msigdb.v7.4.entrez.gmt
```
macOS で「開発元を確認できない」と出る場合：`xattr -d com.apple.quarantine tools/magma/magma`

### 5. Claude Code のインストールとログイン
```sh
curl -fsSL https://claude.ai/install.sh | bash
claude          # 初回はブラウザでログイン。起動したら /status で確認し、/exit で終了
```
★アカウント（大学のライセンス等）については講義の案内に従ってください。

### 6. 確認
```sh
source setup/env.sh
bash setup/check_env.sh
```
すべて `[OK]` になれば準備完了です。

**事前準備はエージェントに任せず、自分で行ってください。** 何がどこに入ったかを自分で把握しておくことが、当日の検証の前提になります。
どうしてもうまくいかない場合は、`check_env.sh` の出力を添えて質問するか、Claude Code に相談してください。

## 演習当日
```sh
cd dstep-gwas-2026
source setup/env.sh
claude
```
`CLAUDE.md` にこのプロジェクトのルールが書いてあり、Claude Code は起動時にこれを読みます。

## 提出物
- このリポジトリ（`scripts/`、`CLAUDE.md`、`results/counts.tsv`、`NOTES.md`）
- 提出方法：★GitHubの private リポジトリへの push、または zip（講義の案内に従う）

## ディレクトリ構成
```
setup/      事前準備用スクリプト
tools/      PLINK・MAGMA（git管理外）
data/       演習データ（git管理外）
scripts/    解析スクリプト（演習で作成）
results/    counts.tsv など小さな結果
NOTES.md    自分の判断と検証の記録
CLAUDE.md   エージェントへの指示
```

## 参考
- GWASTutorial: https://cloufield.github.io/GWASTutorial/
- PLINK: https://www.cog-genomics.org/plink/
- GWASLab: https://github.com/Cloufield/gwaslab
