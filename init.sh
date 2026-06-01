#!/usr/bin/env bash
# LLM Wiki 初始化脚本
# 用法: bash init.sh [--template general|research|reading|personal|business]
# 功能: 创建 wiki 目录结构和初始文件

set -euo pipefail

DATE=$(date +%Y-%m-%d)
TEMPLATE="general"

# 解析 --template 参数
while [[ $# -gt 0 ]]; do
  case "$1" in
    --template)
      TEMPLATE="${2:?--template 需要模板名称参数}"
      shift 2
      ;;
    *)
      TEMPLATE="$1"
      shift
      ;;
  esac
done

echo "Initializing LLM Wiki (template: $TEMPLATE)..."

# 创建 wiki 目录结构（基础目录）
mkdir -p wiki/{entities,concepts,sources,comparisons,overviews,queries,synthesis,tags}
mkdir -p raw/{articles,papers,books,notes,assets}
mkdir -p .llm-wiki/page-history

# 创建 .gitkeep 保持空目录
touch wiki/entities/.gitkeep
touch wiki/concepts/.gitkeep
touch wiki/sources/.gitkeep
touch wiki/comparisons/.gitkeep
touch wiki/overviews/.gitkeep
touch wiki/queries/.gitkeep
touch wiki/synthesis/.gitkeep
touch wiki/tags/.gitkeep
touch raw/articles/.gitkeep
touch raw/papers/.gitkeep
touch raw/books/.gitkeep
touch raw/notes/.gitkeep
touch raw/assets/.gitkeep

# 根据模板创建额外目录
case "$TEMPLATE" in
  research)
    mkdir -p wiki/{thesis,methodology,findings}
    touch wiki/thesis/.gitkeep wiki/methodology/.gitkeep wiki/findings/.gitkeep
    ;;
  reading)
    mkdir -p wiki/{characters,themes,plot-threads,chapters}
    touch wiki/characters/.gitkeep wiki/themes/.gitkeep wiki/plot-threads/.gitkeep wiki/chapters/.gitkeep
    ;;
  personal)
    mkdir -p wiki/{goals,habits,reflections,journal}
    touch wiki/goals/.gitkeep wiki/habits/.gitkeep wiki/reflections/.gitkeep wiki/journal/.gitkeep
    ;;
  business)
    mkdir -p wiki/{meetings,decisions,projects,stakeholders}
    touch wiki/meetings/.gitkeep wiki/decisions/.gitkeep wiki/projects/.gitkeep wiki/stakeholders/.gitkeep
    ;;
esac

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

## 选题与分析 (Queries)

| 页面 | 摘要 | 日期 |
|------|------|------|

## 综合分析 (Synthesis)

| 页面 | 摘要 | 来源数 | 更新日期 |
|------|------|--------|----------|
EOF

# 根据模板追加额外分类到 index.md
case "$TEMPLATE" in
  research)
    cat >> wiki/index.md << EOF

## 论点 (Thesis)

| 页面 | 置信度 | 状态 | 更新日期 |
|------|--------|------|----------|

## 方法论 (Methodology)

| 页面 | 摘要 | 更新日期 |
|------|------|----------|

## 发现 (Findings)

| 页面 | 置信度 | 可复现 | 更新日期 |
|------|--------|--------|----------|
EOF
    ;;
  reading)
    cat >> wiki/index.md << EOF

## 角色 (Characters)

| 页面 | 角色 | 首次出现 |
|------|------|----------|

## 主题 (Themes)

| 页面 | 摘要 | 更新日期 |
|------|------|----------|

## 情节线索 (Plot Threads)

| 页面 | 摘要 | 更新日期 |
|------|------|----------|

## 章节 (Chapters)

| 页面 | 章节 | 页码 |
|------|------|------|
EOF
    ;;
  personal)
    cat >> wiki/index.md << EOF

## 目标 (Goals)

| 页面 | 目标日期 | 进度 | 状态 |
|------|----------|------|------|

## 习惯 (Habits)

| 页面 | 频率 | 连续天数 | 状态 |
|------|------|----------|------|

## 反思 (Reflections)

| 页面 | 周期 | 日期 |
|------|------|------|

## 日记 (Journal)

| 页面 | 日期 |
|------|------|
EOF
    ;;
  business)
    cat >> wiki/index.md << EOF

## 会议 (Meetings)

| 页面 | 日期 | 参与者 | 待办 |
|------|------|--------|------|

## 决策 (Decisions)

| 页面 | 状态 | 决策者 | 替代 |
|------|------|--------|------|

## 项目 (Projects)

| 页面 | 负责人 | 状态 | 更新日期 |
|------|--------|------|----------|

## 利益相关者 (Stakeholders)

| 页面 | 摘要 | 更新日期 |
|------|------|----------|
EOF
    ;;
esac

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
- 模板: ${TEMPLATE}
- 创建 index.md、log.md、purpose.md、overview.md、reviews.md
EOF

# 创建 purpose.md — 知识库方向声明
cat > wiki/purpose.md << EOF
---
title: 知识库方向
type: purpose
created: ${DATE}
updated: ${DATE}
template: ${TEMPLATE}
---

# 知识库方向

## 核心关注领域

- （填写你主要关注的知识领域）

## 关键问题

- （填写你希望通过知识库回答的核心问题）

## 当前论点

- （填写你当前的认知立场，随知识积累更新）

## 选题方向

- （填写你感兴趣的创作方向）
EOF

# 创建 overview.md — 知识库全局摘要
cat > wiki/overview.md << EOF
---
title: 知识库概览
type: overview
created: ${DATE}
updated: ${DATE}
sources: []
tags: [overview]
---

# 知识库概览

## 核心主题

（待 ingest 后自动更新）

## 知识现状

- 当前来源数：0
- 实体页数：0
- 概念页数：0

## 知识缺口

（待 lint 后补充）

## 待探索方向

（待 ingest 积累后更新）
EOF

# 创建 reviews.md — 审阅队列
cat > wiki/reviews.md << EOF
---
title: 待审阅项
type: reviews
created: ${DATE}
updated: ${DATE}
---

# 待审阅项

<!-- Ingest 过程中产生的待确认项会追加到此处 -->

<!-- 格式：### [YYYY-MM-DD] 类型 | 标题 -->

<!-- 类型：contradiction | missing-page | confirm | suggestion -->
EOF

# 创建 ingest 缓存文件
cat > .llm-wiki/ingest-cache.json << EOF
{
  "entries": {}
}
EOF

# 创建 .gitignore 条目
if ! grep -q ".llm-wiki/" .gitignore 2>/dev/null; then
  echo ".llm-wiki/" >> .gitignore
fi

# 初始化 Git（如尚未初始化）
if [ ! -d .git ]; then
    git init
    echo "Git repository initialized."
fi

echo ""
echo "LLM Wiki initialized! (template: $TEMPLATE)"
echo ""
echo "Next steps:"
echo "  1. cd into this directory"
echo "  2. Edit wiki/purpose.md to define your knowledge direction"
echo "  3. Place source files into raw/ subdirectories"
echo "  4. Start your LLM Agent and say 'ingest raw/articles/xxx.md'"
echo ""
echo "Available templates: general, research, reading, personal, business"
echo "  Usage: bash init.sh --template research"
echo ""
echo "For Obsidian: Open this folder as a Vault in Obsidian."
