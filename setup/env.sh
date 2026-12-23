# 使い方: リポジトリのルートで `source setup/env.sh`
# この端末（シェル）の中だけで設定が変わる。~/.bashrc などは書き換えない。
_root="$(cd "$(dirname "${BASH_SOURCE[0]:-${0}}")/.." && pwd)"
export DSTEP_ROOT="${_root}"
export PATH="${_root}/bin:${PATH}"                       # plink, plink2, magma
# キャッシュや設定を作業ディレクトリの .cache/ に置き、ホームを汚さない
export UV_CACHE_DIR="${_root}/.cache/uv"
export UV_PYTHON_INSTALL_DIR="${_root}/.python"         # uv が取ってくる Python 本体（.venv が使うので消さない）
export PIP_CACHE_DIR="${_root}/.cache/pip"
export MPLCONFIGDIR="${_root}/.cache/matplotlib"
export JUPYTER_CONFIG_DIR="${_root}/.cache/jupyter/config"
export JUPYTER_DATA_DIR="${_root}/.cache/jupyter/data"
export IPYTHONDIR="${_root}/.cache/ipython"
[ -f "${_root}/.venv/bin/activate" ] && . "${_root}/.venv/bin/activate"
unset _root
