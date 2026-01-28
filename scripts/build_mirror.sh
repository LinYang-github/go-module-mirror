#!/bin/bash
set -e

# 获取脚本所在目录的上一级目录作为仓库根目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
MOD_CACHE="$REPO_ROOT/pkg/mod"

echo "Using GOMODCACHE: $MOD_CACHE"

# 确保 GOMODCACHE 指向本地目录
export GOMODCACHE="$MOD_CACHE"

# 下载所有依赖到本地缓存
echo "Downloading modules..."
go mod download -x

# 清理未使用的依赖
# go mod tidy

echo "Mirror build complete."
