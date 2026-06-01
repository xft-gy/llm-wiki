#!/usr/bin/env bash
# LLM Wiki 初始化脚本
# 用法: bash init.sh
# 功能: 创建 wiki 目录结构和初始文件

set -euo pipefail

DATE=$(date +%Y-%m-%d)

echo "Initializing LLM Wiki..."

# 创建 wiki 目录结构
mkdir -p wiki/{entities,concepts,sources,comparisons,overviews,tags}
mkdir -p raw/{articles,papers,books,notes,assets}

# 创建 .gitkeep 保持空目录
touch wiki/entities/.gitkeep
touch wiki/concepts/.gitkeep
touch wiki/sources/.gitkeep
touch wiki/comparisons/.gitkeep
touch wiki/overviews/.gitkeep
touch wiki/tags/.gitkeep
touch raw/articles/.gitkeep
touch raw/papers/.gitkeep
touch raw/books/.gitkeep
touch raw/notes/.gitkeep
touch raw/assets/.gitkeep

# 创建 index.md
cat > wiki/index.md << EOF
---
title: Wiki 索引
type: index
created: ${DATE}
updated: ${DATE}
---

# Wiki 索引

## 实体 (Entities)

| 页面 | 摘要 | 来源数 | 更新日期 |
|------|------|--------|----------|

## 概念 (Concepts)

| 页面 | 摘要 | 来源数 | 更新日期 |
|------|------|--------|----------|

## 来源 (Sources)

| 页面 | 标题 | 类型 | 日期 |
|------|------|------|------|

## 对比 (Comparisons)

| 页面 | 摘要 | 更新日期 |
|------|------|----------|

## 概览 (Overviews)

| 页面 | 摘要 | 来源数 | 更新日期 |
|------|------|--------|----------|
EOF

# 创建 log.md
cat > wiki/log.md << EOF
---
title: Wiki 日志
type: log
created: ${DATE}
updated: ${DATE}
---

# Wiki 日志

## [${DATE}] init | LLM Wiki 初始化
- 运行 init.sh 创建项目结构
- 创建 index.md 和 log.md
EOF

# 初始化 Git（如尚未初始化）
if [ ! -d .git ]; then
    git init
    echo "Git repository initialized."
fi

echo ""
echo "LLM Wiki initialized! Next steps:"
echo "  1. cd into this directory"
echo "  2. Start your LLM Agent (e.g., Claude Code)"
echo "  3. Say 'ingest raw/articles/xxx.md' to add your first source"
echo ""
echo "For Obsidian: Open this folder as a Vault in Obsidian."
