# GWAS演習（DSTEP 2026）

創薬データサイエンス概論・バイオデータプログラミング演習のGWAS解析用リポジトリ。
QC → PCA → 関連解析 → 可視化 → MAGMA →（発展）ファイン・マッピング を行う。
このファイルは、**自分のPC（ローカル）で動かすエージェント**用。教員が演習で Claude Code に実行まで任せて実演するためのもの（学生が自分のPCで使ってもよい）。Claude Code は SHIROKANE では動かさない。
（チャットAIで SHIROKANE 用のスクリプトを書かせる学生向けには PROMPT.md がある。データ、出力先とファイル名、スクリプト名、閾値などの判断の扱いは共通なので、そこを変えたら PROMPT.md も直す。実行場所と取得先 URL は別。）
このファイルの「ユーザー」は、Claude Code を使っている人間のこと。

## データ
- 遺伝型: data/1KG.EAS.auto.snp.norm.nodup.split.rare002.common015.missing（PLINK bed形式、1000 Genomes東アジア人、常染色体）
- 表現型: data/1kgeas_binary.txt（列 FID IID B1。B1は 1=対照, 2=症例, -9=欠損。**シミュレーション形質**であり実在の疾患ではない）
- 高LD領域: data/high-ld-hg19.txt
- ゲノム座標は hg19 (GRCh37)

## ソフトウェア（版は固定）
- bin/plink（PLINK 1.9, 20250819）, bin/plink2（PLINK 2, 20261208）。OS に合うものを次の URL から取得する
  - PLINK の取得先（URL は変えずに使う。`uname -sm` で選ぶ。`plink_mac_arm64_…` や `plink2_linux_arm64_…` は存在しない）
    - Darwin arm64（Apple シリコンの Mac）: https://s3.amazonaws.com/plink1-assets/plink_mac_20250819.zip , https://s3.amazonaws.com/plink2-assets/plink2_mac_arm64_20261208.zip
    - Darwin x86_64（Intel の Mac）: https://s3.amazonaws.com/plink1-assets/plink_mac_20250819.zip , https://s3.amazonaws.com/plink2-assets/plink2_mac_20261208.zip
    - Linux x86_64（Linux、Windows は WSL2）: https://s3.amazonaws.com/plink1-assets/plink_linux_x86_64_20250819.zip , https://s3.amazonaws.com/plink2-assets/plink2_linux_x86_64_20261208.zip
- bin/magma（MAGMA v1.10）, 遺伝子位置 ref/NCBI37.3.gene.loc, 遺伝子セット ref/msigdb.v7.4.entrez.gmt
- Python: gwaslab-env（conda、Python 3.9、GWASLab 3.4.32、numpy 2 未満）
- ソフトウェアは上の版だけを、このディレクトリの中（bin/, ref/, gwaslab-env/）に入れる。ほかのソフトウェアが必要ならユーザーに聞く。
- 実行ファイルは bin/ に置き、`export PATH=$PWD/bin:$PATH` で使う。
- 演習データ（data/dstep_gwas.zip と data/high-ld-hg19.txt）はリポジトリに入っている。zip を data/ に展開して使う（チェックサムは data/SHA256SUMS）。MAGMA と MSigDB は配布条件と登録があるので、ユーザーが自分で取得して置く。

## ルール
- 作業はこのリポジトリの中だけで行う。ホームディレクトリの設定ファイル（~/.bashrc 等）は変更しない。
- コマンドは、まず scripts/ 以下に課題番号付きのスクリプトとして保存し、それから作業ディレクトリで `bash scripts/01_qc_stats.sh` のように実行する（00_setup, 01_qc_stats, 02_qc_thresholds, 03_qc_het, 04_qc_clean, 05_pca, 06_assoc, 07_check, 08_mqq.py, 09_magma, 10_finemap）。保存しないコマンドを直接打って解析を進めない。
- 実行は Claude がしてよい。実行したら、ログ（PLINK の .log）を読み、人数・SNP数・警告と、出力ファイルの行数を確かめて報告する。
- コマンドを打つたびに新しいシェルになるので、PATH は引き継がれない。スクリプトの先頭に `cd "$(dirname "$0")/.."` と `export PATH="$PWD/bin:$PATH"` を書く。スクリプトの外でコマンドを打つときも、`export PATH="$PWD/bin:$PATH" && plink ...` のように毎回付ける。
- 出力先とファイル名は次のとおり（スライドの直接入力と同じ。出力用のフォルダは最初からあるので作らなくてよい）。
  - qc/: 統計量は plink_results.*、外れ値は high_het.sample、QC済みデータは sample_data.clean.*
  - pca/: PCA は sample_data.*、全員の投影は sample_data_projected.sscore
  - association_test/: 関連解析は sample_data.*（sample_data.B1.glm.firth と .ssf.tsv）
  - viz/: マンハッタン・QQプロットは B1.mqq.png
  - post_gwas/: MAGMA は sample_data.*
  - finemap/: ファイン・マッピングの結果
- 各ステップの後、サンプル数とバリアント数を results/counts.tsv に1行追記する（値はPLINKの.logから取り、どのログかも書く）。
- QC閾値・共変量にするPCの数などの解析上の判断は、勝手に決めない。候補と根拠を示してユーザーに選ばせる。
- ファイルを削除する前に必ずユーザーに確認を求める。
- 列番号（awk の $8、--covar-col-nums など）を使うときは、先にヘッダーを表示して根拠を示す。
- 結果を解釈するときは「計算した値」「文献・データベースから引いた情報（出典付き）」「推測」を分けて書く。
- git commit は、ユーザーに頼まれたときだけする（メッセージは日本語でよい）。

## 自分で追加したルール
<!-- 課題0：ここに1つ以上追加する -->
