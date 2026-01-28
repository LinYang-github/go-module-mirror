#!/bin/bash
set -e

if [ -z "$1" ]; then
    echo "Usage: $0 <package> [version]"
    echo "Example: $0 github.com/gin-gonic/gin v1.9.1"
    exit 1
fi

PACKAGE=$1
VERSION=${2:-latest}

# 获取仓库根目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
MOD_CACHE="$REPO_ROOT/pkg/mod"
BUILD_SCRIPT="$SCRIPT_DIR/build_mirror.sh"

echo "Adding dependency: $PACKAGE @ $VERSION"
echo "Using GOMODCACHE: $MOD_CACHE"

export GOMODCACHE="$MOD_CACHE"

# 添加依赖
go get "$PACKAGE@$VERSION"

# 整理 go.mod
go mod tidy

# 确保缓存完整
bash "$BUILD_SCRIPT"

echo "Dependency added successfully. Check go.mod and pkg/mod/."
