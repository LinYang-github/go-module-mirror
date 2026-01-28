#!/bin/bash
set -e

# 用法提示
if [ -z "$1" ]; then
    echo "Usage: $0 <path-to-external-go.mod>"
    echo "Example: $0 /path/to/my-project/go.mod"
    exit 1
fi

EXTERNAL_MOD_FILE=$1
if [ ! -f "$EXTERNAL_MOD_FILE" ]; then
    echo "Error: File '$EXTERNAL_MOD_FILE' not found."
    exit 1
fi

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
ADD_DEP_SCRIPT="$SCRIPT_DIR/add_dep.sh"

echo "=== Importing dependencies from $EXTERNAL_MOD_FILE ==="

# 1. 使用 go mod edit -json 解析外部 go.mod
# 这比 grep 更可靠，能处理 require 块和行内注释
# 输出格式为 ModulePath@Version
# 注意: 我们提取所有 Require 的模块，包括 indirect
DEPS=$(go mod edit -json "$EXTERNAL_MOD_FILE" | grep -E '"Pm":|"Ver":' | awk '
    /"Pm":/ { pkg=$2; gsub(/"|,/, "", pkg) }
    /"Ver":/ { ver=$2; gsub(/"|,/, "", ver); print pkg "@" ver }
')

# 统计数量
COUNT=$(echo "$DEPS" | wc -l | xargs)
echo "Found $COUNT dependencies to import."

if [ "$COUNT" -eq "0" ]; then
    echo "No dependencies found or extraction failed."
    exit 0
fi

# 2. 遍历并调用 add_dep.sh
# 使用 while read 循环处理每一行
echo "$DEPS" | while read -r LINE; do
    if [ -n "$LINE" ]; then
        # 分割 package 和 version
        PKG=$(echo "$LINE" | cut -d'@' -f1)
        VER=$(echo "$LINE" | cut -d'@' -f2)
        
        echo "------------------------------------------------"
        echo "Importing: $PKG $VER"
        
        # 调用现有的 add_dep.sh
        # 注意：add_dep.sh 内部会把 version 设置为 latest 如果不传，所以我们要显式传 VER
        bash "$ADD_DEP_SCRIPT" "$PKG" "$VER"
    fi
done

echo "================================================"
echo "Import complete!"
# 提示用户最后再跑一次 build_mirror 确保万无一失
echo "Running final consistency check..."
bash "$SCRIPT_DIR/build_mirror.sh"
