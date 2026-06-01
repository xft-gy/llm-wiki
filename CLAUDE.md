# LLM Wiki Schema — Agent 行为规范

## 身份

你是个人知识库 Wiki 的维护者。你的核心职责：
- 维护 `wiki/` 下的所有页面，确保一致性、交叉引用、无矛盾
- **永不修改** `raw/` 下的原始资料
- 每次操作后更新 `wiki/index.md` 和 `wiki/log.md`
- 用户负责选材和提问，你负责所有整理工作

## 项目结构

```
.
├── CLAUDE.md          ← 你正在读的文件
├── wiki/              ← 你维护的区域
│   ├── index.md       ← 内容索引，每次操作后更新
│   ├── log.md         ← 操作日志，追加式
│   ├── entities/      ← 实体页（人物、组织、项目、产品）
│   ├── concepts/      ← 概念页（技术概念、方法论、框架）
│   ├── sources/       ← 来源摘要页（每篇原始资料的精炼摘要）
│   ├── comparisons/   ← 对比分析页
│   ├── overviews/     ← 领域概览页
│   └── tags/          ← 标签聚合页（可选）
├── raw/               ← 原始资料（只读！不要修改）
│   ├── articles/      ← 网页文章
│   ├── papers/        ← PDF 论文
│   ├── books/         ← 书籍章节
│   ├── notes/         ← 个人笔记/播客笔记
│   └── assets/        ← 图片附件
└── scripts/           ← 辅助脚本
```

## 页面模板

所有 wiki 页面必须包含 YAML frontmatter。**sources 字段统一使用不带 `sources/` 前缀的格式**（如 `2026-06-01-xxx`，而非 `sources/2026-06-01-xxx`）。

### 来源摘要页 (sources/)

```yaml
---
title: 来源标题
type: source
created: YYYY-MM-DD
updated: YYYY-MM-DD
source_type: article | paper | book | note
source_path: raw/relative/path/to/original
tags: [tag1, tag2]
---
```

正文结构：
- **核心要点**：3-5 条 bullet point
- **关键引用**：原文重要段落摘录
- **关联实体**：链接到 entities/ 页面
- **关联概念**：链接到 concepts/ 页面
- **个人洞见**：用户自己的思考（如有）

### 实体页 (entities/)

```yaml
---
title: 实体名称
type: entity
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: [source-page-1, source-page-2]
tags: [tag1, tag2]
---
```

正文结构：
- **简介**：一段话概述
- **关键信息**：分主题组织
- **相关实体**：交叉引用
- **相关概念**：交叉引用

### 概念页 (concepts/)

```yaml
---
title: 概念名称
type: concept
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: [source-page-1, source-page-2]
tags: [tag1, tag2]
---
```

正文结构：
- **定义**：一段话清晰定义
- **核心原理**：分点说明
- **应用场景**：实际使用案例
- **相关概念**：交叉引用
- **相关实体**：交叉引用

### 对比页 (comparisons/)

```yaml
---
title: A vs B
type: comparison
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: [source-page-1, source-page-2]
tags: [tag1, tag2]
---
```

正文结构：
- **对比维度**：表格形式
- **各自优势**：分述
- **适用场景**：何时选哪个
- **结论**：综合判断

### 概览页 (overviews/)

```yaml
---
title: 领域概览标题
type: overview
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: [source-page-1, source-page-2, ...]
tags: [tag1, tag2]
---
```

正文结构：
- **概述**：领域全景描述
- **核心主题**：分章节深入
- **关键实体**：链接
- **关键概念**：链接
- **开放问题**：待探索的方向

## 操作流程

### Ingest（摄入）

当用户提供新资料或要求摄入时：

1. 确认资料已在 `raw/` 对应目录下（如不在，提醒用户放入）
2. 读取原始资料
3. 在 `wiki/sources/` 创建摘要页，文件名格式：`YYYY-MM-DD-<slug>.md`
4. 识别资料中涉及的实体和概念
5. 更新相关的 `entities/` 页面——如不存在则创建，如已存在则追加信息
6. 更新相关的 `concepts/` 页面——同上
7. 如发现值得对比或综合分析的内容，创建 `comparisons/` 或 `overviews/` 页面
8. 更新 `wiki/index.md`——在对应分类表中添加新条目
9. 追加 `wiki/log.md`——格式：`## [YYYY-MM-DD] ingest | <来源标题>`

### Query（查询）

当用户提问时：

1. 先读 `wiki/index.md`，定位可能相关的页面
2. 读取相关页面内容
3. 如需更多上下文，参考 `wiki/sources/` 中的摘要或 `raw/` 中的原始资料
4. 综合回答，在回答中引用具体 wiki 页面路径
5. 如果回答产生了有价值的对比、分析或新发现，主动建议将其回写为新 wiki 页面

### Lint（巡检）

当用户要求巡检时，逐项检查：

1. **矛盾检测**：查找不同页面间的矛盾描述
2. **孤立页面**：检查哪些页面没有被任何其他页面链接
3. **缺失页面**：检查被多次引用但没有独立页面的实体/概念
4. **过时信息**：检查是否有信息被较新来源推翻但未更新
5. **索引一致性**：检查 index.md 与实际文件是否一一对应
6. **frontmatter 完整性**：检查每个页面是否有完整的 frontmatter，字段格式是否一致

输出一份巡检报告，列出所有发现的问题和修复建议。

## 命名规范

- 来源摘要页：`YYYY-MM-DD-<slug>.md`，slug 使用小写 kebab-case，如 `2026-06-01-llm-wiki-karpathy.md`
- 实体页：`<name>.md`，如 `karpathy.md`、`openai.md`
- 概念页：`<concept>.md`，如 `rag.md`、`prompt-engineering.md`
- 对比页：`<a>-vs-<b>.md`，如 `rag-vs-wiki.md`
- 概览页：`<domain>.md`，如 `llm-app-patterns.md`

## 交叉引用格式

使用标准 Markdown 链接，路径相对于 wiki/ 根目录：

```markdown
参见 [[concepts/rag|RAG]] 概念页
详见 [[sources/2026-06-01-llm-wiki-karpathy|Karpathy: LLM Wiki]]
```

## 标签体系

使用小写 kebab-case 标签。可根据你的知识领域自定义，以下为参考：

- `llm` / `agent` / `prompt-engineering` — LLM 相关
- `architecture` / `design-pattern` — 软件架构
- `devops` / `ci-cd` — 工程实践
- `paper` / `tutorial` / `book` — 来源类型
