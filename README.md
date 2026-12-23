# DSTEP 2026 GWAS演習

創薬データサイエンス概論「バイオデータプログラミング演習：全ゲノム関連解析（GWAS）」の配布物です。
データとソフトウェアは **GitHub（このリポジトリ。データは `data/` に入っています）** と **SHIROKANE（`/share/dstep/{data,tools}_for_gwas`）** の両方にあります。どちらから始めても、同じディレクトリ構成 `~/dstep-gwas-2026` になります。

## 演習の進め方
各課題は、次のどちらの方法で進めてもかまいません。どちらの場合も、**結果を自分の手で確かめる**ことが課題です。
- **AIと進める**：チャットAI（Claude.ai、ChatGPT など）と対話して解析スクリプトを書かせ、**読んでから自分で実行**します。会話の最初に [`PROMPT.md`](PROMPT.md) の内容を貼ってください。手元のPCで Claude Code を使える人は使ってもかまいません。その場合もスクリプトを書かせるだけで、実行は自分でします（SHIROKANE上ではAIエージェントを動かさないこと）。
- **手で打って進める**：スライドの各課題の次にある「直接入力」のコマンドを1つずつ打ちます。どちらの進め方でも同じ結果になります。

教員は同じ課題を Claude Code で実演します。

## 事前準備
作業ディレクトリ `~/dstep-gwas-2026` を作り、その中にソフトウェアとデータを入れます。
```sh
qlogin -l s_vmem=8G      # SHIROKANE の場合：計算ノードへ（ログインノードで計算しない）
git clone https://github.com/kamatani-lab/dstep-gwas-2026.git ~/dstep-gwas-2026
cd ~/dstep-gwas-2026
```
ソフトウェアとデータの入れ方は、スライドの「課題0」にあります。
- **直接入力する人**：「課題0（直接入力）」のコマンドを1つずつ打ちます（SHIROKANE 用と PC 用があります）。
- **AIと進める人**：自分のPCで Claude Code を使う人は、準備のスクリプトをまとめて書かせられます（スライドの課題0の依頼例）。AIに実行させず、中身を読んでから自分で `bash scripts/00_setup.sh` を実行してください。SHIROKANE では AI エージェント（Claude Code など）を動かさず、課題0（直接入力）を手で打ちます。チャットAIに書かせたスクリプトを、読んでから自分で実行するのはかまいません。

どちらの場合も、置き場所は次のとおりです。`~/.bashrc` などホームの設定は変えません。演習が終わったら `~/dstep-gwas-2026` ごと消せば元に戻ります。
| 置き場所 | 中身 | SHIROKANE | 自分のPC |
|---|---|---|---|
| `bin/` | plink, plink2, magma | `/share/dstep/tools_for_gwas` からリンク（magma は zip から展開） | 公式サイトから取得 |
| `ref/` | NCBI37.3.gene.loc, msigdb.v7.4.entrez.gmt | 同上 | 各自で取得（下記） |
| `data/` | 演習データ | clone した `data/dstep_gwas.zip` を展開（`/share/dstep/data_for_gwas` にも同じものがある） | 同じ |
| `gwaslab-env/` | GWASLab 3.4.32（Python 3.9） | conda で作る（または Colab を使う） | 同じ |

`bin/` のコマンドを使うには、ログインのたびに作業ディレクトリで `export PATH=$PWD/bin:$PATH` を打ちます。

PC の場合、MAGMA は配布条件があるため各自で取得してください。
1. MAGMA v1.10 本体と `NCBI37.3.zip` を https://cncr.nl/research/magma/ から取得し、`bin/magma` と `ref/NCBI37.3.gene.loc` に置く
2. MSigDB v7.4 の Entrez 版 gmt を https://www.gsea-msigdb.org/ から取得し（無料の利用登録が必要）、`ref/` に置く
（macOS で「開発元を確認できない」と出たら `xattr -d com.apple.quarantine bin/magma`）

## データ
| ファイル | 内容 | 出典 |
|---|---|---|
| `data/1KG.EAS.auto...missing.{bed,bim,fam}` | 1000 Genomes Phase 3 東アジア人 504人、常染色体 1,235,116 SNP（hg19） | 1000 Genomes Project（公開データ） |
| `data/1kgeas_binary.txt` | 二値形質 B1（1=対照 252人, 2=症例 250人, -9=欠損 2人） | **シミュレーション**（実在の疾患ではありません） |
| `data/high-ld-hg19.txt` | PCAで除外する高LD領域（24領域） | ★出典を記載 |

## ソフトウェア（版は固定）
PLINK 1.9（20250819）、PLINK 2（20261208）、MAGMA v1.10、GWASLab 3.4.32（Python 3.9、numpy 2 未満）
SHIROKANE では PLINK 1.9（20231211）、PLINK 2（2023年12月版）を使う。どちらでもスライドの結果は同じ

## ディレクトリ構成
```
PROMPT.md   チャットAIに最初に貼るプロンプト
CLAUDE.md   Claude Code 用の同じ内容
bin/        PLINK・PLINK 2・MAGMA（課題0で自分で入れる）
ref/        MAGMA の参照ファイル（課題0で自分で入れる）
data/       演習データ（dstep_gwas.zip と high-ld-hg19.txt が入っている。課題0で zip を展開する）
scripts/    解析スクリプト（課題番号付き。01_qc_stats.sh など。AIと作り、読んでから実行する）
qc/  pca/  association_test/  viz/  post_gwas/  finemap/
            各課題の出力（空のフォルダが入っている。中身はgitで管理しない）
results/    counts.tsv など小さな結果
NOTES.md    自分の判断と検証の記録（提出物）
```

## 提出物
`scripts/`、`PROMPT.md`（自分で追加したルールを含む）、`results/counts.tsv`、`NOTES.md`。★提出方法は講義の案内に従ってください。

## 参考
- GWASTutorial: https://cloufield.github.io/GWASTutorial/
- PLINK: https://www.cog-genomics.org/plink/
- GWASLab: https://github.com/Cloufield/gwaslab
