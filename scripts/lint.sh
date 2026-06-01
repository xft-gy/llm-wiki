#!/usr/bin/env bash
# LLM Wiki 结构化巡检脚本
# 用法: ./scripts/lint.sh [--fix]
# 功能: 检查 wiki 页面的 frontmatter 完整性、索引一致性、孤立页面、断链

set -euo pipefail

WIKI_DIR="$(cd "$(dirname "$0")/.." && pwd)/wiki"
FIX_MODE=false
ISSUES=0

[[ "${1:-}" == "--fix" ]] && FIX_MODE=true

RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

log_critical() { echo -e "${RED}[CRITICAL]${NC} $1"; ((ISSUES++)); }
log_warning()  { echo -e "${YELLOW}[WARNING]${NC} $1"; ((ISSUES++)); }
log_info()     { echo -e "${GREEN}[INFO]${NC} $1"; }

echo "=== LLM Wiki 结构化巡检 ==="
echo "Wiki 目录: $WIKI_DIR"
echo ""

# ---- 1. Frontmatter 完整性检查 ----
echo "--- Frontmatter 完整性 ---"

check_frontmatter() {
  local file="$1"
  local relpath="${file#$WIKI_DIR/}"

  # 跳过特殊文件
  case "$relpath" in
    index.md|log.md|purpose.md|overview.md|reviews.md) return ;;
  esac

  local has_title=false has_type=false has_created=false has_updated=false

  while IFS= read -r line; do
    [[ "$line" == "---" ]] && continue
    [[ -z "$line" ]] && continue
    [[ "$line" =~ ^title: ]] && has_title=true
    [[ "$line" =~ ^type: ]] && has_type=true
    [[ "$line" =~ ^created: ]] && has_created=true
    [[ "$line" =~ ^updated: ]] && has_updated=true
  done < <(head -20 "$file")

  $has_title || log_critical "$relpath: 缺少 title 字段"
  $has_type || log_critical "$relpath: 缺少 type 字段"
  $has_created || log_warning "$relpath: 缺少 created 字段"
  $has_updated || log_warning "$relpath: 缺少 updated 字段"
}

for f in $(find "$WIKI_DIR" -name "*.md" -not -name ".gitkeep" -type f); do
  check_frontmatter "$f"
done

# ---- 2. 索引一致性检查 ----
echo ""
echo "--- 索引一致性 ---"

# 收集实际存在的 wiki 页面（不含特殊文件）
declare -A actual_pages
for f in $(find "$WIKI_DIR" -name "*.md" -not -name ".gitkeep" -type f); do
  relpath="${f#$WIKI_DIR/}"
  case "$relpath" in
    index.md|log.md|purpose.md|overview.md|reviews.md) continue ;;
  esac
  actual_pages["$relpath"]=1
done

# 从 index.md 中提取被索引的页面
if [[ -f "$WIKI_DIR/index.md" ]]; then
  declare -A indexed_pages
  while IFS= read -r line; do
    if [[ "$line" =~ \[\[([^]|]+) ]]; then
      ref="${BASH_REMATCH[1]}"
      indexed_pages["$ref"]=1
    fi
  done < "$WIKI_DIR/index.md"

  # 检查：索引中有但文件不存在
  for page in "${!indexed_pages[@]}"; do
    if [[ -z "${actual_pages[$page]:-}" ]]; then
      log_critical "index.md 引用了不存在的页面: $page"
    fi
  done

  # 检查：文件存在但索引中没有
  for page in "${!actual_pages[@]}"; do
    if [[ -z "${indexed_pages[$page]:-}" ]]; then
      log_warning "页面未被 index.md 索引: $page"
    fi
  done
fi

# ---- 3. 断链检测 ----
echo ""
echo "--- 断链检测 ---"

normalize_ref() {
  echo "$1" | tr '[:upper:]' '[:lower:]' | tr ' _' '--'
}

# 建立页面 slug 索引（大小写不敏感）
declare -A slug_index
for f in $(find "$WIKI_DIR" -name "*.md" -not -name ".gitkeep" -type f); do
  relpath="${f#$WIKI_DIR/}"
  base="${relpath%.md}"
  slug_index["$(normalize_ref "$base")"]="$relpath"
done

# 扫描所有 wikilink
for f in $(find "$WIKI_DIR" -name "*.md" -not -name ".gitkeep" -type f); do
  relpath="${f#$WIKI_DIR/}"
  while IFS= read -r line; do
    if [[ "$line" =~ \[\[([^]|]+) ]]; then
      ref="${BASH_REMATCH[1]}"
      norm_ref="$(normalize_ref "$ref")"
      if [[ -z "${slug_index[$norm_ref]:-}" ]]; then
        log_warning "$relpath 中的断链: [[$ref]]"
      fi
    fi
  done < "$f"
done

# ---- 4. 孤立页面检测 ----
echo ""
echo "--- 孤立页面检测 ---"

# 收集所有被引用的页面
declare -A referenced_pages
for f in $(find "$WIKI_DIR" -name "*.md" -not -name ".gitkeep" -type f); do
  while IFS= read -r line; do
    if [[ "$line" =~ \[\[([^]|]+) ]]; then
      ref="${BASH_REMATCH[1]}"
      norm_ref="$(normalize_ref "$ref")"
      referenced_pages["$norm_ref"]=1
    fi
  done < "$f"
done

for page in "${!actual_pages[@]}"; do
  norm_page="$(normalize_ref "$page")"
  if [[ -z "${referenced_pages[$norm_page]:-}" ]]; then
    log_info "孤立页面（无入站链接）: $page"
  fi
done

# ---- 汇总 ----
echo ""
echo "=== 巡检完成 ==="
echo "发现问题: $ISSUES"
[[ $ISSUES -gt 0 ]] && exit 1 || exit 0
