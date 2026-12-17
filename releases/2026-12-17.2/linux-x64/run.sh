#!/usr/bin/env bash
# Linux x86_64 启动脚本：切到 app/，并把随包的 OpenNI2 加入库搜索路径。
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
cd "$HERE/app"
export LD_LIBRARY_PATH="$HERE/app/OpenNI2/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
exec ./deyee_teach_pendant "$@"
