#!/usr/bin/env bash
# PLINK 1.9 / PLINK 2 を bin/ に配置し、GWASLab用のPython環境を .venv に作る。
# 作業ディレクトリの外には何も書かない（ダウンロードやキャッシュは .cache/ に置く）。
# 版は演習全体で固定する（変更しないこと）。
set -euo pipefail
cd "$(dirname "${0}")/.."
ROOT=${PWD}
. setup/env.sh     # キャッシュの置き場所を .cache/ にする
DL=.cache/download
mkdir -p bin ${DL}

PLINK1_DATE=20250819
PLINK2_DATE=20261208   # 2025年版の20251205はもう配布されていない
OS=$(uname -s); ARCH=$(uname -m)

case "${OS}-${ARCH}" in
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
    echo "未対応の環境です: ${OS}-${ARCH}（WindowsはWSL2のUbuntuで実行してください）" >&2; exit 1 ;;
esac

dl() { curl -fL --retry 3 -o "${2}" "${1}"; }
# 新しい版が出ると古い版は alpha7/ 以下に移されるので、両方を試す
dl2() { dl "https://s3.amazonaws.com/plink2-assets/${1}" "${2}" 2>/dev/null || dl "https://s3.amazonaws.com/plink2-assets/alpha7/${1}" "${2}"; }

# 既に bin/ に PLINK があればダウンロードしない（SHIROKANE配布一式や、自分で置いた場合）
[ -x bin/plink ] || {
  dl "https://s3.amazonaws.com/plink1-assets/${P1}" "${DL}/${P1}"
  unzip -o -q "${DL}/${P1}" plink -d bin
}
[ -x bin/plink2 ] || {
  dl2 "${P2}" "${DL}/${P2}"
  unzip -o -q "${DL}/${P2}" plink2 -d bin
}
# macOSでGatekeeperにブロックされる場合
[ "${OS}" = Darwin ] && xattr -d com.apple.quarantine bin/plink bin/plink2 2>/dev/null || true

# Python環境（GWASLab 3.4.32 は Python 3.8〜3.10 でしか動かない）。SKIP_PYTHON=1 で省略
# uv（Pythonごと用意するツール、1ファイル）を使う。なければ .cache/uv-bin に取ってくる（ホームには入れない）。
UV_VERSION=0.11.32
if [ "${SKIP_PYTHON:-0}" != 1 ]; then
  UV=$(command -v uv || true)
  if [ -z "${UV}" ]; then
    case "${OS}-${ARCH}" in
      Linux-x86_64)  T=x86_64-unknown-linux-gnu ;;
      Darwin-arm64)  T=aarch64-apple-darwin ;;
      Darwin-x86_64) T=x86_64-apple-darwin ;;
    esac
    mkdir -p .cache/uv-bin
    dl "https://github.com/astral-sh/uv/releases/download/${UV_VERSION}/uv-${T}.tar.gz" "${DL}/uv.tar.gz"
    tar -xzf "${DL}/uv.tar.gz" -C .cache/uv-bin --strip-components 1
    UV=${PWD}/.cache/uv-bin/uv
  fi
  "${UV}" venv --python 3.10 .venv          # Python 3.10 本体は .python/ に置かれる
  "${UV}" pip install --python .venv/bin/python -r setup/requirements.txt
fi

echo "完了。次は: source setup/env.sh && bash setup/check_env.sh"
