# 使い方: リポジトリのルートで `source setup/env.sh`
_root="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)"
export DSTEP_ROOT="$_root"
export PATH="$_root/tools/bin:$PATH"
[ -f "$_root/.venv/bin/activate" ] && . "$_root/.venv/bin/activate"
unset _root
