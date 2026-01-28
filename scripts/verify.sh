#!/bin/bash
set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
MOD_CACHE="$REPO_ROOT/pkg/mod"

echo "Verifying mirror consistency..."
echo "Using GOMODCACHE: $MOD_CACHE"

export GOMODCACHE="$MOD_CACHE"

# 校验依赖 hash
go mod verify

echo "Verification passed."
