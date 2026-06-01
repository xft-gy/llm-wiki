#!/usr/bin/env bash
# LLM Wiki 搜索脚本
# 用法:
#   ./scripts/search.sh "<查询词>" [limit]          # 全文搜索
#   ./scripts/search.sh --tag <标签> [limit]         # 按标签搜索
#   ./scripts/search.sh --date <YYYY-MM-DD> [limit]  # 按日期搜索
# 优先使用 qmd，不可用时回退到 grep

set -euo pipefail

WIKI_DIR="$(cd "$(dirname "$0")/.." && pwd)/wiki"
LIMIT="10"

# 解析参数
MODE="fulltext"
QUERY=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --tag)
      MODE="tag"
      QUERY="${2:?--tag 需要标签参数}"
      shift 2
      ;;
    --date)
      MODE="date"
      QUERY="${2:?--date 需要日期参数}"
      shift 2
      ;;
    *)
      QUERY="$1"
      shift
      ;;
  esac
done

LIMIT="${1:-10}"

[[ -z "$QUERY" ]] && { echo "用法: search.sh <查询词> | --tag <标签> | --date <日期>"; exit 1; }

case "$MODE" in
  fulltext)
    if command -v qmd &>/dev/null; then
      qmd search --path "$WIKI_DIR" --limit "$LIMIT" "$QUERY"
    else
      echo "[grep fallback] 搜索: $QUERY"
      grep -rni --include="*.md" -l "$QUERY" "$WIKI_DIR" | head -"$LIMIT" | while read -r f; do
        relpath="${f#$WIKI_DIR/}"
        echo "  $relpath"
      done
    fi
    ;;
  tag)
    echo "[标签搜索] 标签: $QUERY"
    grep -rni --include="*.md" -l "tags:.*$QUERY" "$WIKI_DIR" | head -"$LIMIT" | while read -r f; do
      relpath="${f#$WIKI_DIR/}"
      echo "  $relpath"
    done
    ;;
  date)
    echo "[日期搜索] 日期: $QUERY"
    grep -rni --include="*.md" -l "created:.*$QUERY\|updated:.*$QUERY" "$WIKI_DIR" | head -"$LIMIT" | while read -r f; do
      relpath="${f#$WIKI_DIR/}"
      echo "  $relpath"
    done
    ;;
esac
