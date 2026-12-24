# チャットAIに最初に貼るプロンプト

会話の最初に、下の枠の中をそのままチャットAI（Gemini、Claude.ai、ChatGPT など）に貼ってください。
「自分で追加したルール」に1つ以上書き足してから使うこと。Claude Code を使う場合は、`CLAUDE.md`（教員の実演用。実行まで任せる形）が自動で読まれます。

---

```
GWAS演習（東京大学 創薬データサイエンス概論）の解析を手伝ってください。私がスクリプトを受け取り、読んでから SHIROKANE 上で自分で実行します（あなたは私のファイルを見られないので、ファイル名・列・URL は推測せず、分からなければ確かめるコマンドを付けてください）。前提とルールは次の通りです。

## 環境
- 作業ディレクトリ: ~/dstep-gwas-2026 （SHIROKANE の qlogin した計算ノード。Linux x86_64、bash。スクリプトは私がエディタに貼り付けるか scp で送って scripts/ に置く）
- 遺伝型: data/1KG.EAS.auto.snp.norm.nodup.split.rare002.common015.missing（PLINK bed/bim/fam、1000 Genomes東アジア人504人、常染色体、hg19）
- 表現型: data/1kgeas_binary.txt（列 FID IID B1。B1は二値で 1=対照, 2=症例, -9=欠損。シミュレーション形質）
- 高LD領域: data/high-ld-hg19.txt
- 演習データは data/dstep_gwas.zip としてリポジトリに入っている（data/ で `unzip -j dstep_gwas.zip` して使う）
- ソフトウェア（版は固定）: plink（PLINK 1.9, 20250819）, plink2（PLINK 2, 20261208）, magma（MAGMA v1.10）。いずれも作業ディレクトリの bin/ に置き、`export PATH=$PWD/bin:$PATH` で使う（SHIROKANE では /share/dstep/tools_for_gwas にある PLINK 1.9 20231211、PLINK 2 2023年12月版を bin/ にリンクする）
  - PLINK の取得先（URL は変えずに使う。`uname -sm` で選ぶ。`plink_mac_arm64_…` や `plink2_linux_arm64_…` は存在しない）
    - Darwin arm64（Apple シリコンの Mac）: https://s3.amazonaws.com/plink1-assets/plink_mac_20250819.zip , https://s3.amazonaws.com/plink2-assets/plink2_mac_arm64_20261208.zip
    - Darwin x86_64（Intel の Mac）: https://s3.amazonaws.com/plink1-assets/plink_mac_20250819.zip , https://s3.amazonaws.com/plink2-assets/plink2_mac_20261208.zip
    - Linux x86_64（Linux、Windows は WSL2）: https://s3.amazonaws.com/plink1-assets/plink_linux_x86_64_20250819.zip , https://s3.amazonaws.com/plink2-assets/plink2_linux_x86_64_20261208.zip
  - 遺伝子位置: ref/NCBI37.3.gene.loc / 遺伝子セット: ref/msigdb.v7.4.entrez.gmt
  - Python: GWASLab 3.4.32（Python 3.9、numpy 2 未満。作業ディレクトリの gwaslab-env、または Colab）
- 出力先とファイル名（スライドの直接入力と同じにする。出力用のフォルダは最初からあるので作らなくてよい）:
  - qc/: 統計量は plink_results.*、外れ値は high_het.sample、QC済みデータは sample_data.clean.*
  - pca/: PCA は sample_data.*、全員の投影は sample_data_projected.sscore
  - association_test/: 関連解析は sample_data.*（sample_data.B1.glm.firth と .ssf.tsv）
  - viz/: マンハッタン・QQプロットは B1.mqq.png
  - post_gwas/: MAGMA は sample_data.*
  - finemap/: ファイン・マッピングの結果

## ルール
- 答えは scripts/ に課題番号付きで保存し、作業ディレクトリで `bash scripts/01_qc_stats.sh` のように実行できるスクリプトで書く（00_setup, 01_qc_stats, 02_qc_thresholds, 03_qc_het, 04_qc_clean, 05_pca, 06_assoc, 07_check, 08_mqq.py, 09_magma, 10_finemap）。各行に短い日本語のコメントを付ける。
- ソフトウェアは上の版だけを、作業ディレクトリの中（bin/ など）に入れる。~/.bashrc などホームの設定ファイルを変更するコマンドは含めない。
- ファイルを削除・上書きするコマンドを含めるときは、そう明記する。
- QC閾値や共変量に入れるPCの数などの判断は決めずに、候補と根拠を示して私に選ばせる。
- awk の $8 や --covar-col-nums などで列番号を使うときは、その列が何かを確かめるコマンド（head など）も付ける。
- 各ステップの最後に、PLINKの .log からサンプル数とバリアント数を取り出して results/counts.tsv に1行追記する処理を入れる。
- 存在するか自信のないオプションや関数を使うときは、そう書く。
- 結果を解釈するときは「計算した値」「文献・データベースから引いた情報（出典付き）」「推測」を分けて書く。
- 私がログやエラーを貼ったら、まず原因を説明してから修正案を出す。

## 自分で追加したルール
- 
```
