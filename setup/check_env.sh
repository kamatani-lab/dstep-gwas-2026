#!/usr/bin/env bash
# 演習に必要なものが揃っているかを確認する（何も変更しない）。
#   [OK] 揃っている（版は表示するだけ）  [!!] 別のものが入っている・版が大きく違う（確かめる）
#   [--] 後の課題で使う／使わない人もいる（今は進んでよい）  [NG] ないと始められない
cd "$(dirname "${0}")/.."
. setup/env.sh
ok(){ printf '  [OK] %s\n' "${1}"; }; ng(){ printf '  [NG] %s\n' "${1}"; FAIL=1; }
warn(){ printf '  [!!] %s\n' "${1}"; }; later(){ printf '  [--] %s\n' "${1}"; }
FAIL=0

# bin/ にないが作業ディレクトリのどこかに置いてある実行ファイルを探して、移し方を示す
hint() {
  local f; f=$(find . -path ./.venv -prune -o -path ./.cache -prune -o -path ./bin -prune -o -type f -name "${1}" -print 2>/dev/null | head -1)
  [ -n "${f}" ] && printf '（%s にあります → mv %s bin/）' "${f}" "${f}"
}
# chk_tool <コマンド名> <系統を表す正規表現> <表示名> <なければ ng/later>
chk_tool() {
  local v
  if [ ! -e "bin/${1}" ] && ! command -v "${1}" >/dev/null; then
    "${4}" "${3} がありません$(hint "${1}") → README の「準備」"; return
  fi
  if [ -e "bin/${1}" ] && [ ! -x "bin/${1}" ]; then
    "${4}" "${3}: bin/${1} に実行権限がありません → chmod +x bin/${1}"; return
  fi
  v=$("${1}" --version 2>&1 | head -1)
  [ "${1}" = magma ] && v=$(magma 2>&1 | grep -m1 -o 'MAGMA v[0-9.a-z]*' || magma 2>&1 | head -1)  # magma は --version を持たない
  if [ -z "${v}" ] || printf '%s' "${v}" | grep -qi 'cannot execute\|not permitted\|killed\|exec format'; then
    "${4}" "${3}: 実行できません（${v:-出力なし}）。macOSなら xattr -d com.apple.quarantine bin/${1}"; return
  fi
  # 系統（1.9 か 2 か）が合っていれば、日付やOSの違いは問わない（2023年版と2026年版で結果は同じだった）
  if printf '%s' "${v}" | grep -Eq "${2}"; then ok "${3}: ${v}"
  else warn "${3}: ${v} ← ${3} ではないものが入っている。bin/${1} を確かめる"; fi
}

echo "== ソフトウェア（bin/）"
chk_tool plink  'PLINK v1\.9' "PLINK 1.9" ng
chk_tool plink2 'PLINK v2\.'  "PLINK 2"   ng
chk_tool magma  'MAGMA v1\.'  "MAGMA（課題9で使う）" later
echo "== Python（課題8で使う）"
gv=$(python -c 'import importlib.metadata as m; print(m.version("gwaslab"))' 2>/dev/null)  # gwaslab には __version__ がない
if [ -z "${gv}" ]; then later "GWASLab がありません → bash setup/install_tools.sh（Colab版を使うなら不要）"
elif [ "${gv}" = 3.4.32 ]; then ok "GWASLab ${gv}"
else warn "GWASLab ${gv}（指定は 3.4.32。関数名が違うことがある）"; fi
echo "== MAGMA用の参照ファイル（ref/、課題9で使う）"
[ -f ref/NCBI37.3.gene.loc ] && ok "遺伝子位置 ref/NCBI37.3.gene.loc" || later "ref/NCBI37.3.gene.loc がありません → README の「MAGMA」"
ls ref/msigdb*.gmt >/dev/null 2>&1 && ok "遺伝子セット $(ls ref/msigdb*.gmt | head -1)" || later "ref/msigdb*.gmt がありません → README の「MAGMA」"
echo "== データ（data/）"
IN=data/1KG.EAS.auto.snp.norm.nodup.split.rare002.common015.missing
for e in bed bim fam; do [ -f ${IN}.${e} ] && ok "${IN}.${e}" || ng "${IN}.${e} → bash setup/download_data.sh"; done
[ -f data/1kgeas_binary.txt ] && ok "表現型 data/1kgeas_binary.txt" || ng "表現型 → bash setup/download_data.sh"
[ -f data/high-ld-hg19.txt ] && ok "高LD領域 data/high-ld-hg19.txt" || ng "高LD領域 → bash setup/download_data.sh"
[ -f ${IN}.fam ] && [ -f ${IN}.bim ] && echo "  （サンプル数 $(wc -l < ${IN}.fam)、SNP数 $(wc -l < ${IN}.bim)。504 と 1235116 なら正しい）"
echo "== 任意"
command -v claude >/dev/null && ok "Claude Code" || later "Claude Code なし（任意。チャットAIで進めてよい）"
echo
[ "${FAIL}" = 0 ] && echo "すべてOKです。[--] や [!!] があっても始めてよい。" || { echo "[NG] の項目を解決してください。"; exit 1; }
