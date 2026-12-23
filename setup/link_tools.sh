#!/usr/bin/env bash
# 【SHIROKANE用】共有ディレクトリにある PLINK・MAGMA を tools/ にリンクする（コピーはしない）。
#   bash setup/link_tools.sh /share/dstep/tools_for_gwas
# 共有ディレクトリの中の配置は問わず、ファイル名で探す。
set -euo pipefail
SRC=${1:?共有ディレクトリを指定してください（例: /share/dstep/tools_for_gwas）}
cd "$(dirname "$0")/.."
mkdir -p tools/bin tools/magma
find1() { find -L "$SRC" -name "$1" -type f 2>/dev/null | sort | head -1; }
link() {  # link <探すファイル名> <リンク先>
  local f; f=$(find1 "$1")
  if [ -n "$f" ]; then ln -sfn "$f" "$2"; echo "  $2 -> $f"
  else echo "  見つかりません: $1（$SRC の中）" >&2; fi
}
link plink                    tools/bin/plink
link plink2                   tools/bin/plink2
link magma                    tools/magma/magma
link NCBI37.3.gene.loc        tools/magma/NCBI37.3.gene.loc
link 'msigdb*entrez.gmt'      tools/magma/msigdb.v7.4.entrez.gmt
echo "完了。次は: source setup/env.sh && bash setup/check_env.sh"
