#!/usr/bin/env bash
# 【教員用】SHIROKANE に置く配布一式（リポジトリ＋データ＋Linux版PLINK＋MAGMA）を作る。
# 学生は `cp -r <配布先> ~/dstep-gwas-2026` だけで演習を始められる。
#   bash setup/make_bundle.sh <配布先> <データのあるディレクトリ> <MAGMA一式のディレクトリ>
#   例: bash setup/make_bundle.sh ~/dstep-gwas-2026 ~/assets /share/dstep/tools_for_gwas/magma
# <MAGMA一式のディレクトリ> には magma（実行ファイル）, NCBI37.3.gene.loc, msigdb.v7.4.entrez.gmt を置いておく
# （zipのままでもよい: magma_v1.10.zip, NCBI37.3.zip）。
set -euo pipefail
DEST=${1}; DATA_SRC=${2}; MAGMA_SRC=${3}
REPO=$(cd "$(dirname "${0}")/.." && pwd)
mkdir -p "${DEST}"
# リポジトリの管理対象ファイルをコピー（.git・出力は除く）
( cd "${REPO}" && git ls-files -z | xargs -0 -I{} cp --parents {} "${DEST}/" )
cd "${DEST}"
bash setup/download_data.sh "${DATA_SRC}"
SKIP_PYTHON=1 bash setup/install_tools.sh
T=$(mktemp -d)
for z in magma_v1.10.zip NCBI37.3.zip; do
  [ -f "${MAGMA_SRC}/${z}" ] && unzip -o -q "${MAGMA_SRC}/${z}" -d "${T}"
done
for f in magma NCBI37.3.gene.loc msigdb.v7.4.entrez.gmt; do
  [ -f "${MAGMA_SRC}/${f}" ] && cp "${MAGMA_SRC}/${f}" "${T}/"
done
[ -f "${T}/magma" ] && cp "${T}/magma" bin/ && chmod +x bin/magma
cp "${T}"/NCBI37.3.gene.loc "${T}"/msigdb*.gmt ref/ 2>/dev/null || true
chmod -R a+rX "${DEST}"
echo "配布一式を作成しました: ${DEST}"
echo "★学生はPython環境（GWASLab）を各自 bash setup/install_tools.sh で作る。"
bash setup/check_env.sh || true
