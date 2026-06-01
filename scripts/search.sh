#!/usr/bin/env bash
# qmd 搜索封装脚本
# 用法: ./scripts/search.sh "<查询词>" [limit]
# 前置条件: 安装 qmd (https://github.com/nicholasgasior/qmd)

set -euo pipefail

QUERY="${1:?用法: search.sh <查询词> [limit]}"
LIMIT="${2:-10}"
WIKI_DIR="$(cd "$(dirname "$0")/.." && pwd)/wiki"

if ! command -v qmd &>/dev/null; then
  echo "错误: qmd 未安装"
  echo "安装: pip install qmd 或参考 https://github.com/nicholasgasior/qmd"
  exit 1
fi

qmd search --path "$WIKI_DIR" --limit "$LIMIT" "$QUERY"
