# DSTEP 2026 GWAS演習

創薬データサイエンス概論「バイオデータプログラミング演習：全ゲノム関連解析（GWAS）」の配布物です。
データとソフトウェアは **GitHub（このリポジトリと Releases）** と **SHIROKANE（`/share/dstep/{data,tools}_for_gwas`）** の両方にあります。どちらから始めても、同じディレクトリ構成 `~/dstep-gwas-2026` になります。

## 演習の進め方
各課題は、次のどちらの方法で進めてもかまいません。どちらの場合も、**結果を自分の手で確かめる**ことが課題です。
- **AIと進める**：チャットAI（Claude.ai、ChatGPT など）と対話して解析スクリプトを書かせ、**読んでから自分で実行**します。会話の最初に [`PROMPT.md`](PROMPT.md) の内容を貼ってください。手元のPCで Claude Code を使える人は使ってもかまいません（SHIROKANE上ではAIエージェントを動かさないこと）。
- **直接入力する**：スライドの各課題の次にある「直接入力」のコマンドを打ちます（昨年と同じ形。昨年のコマンドの誤りは直してあります）。

教員は同じ課題を Claude Code で実演します。

## 事前準備

### A. SHIROKANE で行う場合（基本）
データとソフトウェアは共有ディレクトリ `/share/dstep/{data,tools}_for_gwas` にあります。**SHIROKANE上ではAIエージェント（Claude Code など）を動かさないでください。**
```sh
qlogin -l s_vmem=8G                                         # 計算ノードへ（ログインノードで計算しない）
git clone https://github.com/kamatani-lab/dstep-gwas-2026.git ~/dstep-gwas-2026
cd ~/dstep-gwas-2026
bash setup/download_data.sh /share/dstep/data_for_gwas      # データをコピーしてチェックサムで確認
bash setup/link_tools.sh   /share/dstep/tools_for_gwas      # PLINK・MAGMA を bin/ に、参照ファイルを ref/ にリンク
source setup/env.sh                                         # PATHの設定（ログインのたびに必要）
bash setup/check_env.sh                                     # 「すべてOKです。」なら課題1〜7を始められる
bash setup/install_tools.sh                                 # 課題8（GWASLab）を手元で行う人だけ。PLINKは取得しない
```
SHIROKANE の PLINK は2023年12月の版です。スライドのコマンドで同じ結果になることを確かめてあるので、そのまま使ってください。
課題8の GWASLab は、`install_tools.sh` で作業ディレクトリ内に Python 3.10 ごと入れます（約700MB、インターネット接続が必要）。うまくいかない場合は、スライドにある Colab 版を使ってください。

### B. 自分のPCで行う場合
- 対応：macOS（Apple Silicon / Intel）、Linux（x86_64）、Windows は **WSL2 の Ubuntu**（https://learn.microsoft.com/ja-jp/windows/wsl/install ）
- 必要なもの：git、curl、unzip、メモリ 8GB 以上、空きディスク 5GB 以上（Python は `install_tools.sh` が作業ディレクトリ内に用意する）
```sh
git clone https://github.com/kamatani-lab/dstep-gwas-2026.git ~/dstep-gwas-2026
cd ~/dstep-gwas-2026
bash setup/install_tools.sh                    # PLINK 1.9 / 2 を bin/ に、GWASLab を .venv に
bash setup/download_data.sh                    # 演習データを GitHub Releases から data/ に（チェックサムで確認）
source setup/env.sh
bash setup/check_env.sh
```
MAGMA は配布条件があるため、PCの場合は各自で取得してください。
1. MAGMA v1.10 本体と `NCBI37.3.zip` を https://cncr.nl/research/magma/ から取得
2. MSigDB v7.4 の Entrez 版 gmt を https://www.gsea-msigdb.org/ から取得（無料の利用登録が必要）
3. 本体を `bin/magma`、参照ファイルを `ref/NCBI37.3.gene.loc` と `ref/msigdb.v7.4.entrez.gmt` に置く（`chmod +x bin/magma`）
（macOS で「開発元を確認できない」と出たら `xattr -d com.apple.quarantine bin/magma`）

PLINK を自分でダウンロードした場合も、`bin/plink`、`bin/plink2` に置けば `check_env.sh` が認識します（`install_tools.sh` はダウンロードを省きます）。

### check_env.sh の表示
- `[OK]` 揃っている。PLINK 1.9 系・PLINK 2 系であれば、日付やOSが違っても OK（版は表示するだけ）
- `[!!]` 別のものが入っている（例：`bin/plink` が PLINK 2）、または GWASLab の版が 3.4.32 でない。表示を見て確かめる
- `[--]` 後の課題で使うもの、または使わない人もいるもの（今は進んでよい）
- `[NG]` ないと始められないもの（PLINK とデータ）。表示された対処をしてからもう一度実行する

### ホームディレクトリを汚さない
`setup/` のスクリプトは、作業ディレクトリ `~/dstep-gwas-2026` の外には何も書きません。`~/.bashrc` などの設定も変えません。
- `source setup/env.sh` の設定（PATH と、uv・pip・matplotlib のキャッシュの置き場所）は、その端末を閉じると消えます
- ダウンロードとキャッシュは `.cache/`（約100MB、消してよい）、Python 本体は `.python/`、GWASLab は `.venv/` に入ります
- 演習が終わったら、`~/dstep-gwas-2026` ごと削除すれば元通りです（必要な結果は先に取り出しておく）

**事前準備はAIに頼らず自分で行ってください。** 何がどこに入ったかを自分で把握しておくことが、当日の検証の前提になります。

## データ
| ファイル | 内容 | 出典 |
|---|---|---|
| `data/1KG.EAS.auto...missing.{bed,bim,fam}` | 1000 Genomes Phase 3 東アジア人 504人、常染色体 1,235,116 SNP（hg19） | 1000 Genomes Project（公開データ） |
| `data/1kgeas_binary.txt` | 二値形質 B1（1=対照 252人, 2=症例 250人, -9=欠損 2人） | **シミュレーション**（実在の疾患ではありません） |
| `data/high-ld-hg19.txt` | PCAで除外する高LD領域（24領域） | ★出典を記載 |

## ソフトウェア（版は固定）
PLINK 1.9（20250819）、PLINK 2（20261208）、MAGMA v1.10、GWASLab 3.4.32（Python 3.10）
SHIROKANE では PLINK 1.9（20231211）、PLINK 2（2023年12月）を使う。どちらでもスライドの結果は同じ

## ディレクトリ構成
```
PROMPT.md   チャットAIに最初に貼るプロンプト
CLAUDE.md   Claude Code 用の同じ内容
setup/      事前準備用スクリプト（make_bundle.sh は教員用）
bin/        PLINK・PLINK 2・MAGMA（実行ファイル）
ref/        MAGMA の参照ファイル（遺伝子位置・遺伝子セット）
data/       演習データ
scripts/    解析スクリプト（演習でAIと作り、自分で保存する）
results/    counts.tsv など小さな結果
NOTES.md    自分の判断と検証の記録（提出物）
```

## 提出物
`scripts/`、`PROMPT.md`（自分で追加したルールを含む）、`results/counts.tsv`、`NOTES.md`。★提出方法は講義の案内に従ってください。

## 参考
- GWASTutorial: https://cloufield.github.io/GWASTutorial/
- PLINK: https://www.cog-genomics.org/plink/
- GWASLab: https://github.com/Cloufield/gwaslab
