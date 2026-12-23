#!/usr/bin/env bash
# 【SHIROKANE用】共有ディレクトリにある PLINK・MAGMA を bin/ に、MAGMAの参照ファイルを ref/ にリンクする。
#   bash setup/link_tools.sh /share/dstep/tools_for_gwas
# 共有ディレクトリの中の配置は問わず、ファイル名で探す。
# リンク先を自分が実行・読み取りできない場合は、同じ場所の zip を作業ディレクトリに展開して使う。
set -uo pipefail
SRC=${1:?共有ディレクトリを指定してください（例: /share/dstep/tools_for_gwas）}
cd "$(dirname "${0}")/.."
mkdir -p bin ref .cache
find1() { find -L "${SRC}" -name "${1}" -type f 2>/dev/null | sort | head -1; }
# use <探すファイル名> <置き先> <x:実行できること / r:読めること> [代わりのzip] [zip内のファイル名]
use() {
  local f z; f=$(find1 "${1}")
  if [ -e "${2}" ] && [ ! -L "${2}" ]; then echo "  ${2} は既にある（自分で置いたもの）ので、そのまま使う"; return; fi
  if [ -n "${f}" ] && [ -"${3}" "${f}" ]; then ln -sfn "${f}" "${2}"; echo "  ${2} -> ${f}"; return; fi
  [ -n "${f}" ] && echo "  ${f} は権限がなく使えない" >&2
  z=${4:+$(find1 "${4}")}
  if [ -n "${z}" ] && [ -r "${z}" ]; then
    rm -f "${2}"; unzip -o -q -j "${z}" "${5}" "*/${5}" -d "$(dirname "${2}")" 2>/dev/null
    if [ -f "${2}" ]; then chmod u+rw "${2}"; [ "${3}" = x ] && chmod u+x "${2}"; echo "  ${2} <- ${z} を展開"
    else echo "  ${z} の中に ${5} が見つからない" >&2; fi
  else echo "  見つからない／使えない: ${1}（${SRC} の中）" >&2; fi
}
use plink                    bin/plink   x
use plink2                   bin/plink2  x
use magma                    bin/magma   x magma_v1.10.zip magma
use NCBI37.3.gene.loc        ref/NCBI37.3.gene.loc r NCBI37.3.zip NCBI37.3.gene.loc
use 'msigdb*entrez.gmt'      ref/msigdb.v7.4.entrez.gmt r
echo "完了。次は: source setup/env.sh && bash setup/check_env.sh"
