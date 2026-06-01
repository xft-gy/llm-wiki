#!/usr/bin/env bash
# LLM Wiki 结构化巡检脚本
# 用法: ./scripts/lint.sh [--fix]
# 功能: 检查 wiki 页面的 frontmatter 完整性、索引一致性、孤立页面、断链、来源身份一致性

set -euo pipefail

WIKI_DIR="${WIKI_DIR:-$(cd "$(dirname "$0")/.." && pwd)/wiki}"
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
FIX_MODE=false
ISSUES=0
WARNINGS=0
INFOS=0

[[ "${1:-}" == "--fix" ]] && FIX_MODE=true

RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'

log_critical() { echo -e "${RED}[CRITICAL]${NC} $1"; ((ISSUES++)); }
log_warning()  { echo -e "${YELLOW}[WARNING]${NC} $1"; ((WARNINGS++)); }
log_info()     { echo -e "${CYAN}[INFO]${NC} $1"; ((INFOS++)); }

# normalize 函数：折叠大小写、空格、连字符、下划线
normalize_key() {
  echo "$1" | tr '[:upper:]' '[:lower:]' | tr ' _' '--' | sed 's/\.md$//' | sed 's/.*\///'
}

echo "=== LLM Wiki 结构化巡检 ==="
echo "Wiki 目录: $WIKI_DIR"
echo ""

# ---- 1. Frontmatter 完整性检查 ----
echo "--- 1. Frontmatter 完整性 ---"

