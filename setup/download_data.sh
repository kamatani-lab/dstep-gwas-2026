#!/usr/bin/env bash
# 演習データ（1000 Genomes東アジア人の公開データ＋シミュレーション形質）を data/ に取得する。
set -euo pipefail
cd "$(dirname "$0")/.."
BASE=https://github.com/kamatani-lab/dstep-gwas-2026/releases/download/v1   # ★リポジトリ作成後に置換
FILES="dstep_gwas.zip 1kgeas_binary.txt high-ld-hg19.txt 1kg_eas.panel"
mkdir -p data
for f in $FILES; do
  [ -f "data/$f" ] || curl -fL --retry 3 -o "data/$f" "$BASE/$f"
done
( cd data && { command -v sha256sum >/dev/null && sha256sum -c ../setup/checksums.sha256 \
               || shasum -a 256 -c ../setup/checksums.sha256; } )
unzip -o -q -j data/dstep_gwas.zip -d data/
echo "データの取得と検証が完了しました:"; ls -lh data/
