#!/usr/bin/env bash
# PLINK 1.9 / PLINK 2 を tools/bin に配置し、GWASLab用のPython環境を .venv に作る。
# 版は演習全体で固定する（変更しないこと）。
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$PWD
mkdir -p tools/bin tools/plink tools/plink2

PLINK1_DATE=20250819
PLINK2_DATE=20261208   # 2025年版の20251205はもう配布されていない
OS=$(uname -s); ARCH=$(uname -m)

case "$OS-$ARCH" in
  Linux-x86_64)
    P1=plink_linux_x86_64_${PLINK1_DATE}.zip
    P2=plink2_linux_x86_64_${PLINK2_DATE}.zip ;;  # CPUを問わない汎用版
  Darwin-arm64)
    P1=plink_mac_${PLINK1_DATE}.zip
    P2=plink2_mac_arm64_${PLINK2_DATE}.zip ;;
  Darwin-x86_64)
    P1=plink_mac_${PLINK1_DATE}.zip
    P2=plink2_mac_avx2_${PLINK2_DATE}.zip ;;
  *)
    echo "未対応の環境です: $OS-$ARCH（WindowsはWSL2のUbuntuで実行してください）" >&2; exit 1 ;;
esac

dl() { curl -fL --retry 3 -o "$2" "$1"; }
# 新しい版が出ると古い版は alpha7/ 以下に移されるので、両方を試す
dl2() { dl "https://s3.amazonaws.com/plink2-assets/$1" "$2" 2>/dev/null || dl "https://s3.amazonaws.com/plink2-assets/alpha7/$1" "$2"; }

# 既に PLINK があればダウンロードしない（SHIROKANE配布一式など）
[ -x tools/plink/plink ] || {
  dl "https://s3.amazonaws.com/plink1-assets/$P1" "tools/plink/$P1"
  unzip -o -q "tools/plink/$P1" -d tools/plink
}
[ -x tools/plink2/plink2 ] || {
  dl2 "$P2" "tools/plink2/$P2"
  unzip -o -q "tools/plink2/$P2" -d tools/plink2
}
ln -sf ../plink/plink   tools/bin/plink    # 相対リンク（cp -r しても壊れない）
ln -sf ../plink2/plink2 tools/bin/plink2
# macOSでGatekeeperにブロックされる場合
[ "$OS" = Darwin ] && xattr -d com.apple.quarantine tools/plink/plink tools/plink2/plink2 2>/dev/null || true

# Python環境（uv があれば uv、なければ venv + pip）。SKIP_PYTHON=1 で省略
if [ "${SKIP_PYTHON:-0}" = 1 ]; then
  :
elif command -v uv >/dev/null; then
  uv venv --python 3.10 .venv
  uv pip install --python .venv/bin/python -r setup/requirements.txt
else
  python3 -m venv .venv
  .venv/bin/pip install -q -r setup/requirements.txt
fi

echo "完了。次は: source setup/env.sh && bash setup/check_env.sh"