check_frontmatter() {
  local file="$1"
  local relpath="${file#$WIKI_DIR/}"

  # 跳过特殊文件
  case "$relpath" in
    index.md|log.md|purpose.md|overview.md|reviews.md) return ;;
  esac

  local has_title=false has_type=false has_created=false has_updated=false
  local in_frontmatter=false line_count=0

  while IFS= read -r line; do
    ((line_count++)) || true
    [[ $line_count -gt 20 ]] && break

    if [[ "$line" == "---" ]]; then
      if $in_frontmatter; then
        break
      else
        in_frontmatter=true
        continue
      fi
    fi

    $in_frontmatter || continue

    [[ "$line" =~ ^title: ]] && has_title=true
    [[ "$line" =~ ^type: ]] && has_type=true
    [[ "$line" =~ ^created: ]] && has_created=true
    [[ "$line" =~ ^updated: ]] && has_updated=true
  done < "$file"

  $has_title || log_critical "$relpath: 缺少 title 字段"
  $has_type || log_critical "$relpath: 缺少 type 字段"
  $has_created || log_warning "$relpath: 缺少 created 字段"
  $has_updated || log_warning "$relpath: 缺少 updated 字段"

  # 检查锁定字段在已有页面中是否被意外修改（与文件名对比）
  if $has_title; then
    local title_value
    title_value=$(grep '^title:' "$file" | head -1 | sed 's/^title:\s*//')
    local basename_no_ext
    basename_no_ext=$(basename "$relpath" .md)
    # 来源页标题不强制与文件名一致（因为日期前缀）
    if [[ "$relpath" != sources/* ]]; then
      local norm_title norm_basename
      norm_title=$(normalize_key "$title_value")
      norm_basename=$(normalize_key "$basename_no_ext")
      # 如果 title 与文件名完全不一致，提示
      if [[ "$norm_title" != "$norm_basename" ]] && [[ -n "$norm_title" ]] && [[ -n "$norm_basename" ]]; then
        log_info "$relpath: title ($title_value) 与文件名 ($basename_no_ext) 不一致，确认是否影响 wikilink"
      fi
    fi
  fi
}

for f in $(find "$WIKI_DIR" -name "*.md" -not -name ".gitkeep" -type f 2>/dev/null); do
  check_frontmatter "$f"
done

# ---- 2. 索引一致性检查 ----
echo ""
echo "--- 2. 索引一致性 ---"

# 收集实际存在的 wiki 页面（不含特殊文件）
declare -A actual_pages
for f in $(find "$WIKI_DIR" -name "*.md" -not -name ".gitkeep" -type f 2>/dev/null); do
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
echo "--- 3. 断链检测 ---"

# 建立页面 slug 索引（normalize 匹配）
declare -A slug_index
for f in $(find "$WIKI_DIR" -name "*.md" -not -name ".gitkeep" -type f 2>/dev/null); do
  relpath="${f#$WIKI_DIR/}"
  base="${relpath%.md}"
  # 完整路径 normalize
  norm_full=$(echo "$base" | tr '[:upper:]' '[:lower:]' | tr ' _' '--')
  slug_index["$norm_full"]="$relpath"
  # 仅文件名 normalize
  norm_base=$(normalize_key "$base")
  slug_index["$norm_base"]="$relpath"
done

# 扫描所有 wikilink
for f in $(find "$WIKI_DIR" -name "*.md" -not -name ".gitkeep" -type f 2>/dev/null); do
  relpath="${f#$WIKI_DIR/}"
  while IFS= read -r line; do
    if [[ "$line" =~ \[\[([^]|]+) ]]; then
      ref="${BASH_REMATCH[1]}"
      norm_ref=$(echo "$ref" | tr '[:upper:]' '[:lower:]' | tr ' _' '--')
      if [[ -z "${slug_index[$norm_ref]:-}" ]]; then
        log_warning "$relpath 中的断链: [[$ref]]"
      fi
    fi
  done < "$f"
done

# ---- 4. 孤立页面检测 ----
echo ""
echo "--- 4. 孤立页面检测 ---"

# 收集所有被引用的页面（normalize key）
declare -A referenced_pages
for f in $(find "$WIKI_DIR" -name "*.md" -not -name ".gitkeep" -type f 2>/dev/null); do
  while IFS= read -r line; do
    if [[ "$line" =~ \[\[([^]|]+) ]]; then
      ref="${BASH_REMATCH[1]}"
      norm_ref=$(normalize_key "$ref")
      referenced_pages["$norm_ref"]=1
    fi
  done < "$f"
done

for page in "${!actual_pages[@]}"; do
  norm_page=$(normalize_key "$page")
  if [[ -z "${referenced_pages[$norm_page]:-}" ]]; then
    log_info "孤立页面（无入站链接）: $page"
  fi
done

# ---- 5. 孤岛页面检测 ----
echo ""
echo "--- 5. 孤岛页面检测 ---"

for f in $(find "$WIKI_DIR" -name "*.md" -not -name ".gitkeep" -type f 2>/dev/null); do
  relpath="${f#$WIKI_DIR/}"
  case "$relpath" in
    index.md|log.md|purpose.md|overview.md|reviews.md) continue ;;
  esac
  has_outlinks=false
  while IFS= read -r line; do
    if [[ "$line" =~ \[\[ ]]; then
      has_outlinks=true
      break
    fi
  done < "$f"
  if ! $has_outlinks; then
    log_info "孤岛页面（无出站链接）: $relpath"
  fi
done

# ---- 6. 来源身份一致性检查 ----
echo ""
echo "--- 6. 来源身份一致性 ---"

for f in $(find "$WIKI_DIR/sources" -name "*.md" -not -name ".gitkeep" -type f 2>/dev/null); do
  relpath="${f#$WIKI_DIR/}"
  basename_file=$(basename "$relpath" .md)

  # 从 frontmatter 提取 source_path
  local source_path=""
  while IFS= read -r line; do
    if [[ "$line" =~ ^source_path:\s*(.+)$ ]]; then
      source_path="${BASH_REMATCH[1]}"
      break
    fi
  done < <(head -20 "$f")

  if [[ -n "$source_path" ]]; then
    # 计算期望的 slug（从 source_path 提取来源身份）
    # source_path 格式: raw/articles/xxx.pdf → 身份: articles/xxx → slug: articles--xxx
    identity="${source_path#raw/}"
    identity="${identity%.*}"  # 去扩展名
    expected_slug=$(echo "$identity" | tr '/' '--' | tr '[:upper:]' '[:lower:]')

    # 检查文件名是否包含期望 slug（允许有日期前缀）
    if [[ "$basename_file" != *"$expected_slug"* ]]; then
      log_warning "$relpath: 文件名 slug 与 source_path 不一致 (期望含: $expected_slug, 实际: $basename_file)"
    fi
  fi
done

# ---- 7. Ingest 缓存一致性 ----
echo ""
echo "--- 7. Ingest 缓存一致性 ---"

CACHE_FILE="$PROJECT_DIR/.llm-wiki/ingest-cache.json"
if [[ -f "$CACHE_FILE" ]]; then
  # 检查缓存中记录的文件是否都存在
  while IFS= read -r line; do
    if [[ "$line" =~ '"(wiki/[^"]+)"' ]]; then
      cached_file="${BASH_REMATCH[1]}"
      if [[ ! -f "$PROJECT_DIR/$cached_file" ]]; then
        log_warning "缓存引用的文件不存在: $cached_file（缓存可能过期）"
      fi
    fi
  done < "$CACHE_FILE"
fi

# ---- 汇总 ----
echo ""
echo "=== 巡检完成 ==="
TOTAL=$((ISSUES + WARNINGS + INFOS))
echo "CRITICAL: $ISSUES | WARNING: $WARNINGS | INFO: $INFOS | 总计: $TOTAL"
[[ $ISSUES -gt 0 ]] && exit 1 || exit 0
