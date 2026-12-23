#!/usr/bin/env bash
# 演習に必要なものが揃っているかを確認する（何も変更しない）。
cd "$(dirname "$0")/.."
. setup/env.sh
ok(){ printf '  [OK] %s\n' "$1"; }; ng(){ printf '  [NG] %s\n' "$1"; FAIL=1; }
FAIL=0
echo "== ソフトウェア"
plink  --version 2>/dev/null | grep -q '19 Aug 2025' && ok "PLINK 1.9 (20250819)" || ng "PLINK 1.9 → bash setup/install_tools.sh"
plink2 --version 2>/dev/null | grep -q '8 Dec 2026'  && ok "PLINK 2 (20261208)"   || ng "PLINK 2 → bash setup/install_tools.sh"
python -c 'import gwaslab,sys; assert gwaslab.__version__.startswith("3.4.32")' 2>/dev/null && ok "GWASLab 3.4.32" || ng "GWASLab → bash setup/install_tools.sh"
[ -x tools/magma/magma ] && ok "MAGMA" || ng "MAGMA → READMEの手順で tools/magma/ に配置"
[ -f tools/magma/NCBI37.3.gene.loc ] && ok "NCBI37.3.gene.loc" || ng "NCBI37.3.gene.loc → READMEの手順"
ls tools/magma/msigdb*.gmt >/dev/null 2>&1 && ok "MSigDB gmt" || ng "MSigDB → READMEの手順"
command -v claude >/dev/null && ok "Claude Code（任意）" || printf '  [--] Claude Code は未インストール（任意。チャットAIで進めてよい）\n'
command -v git >/dev/null && ok "git" || ng "git"
echo "== データ"
IN=data/1KG.EAS.auto.snp.norm.nodup.split.rare002.common015.missing
for e in bed bim fam; do [ -f $IN.$e ] && ok "$IN.$e" || ng "$IN.$e → bash setup/download_data.sh"; done
[ -f data/1kgeas_binary.txt ] && ok "表現型 data/1kgeas_binary.txt" || ng "表現型 → bash setup/download_data.sh"
[ -f data/high-ld-hg19.txt ] && ok "高LD領域 data/high-ld-hg19.txt" || ng "高LD領域 → bash setup/download_data.sh"
[ "$FAIL" = 0 ] && echo "すべてOKです。" || { echo "NGの項目を解決してください。"; exit 1; }
