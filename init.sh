#!/usr/bin/env bash
# LLM Wiki 初始化脚本
# 用法: bash init.sh
# 功能: 创建 wiki 目录结构和初始文件

set -euo pipefail

DATE=$(date +%Y-%m-%d)

echo "Initializing LLM Wiki..."

# 创建 wiki 目录结构
mkdir -p wiki/{entities,concepts,sources,comparisons,overviews,queries,tags}
mkdir -p raw/{articles,papers,books,notes,assets}

# 创建 .gitkeep 保持空目录
touch wiki/entities/.gitkeep
touch wiki/concepts/.gitkeep
touch wiki/sources/.gitkeep
touch wiki/comparisons/.gitkeep
touch wiki/overviews/.gitkeep
touch wiki/queries/.gitkeep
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

## 选题与分析 (Queries)

| 页面 | 摘要 | 日期 |
|------|------|------|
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
- 创建 index.md、log.md、purpose.md、overview.md
EOF

# 创建 purpose.md — 知识库方向声明
cat > wiki/purpose.md << EOF
---
title: 知识库方向
type: purpose
created: ${DATE}
updated: ${DATE}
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

# 初始化 Git（如尚未初始化）
if [ ! -d .git ]; then
    git init
    echo "Git repository initialized."
fi

echo ""
echo "LLM Wiki initialized! Next steps:"
echo "  1. cd into this directory"
echo "  2. Edit wiki/purpose.md to define your knowledge direction"
echo "  3. Place source files into raw/ subdirectories"
echo "  4. Start your LLM Agent and say 'ingest raw/articles/xxx.md'"
echo ""
echo "For Obsidian: Open this folder as a Vault in Obsidian."
