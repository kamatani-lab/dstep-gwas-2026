# DSTEP 2026 GWAS演習

創薬データサイエンス概論「バイオデータプログラミング演習：全ゲノム関連解析（GWAS）」の配布物です。
QC → PCA → 関連解析 → 可視化 → MAGMA →（発展）ファイン・マッピング を、1000 Genomes 東アジア人のデータとシミュレーション形質で行います。

この README は、**自分のPCでエージェントAI（Claude Code など）に実行まで任せて、最後まで進める**ための手順書です。
演習当日のつまずき（AIが作った URL が 404 になる、図が空になる、PCA が不安定になる、など）と、その対処も書いてあります。

## はじめに
- 結果は、下の「期待される値」と見比べてください。
- 今回のデータは公開データとシミュレーション形質だけなので、AIに見せてかまいません。研究で扱う個人の遺伝情報・臨床情報は、原則AIに見せないでください。

---

## エージェントで進める（自分のPC）

### 1. 必要なもの
- Mac（Apple シリコン・Intel）、Linux（x86_64）、または Windows の WSL2。メモリ 8GB 以上、空き容量 2GB 程度
- `git`、`curl`、`unzip`
- [uv](https://docs.astral.sh/uv/)（GWASLab 用の Python 3.9 環境を作る）
- C++ コンパイラと `make`（Apple シリコンの Mac で MAGMA をコンパイルする場合。macOS では Xcode Command Line Tools）
- R 本体（課題10 の susieR を使う場合のみ）
- Claude Code など、ファイルを読み書きしてコマンドを実行できるエージェント

uv・コンパイラ・R は、エージェントに入れさせず、先に自分で入れておきます（作業ディレクトリの外に入るため）。

### 2. 人がやる準備（エージェントには任せない）
```sh
git clone https://github.com/kamatani-lab/dstep-gwas-2026.git ~/dstep-gwas-2026
cd ~/dstep-gwas-2026
mkdir -p bin ref
```
MAGMA と MSigDB は配布条件と利用登録があるので、自分で取得して置きます（エージェントはログインできません）。
1. **MAGMA v1.10** の自分のOS用の本体（Apple シリコンの Mac は下の4）と、遺伝子位置 `NCBI37.3.zip` を https://cncr.nl/research/magma/ から取得し、`bin/magma` と `ref/NCBI37.3.gene.loc` に置く
2. **MSigDB** の最新のヒト・Entrez 版（例 `msigdb.v2026.2.Hs.entrez.gmt`）を https://www.gsea-msigdb.org/gsea/msigdb から取得し（無料の利用登録が必要）、`ref/` に置く
   - `symbols` 版は遺伝子IDが MAGMA の Entrez ID と合わず、`Mm` はマウス用なので使えません
3. macOS で `magma` が「開発元を確認できない」と止められたら、`xattr -d com.apple.quarantine bin/magma`
4. **Apple シリコン（arm）の Mac では、配布されている MAGMA のバイナリが動きません。** 同じページ、または公式 GitHub（cadeleeuw/MAGMA）からソース版を取得し、コンパイルして `bin/magma` を作ります（`NCBI37.3.gene.loc` も同じ GitHub のリポジトリにあります）。手順はソースに付属の説明に従います。コンパイルはエージェントに頼んでもかまいません
   > 作業ディレクトリに置いた MAGMA v1.10 のソース（zip）を作業ディレクトリの中で展開し、付属の説明に従ってこのMacでコンパイルする手順を `scripts/00_magma_build.sh` に書いて、実行して。できた実行ファイルを `bin/magma` に置き、`bin/magma` を引数なしで実行して "No arguments specified." と出るか確かめて報告して。コンパイラなど足りないものがあれば、入れる前に私に聞いて。作業ディレクトリの外は変えないで

このあと、作業ディレクトリ `~/dstep-gwas-2026` でエージェントを起動します（Claude Code なら `claude`）。`CLAUDE.md` が自動で読まれ、データの場所、ソフトの版、出力先、スクリプト名、ルール（閾値は人に選ばせる、列番号はヘッダーで確かめる、など）が伝わります。
`CLAUDE.md` の「自分で追加したルール」に、自分のルールを1つ以上書き足してから始めてください。

### 3. 進め方の基本
- 各課題を1つずつ頼みます。エージェントは `scripts/` に課題番号付きのスクリプトを保存し、実行して、PLINK の `.log` から人数・SNP数・警告を報告します
- **コマンドを承認する前に読む**。`~/.bashrc` など作業ディレクトリの外を書き換えるもの、ファイルを消すものは承認しない
- **閾値やPCの数は自分で決める**。エージェントが候補と根拠を出すので、選んで `NOTES.md` に理由を書く
- **報告をうのみにしない**。ログと出力の行数を自分でも見て、下の「期待される値」と比べる
- 各ステップの人数・SNP数は `results/counts.tsv` に1行ずつ追記されます
- 最後に `scripts/` を順に実行し直して、同じ結果になることを確かめる
- git commit は、自分で頼んだときだけされます

教員の実演（Apple シリコンの Mac で Claude Code）では、エージェントの書いたスクリプトで次のエラーが出ました。同じものが出たら、要点を伝えて直させます。

| 出たもの | 原因と要点 |
|---|---|
| `VAR�: unbound variable` | `"（$VAR）"` のように全角文字の直前に変数を書くと、全角文字まで変数名と読まれる。`${VAR}` と書く |
| スクリプトが exit 141 で何も言わずに止まる | `set -o pipefail` の下で `… \| head` を使うと、head が先に終わって前のコマンドが止められる |
| PLINK 2 のログに `variants remaining after main filters` がない | フィルタを掛けないと出ない。`results/counts.tsv` の値は、読み込んだ数の行から取る |

### 4. 課題ごとの依頼文・期待される値・つまずき
依頼文はそのまま貼って使えます。期待される値は、スライドと同じ選択（`--geno 0.02 --mind 0.02 --hwe 1e-6`、ヘテロ接合度の外れ値は |F| > 0.1、共変量は PC1〜PC5）をしたときのものです。別の値を選べば、数は変わります。

判断が違えば数が違うのは、正しい動きです。たとえば実演では、外れ値を平均 ± 3SD（7人）、`--geno 0.02 --mind 0.05 --hwe 1e-6`、共変量 PC1〜PC5 を選び、QC 後は **497人・1,223,082 SNP**、関連解析は 495人（症例 247・対照 248）でした。それでも P < 5e-8 の SNP は 62 個、注釈される座位は同じ4つでした。何を選んだかを `NOTES.md` に書いておけば、比べられます。

#### 課題0：ソフトウェアとデータを準備する
> このPCに合う PLINK 1.9.2 と 2.0.0-b.1.6（公式 GitHub の Releases にある stable 版）を `bin/` に入れ、`data/dstep_gwas.zip` を `data/` に直接展開する手順を `scripts/00_setup.sh` に書いて、実行して。`plink --version`・`plink2 --version` と `.fam`・`.bim` の行数を確かめて報告して。`~/.bashrc` など作業ディレクトリの外は変えないで

- 期待される値：`.fam` 504 行、`.bim` 1,235,116 行。zip のチェックサムは `data/SHA256SUMS`
- **つまずき：AIが PLINK の URL を推測して 404 になる。** チャットAIでは実際に起きました（エージェントでは起きませんでした）。たとえば `plink_mac_arm64_20250819.zip`、`plink2_linux_arm64_20261208.zip`、`plink2_linux_20261208.zip` という存在しない名前を作りました。404 が出たら、公式ページ（https://www.cog-genomics.org/plink/ 、 https://www.cog-genomics.org/plink/2.0/ ）と公式 GitHub（chrchang/plink-ng）の Releases で実在するファイル名を自分で確かめ、それを渡して書き直させます
- 注意：公式サイト（S3）にある日付付きの版は、stable 版とは別のものです。PLINK 2 の 20261208 は開発版（`b.2-dev`）でした。入れたら `plink2 --version` で版を確かめます
- つまずき：zip の中には `dstep_gwas/` フォルダがあるので、そのまま展開すると `data/dstep_gwas/` の下にでき、`CLAUDE.md` に書いた場所と食い違います（実演で起きました）。`unzip -j` でフォルダを作らずに展開します
- つまずき：スクリプトの中の `export PATH=...` は、スクリプトが終わると消えます（子プロセスで動くため）。自分のシェルで打つときは、毎回 `export PATH=$PWD/bin:$PATH` が必要です。`CLAUDE.md` は、スクリプトの先頭に `cd` と `export PATH` を書くよう指示しています

#### 課題1：QC用の統計量を計算する
> 入力データについて、PLINK 1.9で欠損率・アレル頻度・HWE検定の統計量を、PLINK 2でアレル頻度を計算する bash スクリプト `scripts/01_qc_stats.sh` を書いて。出力は `qc/` に、prefix は `plink_results` で。保存したら作業ディレクトリで実行して、ログで人数・SNP数と警告を確かめて報告して。

- 期待される値：504人・1,235,116 SNP
- 注意：`.frq` の A1 はマイナーアレル、`.afreq` は REF/ALT 基準です（例 1:14930:A:G は `.frq` で A1=G、`.afreq` で REF=A。どちらも頻度 0.4133）
- **つまずき：`.fam` の表現型が -9 なので、`.hwe` には `TEST` が `ALL(NP)`（全員で検定）の行しかありません。** AI が `UNAFF`（対照）や `AFF` の行で絞って図を描くと、空のグラフになります。`ALL(NP)` を使うよう伝えてください

#### 課題2：QCの閾値を決める
> `--geno` を 0.01/0.02/0.05、`--mind` を 0.01/0.02/0.05、`--hwe` を 1e-4/1e-6/1e-10 での除外SNP数・サンプル数を表にし、欠損率とHWE P値の分布を描くスクリプト `scripts/02_qc_thresholds.sh` を書いて。出力は `qc/` に。保存したら作業ディレクトリで実行して、ログで人数・SNP数と警告を確かめて報告して。

- 期待される値（1つずつ掛けたときの除外数）
  - `--geno` 0.01：117,031 SNP、0.02：462 SNP、0.05：0 SNP
  - `--mind` 0.01：92人、0.02：3人、0.05：0人
  - `--hwe` 1e-4：13,601 SNP、1e-6：10,683 SNP、1e-10：7,876 SNP
- 閾値は自分で選び、理由を `NOTES.md` に書きます。0.01 は欠損率の分布の途中に当たるので、SNP数が大きく変わります
- つまずき：作図に Python や R のライブラリを使うことがあります。ないものを勝手に入れようとしたら止めて、何を使うか決めてください（`CLAUDE.md` は、ほかのソフトが要るときは人に聞くよう指示しています）

#### 課題3：ヘテロ接合度と近縁関係
> LD pruningしたSNPでヘテロ接合度のF係数を計算して外れ値サンプルを `qc/high_het.sample` に書き出し、近縁関係も推定する bash スクリプト `scripts/03_qc_het.sh` を書いて。出力は `qc/` に、prefix は `plink_results` で。保存したら作業ディレクトリで実行して、ログで人数・SNP数と警告を確かめて報告して。

- 期待される値：pruning 後 218,959 SNP（`--indep-pairwise 50 5 0.2`）。F の平均 0.0036、SD 0.0127。PI_HAT の最大 0.178（0.185 を超えるペアなし）
- 外れ値の基準で人数が変わります：|F| > 0.1 なら 1人（HG01816）、平均 ± 3SD なら 7人。どちらにするかは自分で決めます
- `qc/high_het.sample` は FID と IID の2列（ヘッダーなし）。`--remove` に渡すためです
- AI に「長距離LD領域を先に除くべき」と言われることがあります。除いても間違いではありません（pruning 後 212,304 SNP、外れ値は同じ1人、PI_HAT 最大 0.1795）。F や PI_HAT はゲノム全体の平均的な量なので、影響は小さいです

#### 課題4：QC済みデータを作る
> 課題2で私が決めた閾値で、`qc/high_het.sample` を除外して `qc/sample_data.clean` を作り、ステップごとの数を `results/counts.tsv` に追記する bash スクリプト `scripts/04_qc_clean.sh` を書いて。保存したら作業ディレクトリで実行して、ログで人数・SNP数と警告を確かめて報告して。

- 依頼文の「課題2で私が決めた閾値」は、同じ会話の中でなければ AI は覚えていません。値を書き添えてください
- 期待される値：除外は 3人（`--mind`）、375 SNP（`--geno`）、10,637 SNP（`--hwe`）、1人（ヘテロ接合度）。残りは **500人・1,224,104 SNP**
- B1 が欠損の2人も残っているので、関連解析に使われるのは 498人です

#### 課題5：PCA と集団構造
> 高LD領域（`data/high-ld-hg19.txt`）を除き、MAF 0.01 以上の SNP でLD pruningし、KINGで近縁者を除外した非血縁者で、MAF 0.05 以上の SNP でPCAを計算して（稀なバリアントが入ると PCA が不安定になるため）。全員をそのPC空間に投影して、PC1–PC2の散布図を描くスクリプト `scripts/05_pca.sh` を書いて（作図は別のファイルでもよい）。出力は `pca/` に、PCAは `sample_data`、投影は `sample_data_projected` の prefix で。保存したら作業ディレクトリで実行して、ログで人数・SNP数と警告を確かめて報告して。

- 期待される値：高LD領域に 48,464 SNP。pruning 後 196,752 SNP。KING（`--king-cutoff 0.0884`）で除外 0人。PCA に使う SNP 91,969。固有値 PC1 5.21、PC2 2.19、PC3 1.36
- **つまずき：MAF を指定しないと、稀なバリアントが入って PCA が不安定になります。** また PLINK 2 は、MAF が低すぎる SNP があると `--pca` をエラーで止めます（500人なら MAF 0.0112 未満を許さない）。依頼文の MAF 0.01（pruning）と 0.05（PCA）は、そのためのものです
- `data/high-ld-hg19.txt` は「染色体・開始・終了・名前」の4列の範囲ファイルです（SNP のリストではありません）
- **投影結果 `pca/sample_data_projected.sscore` の列は `#FID IID ALLELE_CT NAMED_ALLELE_DOSAGE_SUM PC1_AVG …` で、PC1 は5列目です。** PC1〜PC5 を共変量にするなら `--covar-col-nums 5-9`。6-10 だと PC2〜PC6 になります（結果がほとんど変わらないので、間違えても気づきにくい）
- 集団ラベル（1000 Genomes の panel ファイル）は配布物に入っていないので、そのままでは図は色分けなしになります。1000 Genomes の公式 FTP にある `integrated_call_samples_v3.20130502.ALL.panel` を取れば、集団で色分けできます（実演ではエージェントに取らせ、504人全員が CDX・CHB・CHS・JPT・KHV のどれかに対応しました）

#### 課題6：関連解析
> `qc/sample_data.clean` を使い、B1を目的変数、課題5で決めたPC（PC1〜PC〇：自分の数を書く。`pca/sample_data_projected.sscore` にある）を共変量として、plink2 の `--glm` でFirth回帰の関連解析をし、`--gwas-ssf` で要約統計量を出力する bash スクリプト `scripts/06_assoc.sh` を書いて（共変量の列番号はヘッダーで確かめて）。出力は `association_test/` に、prefix は `sample_data` で。保存したら作業ディレクトリで実行して、ログで人数・SNP数と警告を確かめて報告して。

- 期待される値：症例 248人・対照 250人（計 498人）。`--maf 0.01` 後 1,128,732 SNP。数分かかります
- 出力は `association_test/sample_data.B1.glm.firth` と `association_test/sample_data.B1.glm.firth.ssf.tsv`

#### 課題7：結果を確かめる
> `association_test/sample_data.B1.glm.firth.ssf.tsv` のヘッダーを見せてから、λGC、P < 5e-8 のSNP数、P値の小さい上位5SNPを出すスクリプトを `scripts/07_check.sh` に書いて。保存したら作業ディレクトリで実行して、結果を報告して。

- 期待される値：λGC = 0.988。P < 5e-8 は 62 SNP（chr2 40、chr1 11、chr20 6、chr7 5）。最小 P は 2:55587876（OR 0.263、P = 1.2e-15）
- ssf の列は `chromosome base_pair_location effect_allele other_allele odds_ratio standard_error effect_allele_frequency p_value n`。P 値は8列目です（rsID・variant_id の列はありません）

#### 課題8：マンハッタンプロットと QQ プロット
GWASLab 3.4.32 は **Python 3.9 と numpy 2 未満**が必要です（Python 3.10 以降では pip が入れず、numpy 2 では図を描くところで止まります）。まず環境を作らせます。
> uv で作業ディレクトリの中に GWASLab 3.4.32 の環境 `gwaslab-env` を作って（Python 3.9、numpy 2 未満）。uv のキャッシュやダウンロードする Python も作業ディレクトリの外に置かないで。入ったら Python・GWASLab・numpy の版を確かめて報告して

- **つまずき：GWASLab が依存する pysam 0.19.1 がソースからビルドされ、`ModuleNotFoundError: No module named 'pkg_resources'` で失敗する。** 新しい setuptools（81 以降）から pkg_resources がなくなったためです。ビルドに使う setuptools の版を下げさせます
- PC に Python 3.9 がないと、uv は Python をダウンロードします。置き場所の既定はホームの下なので、作業ディレクトリの中を指定させます（実演では macOS 付属の Python 3.9 が使われ、ダウンロードは起きませんでした）

> GWASLab 3.4.32 を使い、要約統計量（`association_test/sample_data.B1.glm.firth.ssf.tsv`）から有意座位に注釈付きのマンハッタンプロットとQQプロットを `viz/B1.mqq.png` に描く Python スクリプト `scripts/08_mqq.py` を書いて。`gwaslab-env/bin/python` で実行して、ログで人数・SNP数と警告を確かめて報告して。

- 期待される値：注釈される座位は4つ（Chr1:167562605、Chr2:55587876、Chr7:134326056、Chr20:42758834）。QQ 図に λGC = 0.9882
- pandas の `FutureWarning` が多く出ますが、図はできます。macOS では urllib3 の `NotOpenSSLWarning` も出ますが、無害です
- つまずき：AI は新しい版の GWASLab の書き方をしがちです。たとえば図の保存の引数は 3.4.32 では `saveargs` で、`save_args` と書くと `TypeError` になります。エラーが出たら 3.4.32 のドキュメントと照合させてください。`gwaslab.__version__` はないので、版は `uv pip show --python gwaslab-env gwaslab` で確かめます
- Google Colab を使う場合：Colab の Python は 3.13 なので、そのままでは GWASLab 3.4.32 が入りません（上の pysam のビルドで失敗する）。ノートの中で uv の Python 3.9 環境を別に作り、スクリプトをその Python で実行します。`import gwaslab` をノートのセルに直接書くと Python 3.13 側で動いて失敗します。Colab の描画設定を引き継いで止まるときは、matplotlib を画面なし（Agg）で動かします
  - 要約統計量は 62MB あるので、gzip で圧縮（23MB）してから上げると速いです。GWASLab は `.gz` のまま読めます

#### 課題9：MAGMA（遺伝子・遺伝子セットレベル解析）
> 関連解析の結果（ID列のある `association_test/sample_data.B1.glm.firth`）からMAGMAの入力（SNP位置、P値）を作り、NCBI37.3の遺伝子位置で window=35,10 のアノテーションをして、遺伝子レベル解析と MSigDB（`ref/` に置いた gmt）での遺伝子セット解析をし、上位10遺伝子と上位10遺伝子セットを表示する bash スクリプト `scripts/09_magma.sh` を書いて。出力は `post_gwas/` に、prefix は `sample_data` で。保存したら作業ディレクトリで実行して、ログで人数・SNP数と警告を確かめて報告して。

- **つまずき：SNP の ID の作り方。** ssf の列から `chr:pos:effect:other` で ID を作ると、`.bim` の ID（`chr:pos:REF:ALT`）と 22% しか一致しません（effect が REF か ALT かが SNP ごとに違うため）。ID 列のある `.glm.firth` を使えば、すべて一致します
- `.glm.firth` と ssf では、P 値の列の位置が違います。ファイルを替えるときに列番号を取り違えやすいので、ヘッダーを見て確かめさせます
- `--pval` の `N=` は、関連解析に実際に使われた人数です（QC 後の人数ではありません。B1 が欠損の人は入らない）
- つまずき：アノテーション・遺伝子・遺伝子セットの3段階で同じ `--out` を使うと、`.log` が上書きされて前の段階のログが消えます。段階ごとにログを残させます
- Apple シリコンの Mac で `bin/magma` が動かないときは、配布バイナリを使っていないか確かめます（「2. 人がやる準備」の4。ソースからのコンパイルが必要）
- 参照ファイル：遺伝子位置は `ref/NCBI37.3.gene.loc`、遺伝子セットは `ref/` に置いた Hs・Entrez 版の gmt

#### 課題10（発展）：ファイン・マッピング
R と susieR が必要です。R 本体は自分で入れます。susieR は、作業ディレクトリの中（例 `bin/Rlib`）に入れるよう頼めます（`CLAUDE.md` のヒント。実演では susieR 0.14.2 が入りました）。
> 最も有意な座位の±500kbについて、QC済みデータから**同じサンプルのLD行列**を計算し、susieR で L=10 のファイン・マッピングをし、各SNPのPIPと95%信用区間を出してPIPの図を描くスクリプトを書いて（LD行列は `scripts/10_finemap.sh`、susieR は `scripts/10_finemap.R`）。出力は `finemap/` に。保存したら作業ディレクトリで実行して、ログで人数・SNP数と警告を確かめて報告して。

- LD 行列と要約統計量で、アレルの向き（どちらを効果アレルにしたか）がそろっているかを確かめさせてください。そろっていないと、LD の符号が逆になります
- つまずき：LD 行列に NA が入って susieR が止まる。稀な SNP どうしでは相関が計算できないためで、実演では chr7 で起きました。NA の多い SNP を除かせます
- LD 行列が半正定値でないという警告は、欠損のある遺伝型から LD を計算するので出ます

#### 課題11（発展）：創薬標的としての調書
> 課題9・10で上位になった遺伝子について、創薬標的としての調書を作って。既存薬、機能喪失変異の表現型、発現組織、MRの知見を、**出典（DOIまたはデータベースのURL）付きで**まとめて

- AI は、もっともらしい DOI や URL を作ることがあります。出典は自分で開いて確かめてください。B1 はシミュレーション形質なので、実在の疾患との関係を述べる結果ではありません
- 解釈は「計算した値」「文献・データベースから引いた情報（出典付き）」「推測」を分けて書かせます（`CLAUDE.md` のルール）

### 5. 終わったら
- `scripts/` を順に実行し直して、同じ数になるか確かめる
- `NOTES.md` に、自分の判断とその理由、AIの主張と自分が確かめたことの対照、AIが間違えた例を書く
- 片付けは `~/dstep-gwas-2026` ごと消すだけです（ホームの設定は変えていません）

---

## データ
| ファイル | 内容 | 出典 |
|---|---|---|
| `data/1KG.EAS.auto...missing.{bed,bim,fam}` | 1000 Genomes Phase 3 東アジア人 504人、常染色体 1,235,116 SNP（hg19） | 1000 Genomes Project（公開データ） |
| `data/1kgeas_binary.txt` | 二値形質 B1（1=対照 252人, 2=症例 250人, -9=欠損 2人） | **シミュレーション**（実在の疾患ではありません） |
| `data/high-ld-hg19.txt` | PCAで除外する高LD領域（24領域） | University of Michigan の Genome Analysis Wiki「Regions of high linkage disequilibrium (LD)」の表をテキストファイルにしたもの（<https://genome.sph.umich.edu/w/index.php?title=Regions_of_high_linkage_disequilibrium_(LD)&mobileaction=toggle_view_desktop>） |

ゲノムデータは、国際共同研究 1000 Genomes Project が公開している東アジア集団（EAS）504人の遺伝型を、PLINK 形式（`.bed` 遺伝型、`.bim` SNP の一覧、`.fam` サンプルの一覧）にしたものです。
- 常染色体（1〜22番）の 1,235,116 SNP。すべて1塩基どうしの2アレルの SNP で、座標は hg19（GRCh37）。SNP の ID は `染色体:位置:REF:ALT` の形です（例 `1:14930:A:G`）
- 504人は次の5集団です（実演で 1000 Genomes の panel ファイルと照合した人数）

  | 略号 | 集団 | 人数 |
  |---|---|---|
  | CDX | 中国・西双版納のダイ族（Chinese Dai in Xishuangbanna, China） | 93 |
  | CHB | 北京の漢族（Han Chinese in Beijing, China） | 103 |
  | CHS | 中国南部の漢族（Southern Han Chinese） | 105 |
  | JPT | 東京の日本人（Japanese in Tokyo, Japan） | 104 |
  | KHV | ホーチミン市のキン族（Kinh in Ho Chi Minh City, Vietnam） | 99 |
- `.fam` の性別と表現型は、全員が不明（性別 0、表現型 -9）です。表現型は別ファイル `1kgeas_binary.txt` の B1 を使います
- B1 は実在の病気ではなく、このデータに対して作ったシミュレーション形質です
- 1000 Genomes Project を引用するとき：The 1000 Genomes Project Consortium. A global reference for human genetic variation. *Nature* 526, 68–74 (2015). https://doi.org/10.1038/nature15393

`data/dstep_gwas.zip` を `data/` で `unzip -j dstep_gwas.zip` すると、bed/bim/fam と表現型が出てきます（展開後 310MB 程度）。

## ソフトウェア（版は固定）
PLINK 1.9.2、PLINK 2.0.0-b.1.6（公式 GitHub Releases の stable 版）、MAGMA v1.10、GWASLab 3.4.32（Python 3.9、numpy 2 未満）、（発展）R と susieR

期待される値は、公式サイトの日付付きの版（PLINK 1.9 20250819 = v1.9.0-b.7.11、PLINK 2 20261208 = v2.0.0-b.2-dev）で出したものです。stable 版でも、課題3〜6の数と MAGMA の遺伝子レベルの結果が同じになることを確かめています。

## ディレクトリ構成
```
dstep-gwas-2026/        # GitHub から clone = 自分の解析ディレクトリ
├── CLAUDE.md           # 自分のPCで動かすエージェント用の前提（自動で読まれる）
├── PROMPT.md           # 演習でチャットAIに貼った前提
├── data/               # 演習データ（dstep_gwas.zip と high-ld-hg19.txt。課題0で zip を展開）
├── scripts/            # 自分のスクリプト：00_setup.sh, 01_qc_stats.sh, ...
├── qc/                 # 出力：課題1〜4
├── pca/                # 出力：課題5
├── association_test/   # 出力：課題6・7
├── viz/  post_gwas/  finemap/   # 出力：課題8 / 9 / 10（出力フォルダの中身は git で管理しない）
├── results/counts.tsv  # 各ステップの人数・SNP数
├── NOTES.md            # 自分の判断と検証の記録
└── bin/  ref/  gwaslab-env/     # 自分で作る（PLINK・MAGMA、参照ファイル、GWASLab）
```

## 参考
- GWASTutorial: https://cloufield.github.io/GWASTutorial/
- PLINK: https://www.cog-genomics.org/plink/
- GWASLab: https://github.com/Cloufield/gwaslab
- MAGMA: https://cncr.nl/research/magma/
- susieR: https://github.com/stephenslab/susieR
