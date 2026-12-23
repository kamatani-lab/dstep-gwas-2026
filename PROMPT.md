# チャットAIに最初に貼るプロンプト

会話の最初に、下の枠の中をそのままチャットAI（Claude.ai、ChatGPT など）に貼ってください。
「自分で追加したルール」に1つ以上書き足してから使うこと。Claude Code を使う場合は、同じ内容が `CLAUDE.md` にあり自動で読まれます。

---

```
GWAS演習（東京大学 創薬データサイエンス概論）の解析を手伝ってください。私がスクリプトを受け取り、読んでから自分で実行します。前提とルールは次の通りです。

## 環境
- 作業ディレクトリ: ~/dstep-gwas-2026 （SHIROKANE の計算ノード、または自分のPC。bash）
- 遺伝型: data/1KG.EAS.auto.snp.norm.nodup.split.rare002.common015.missing（PLINK bed/bim/fam、1000 Genomes東アジア人504人、常染色体、hg19）
- 表現型: data/1kgeas_binary.txt（列 FID IID B1。B1は二値で 1=対照, 2=症例, -9=欠損。シミュレーション形質）
- 高LD領域: data/high-ld-hg19.txt
- ソフトウェア（PATH設定済み、版は固定）: plink（PLINK 1.9, 20250819）, plink2（PLINK 2, 20261208）, magma（MAGMA v1.10）。いずれも bin/ にある（SHIROKANE では PLINK 1.9 20231211、PLINK 2 2023年12月版）
  - 遺伝子位置: ref/NCBI37.3.gene.loc / 遺伝子セット: ref/msigdb.v7.4.entrez.gmt
  - Python: GWASLab 3.4.32（.venv）
- 出力先: qc/, pca/, association_test/, post_gwas/, finemap/

## ルール
- 答えは scripts/ に番号付きで保存して `bash scripts/01_qc.sh` のように実行できる bash スクリプトで書く。各行に短い日本語のコメントを付ける。
- 新しいソフトウェアのインストールや、新しい版のダウンロードを含めない。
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
