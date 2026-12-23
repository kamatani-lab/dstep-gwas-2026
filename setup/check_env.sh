#!/usr/bin/env bash
# 演習に必要なものが揃っているかを確認する（何も変更しない）。
cd "$(dirname "$0")/.."
. setup/env.sh
ok(){ printf '  [OK] %s\n' "$1"; }; ng(){ printf '  [NG] %s\n' "$1"; FAIL=1; }
FAIL=0
echo "== ソフトウェア"
chk_ver() {  # chk_ver <コマンド> <期待する日付> <表示名>
  local v; v=$("$1" --version 2>/dev/null | head -1)
  if [ -z "$v" ]; then ng "$3 → bash setup/install_tools.sh（SHIROKANEは setup/link_tools.sh）"
  elif printf '%s' "$v" | grep -q "$2"; then ok "$3: $v"
  else printf '  [!!] %s: %s（想定と版が違う。スライドの結果と数値がずれることがある）\n' "$3" "$v"; fi
}
chk_ver plink  '19 Aug 2025' "PLINK 1.9"
chk_ver plink2 '8 Dec 2026'  "PLINK 2"
gv=$(python -c 'import importlib.metadata as m; print(m.version("gwaslab"))' 2>/dev/null)  # gwaslab には __version__ がない
[ "$gv" = 3.4.32 ] && ok "GWASLab $gv" || ng "GWASLab（現在: ${gv:-なし}）→ bash setup/install_tools.sh"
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
