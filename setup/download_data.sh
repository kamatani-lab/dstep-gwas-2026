#!/usr/bin/env bash
# 演習データ（1000 Genomes東アジア人の公開データ＋シミュレーション形質）を data/ に用意する。
#   PCなど:      bash setup/download_data.sh                 # GitHub Releases から取得
#   SHIROKANE:   bash setup/download_data.sh <配布ディレクトリ>  # 共有ディレクトリからコピー
# どちらもチェックサムで中身を確認する。
set -euo pipefail
cd "$(dirname "${0}")/.."
BASE=https://github.com/kamatani-lab/dstep-gwas-2026/releases/download/v1
SRC="${1:-${DSTEP_SRC:-}}"
FILES="dstep_gwas.zip high-ld-hg19.txt"
mkdir -p data
for f in ${FILES}; do
  [ -f "data/${f}" ] && continue
  if [ -n "${SRC}" ]; then
    # 配布ディレクトリ直下、または その data/ 以下のどちらでもよい
    if   [ -f "${SRC}/${f}" ];      then cp "${SRC}/${f}" "data/${f}"
    elif [ -f "${SRC}/data/${f}" ]; then cp "${SRC}/data/${f}" "data/${f}"
    else echo "見つかりません: ${SRC}/${f}" >&2; exit 1; fi
  else
    curl -fL --retry 3 -o "data/${f}" "${BASE}/${f}"
  fi
done
( cd data && { command -v sha256sum >/dev/null && sha256sum -c ../setup/checksums.sha256 \
               || shasum -a 256 -c ../setup/checksums.sha256; } )
unzip -o -q -j data/dstep_gwas.zip -d data/
echo "データの用意と検証が完了しました:"; ls -lh data/
