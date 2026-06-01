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
│   ├── purpose.md     ← 知识库方向声明（每次 ingest 前必读）
│   ├── overview.md    ← 知识库全局摘要（每次 ingest 后更新）
│   ├── reviews.md     ← 待审阅项队列（ingest 产生的待确认项）
│   ├── entities/      ← 实体页（人物、组织、项目、产品）
│   ├── concepts/      ← 概念页（技术概念、方法论、框架）
│   ├── sources/       ← 来源摘要页（每篇原始资料的精炼摘要）
│   ├── comparisons/   ← 对比分析页
│   ├── overviews/     ← 领域概览页
│   ├── queries/       ← 选题与分析页（开放问题、深度分析）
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
source_type: article | paper | book | note | video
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

### 选题与分析页 (queries/)

```yaml
---
title: 选题或问题标题
type: query
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: [source-page-1, source-page-2]
tags: [tag1, tag2]
status: open | resolved
---
```

正文结构：
- **问题**：要回答的核心问题
- **分析**：基于 wiki 内容的综合分析
- **结论**：当前判断（如已解决）
- **关联素材**：链接到相关 sources/entities/concepts
- **后续方向**：待进一步探索的点

## 操作流程

### Ingest（摄入）— 两阶段流程

摄入新资料时，必须分为**分析**和**生成**两个阶段执行，不可合并。

**准备**：读取 `wiki/purpose.md` 和 `wiki/overview.md`，理解知识库的方向和现有内容。

**阶段一：分析**

1. 确认资料已在 `raw/` 对应目录下（如不在，提醒用户放入）
2. 读取原始资料
3. 对照 `purpose.md` 和现有 `index.md`，产出结构化分析：
   - 关键实体：资料中涉及的人物、组织、项目
   - 关键概念：资料中涉及的技术概念、方法论
   - 与现有 wiki 的连接：哪些已有页面相关
   - 矛盾点：与现有 wiki 内容是否冲突
   - 新发现：资料中独特或值得深挖的点
4. 将分析结果暂存，进入阶段二

**阶段二：生成**

5. 在 `wiki/sources/` 创建摘要页，文件名格式：`YYYY-MM-DD-<slug>.md`
6. 识别资料中涉及的实体和概念
7. 更新相关的 `entities/` 页面——**必须使用合并逻辑**（见下文"页面合并规则"）
8. 更新相关的 `concepts/` 页面——同上
9. 如发现值得对比或综合分析的内容，创建 `comparisons/` 或 `overviews/` 页面
10. 如发现开放问题或有价值的分析，创建 `queries/` 页面
11. 更新 `wiki/overview.md`——反映知识库全局变化
12. 更新 `wiki/index.md`——在对应分类表中添加新条目
13. 追加 `wiki/log.md`——格式：`## [YYYY-MM-DD] ingest | <来源标题>`
14. 如有待确认项（矛盾、不确定信息），追加到 `wiki/reviews.md`

**长资料处理**：当原始资料很长（超过约 8000 字）时：
- 将资料分为多个逻辑段落（按标题或主题分割）
- 对每个段落分别执行阶段一（分析），累积跨段落的"全局摘要"
- 用全局摘要作为上下文，执行阶段二（生成）

### Batch Ingest（批量摄入）

当用户要求批量处理时：

1. 扫描 `raw/` 目录中的文件
2. 对比 `wiki/sources/` 已有条目，筛选出未处理的文件
3. 按来源类型和日期排序
4. 逐文件执行两阶段 Ingest 流程
5. 每处理完一个文件，立即更新 index.md 和 log.md
6. 处理完成后输出摘要：新增/更新了多少页面

### Query（查询）

当用户提问时：

1. 先读 `wiki/index.md` 和 `wiki/overview.md`，定位可能相关的页面
2. 读取相关页面内容
3. 如需更多上下文，参考 `wiki/sources/` 中的摘要或 `raw/` 中的原始资料
4. 综合回答，在回答中引用具体 wiki 页面路径
5. 如果回答产生了有价值的对比、分析或新发现，主动建议将其回写为新 wiki 页面（类型为 query 或 comparison）

### Lint（巡检）— 两层检查

巡检分为**结构化检查**和**语义检查**两层，先执行结构化再执行语义。

**结构化检查**（无需 LLM 深度推理，按规则检测）：

1. **frontmatter 完整性**：每个页面是否有 type、title、created、updated 字段，字段格式是否一致
2. **索引一致性**：index.md 中列出的页面是否都存在，实际存在的页面是否都在 index.md 中
3. **孤立页面**：哪些页面没有被任何其他页面链接
4. **断链检测**：wikilink 引用的目标页面是否存在（大小写不敏感匹配）
5. **孤岛页面**：哪些页面没有任何出站链接

**语义检查**（需要 LLM 推理）：

6. **矛盾检测**：不同页面间是否有矛盾描述
7. **过时信息**：是否有信息被较新来源推翻但未更新
8. **缺失页面**：被多次引用但没有独立页面的实体/概念
9. **内容建议**：基于 overview.md 中的方向，建议值得补充的知识

输出一份巡检报告，按严重程度分级（critical / warning / info），列出所有发现的问题和修复建议。

### Delete（删除来源）

当用户要求删除某个来源时：

1. 从 `raw/` 删除原始资料（提醒用户确认）
2. 删除 `wiki/sources/` 中对应的摘要页
3. 扫描所有 wiki 页面的 frontmatter `sources` 字段，找到引用了该来源的页面
4. **仅引用该来源的页面**：删除整个页面
5. **引用多个来源的页面**：从 `sources` 字段中移除该来源，更新正文中的相关引用
6. 清理 index.md 中已删除页面的条目
7. 清理其他页面中对已删除页面的 wikilink（替换为纯文本，保留别名）
8. 更新 `wiki/overview.md`
9. 追加 `wiki/log.md`——格式：`## [YYYY-MM-DD] delete | <来源标题>`

## 页面合并规则

当新来源涉及已有实体/概念页面时，**必须合并，绝不能覆盖**。合并规则：

### frontmatter 合并

- `sources` 字段：取并集（新增来源追加到已有列表）
- `tags` 字段：取并集（新增标签追加）
- `title`、`type`、`created`：**锁定字段，不可修改**（修改 title 会破坏 wikilink，修改 type 会破坏目录结构，created 是一次性时间戳）
- `updated`：更新为当前日期

### 正文合并

- 读取已有页面正文和新分析内容
- 将新信息**融入**已有正文结构中，而非简单追加
- 保留已有页面中的所有事实性陈述
- 新信息按已有结构的主题分类插入
- 如新信息与已有内容矛盾，保留两者并标注矛盾，同时追加到 `wiki/reviews.md`
- 合并后正文的长度应不少于合并前较长者的 70%（防止 LLM 意外截断丢失内容）

## 审阅队列

Ingest 和 Lint 过程中发现的待确认项，必须持久化到 `wiki/reviews.md`，而非仅输出到对话中。

审阅项格式：
```markdown
### [YYYY-MM-DD] 类型 | 标题

- **类型**：contradiction | missing-page | confirm | suggestion
- **描述**：具体描述待确认的问题
- **相关页面**：涉及的 wiki 页面链接
- **建议操作**：建议的处理方式
```

当后续操作使审阅项的条件不再成立时（如缺失页面已创建、矛盾已解决），自动从 reviews.md 中移除对应条目。

## 命名规范

- 来源摘要页：`YYYY-MM-DD-<slug>.md`，slug 使用小写 kebab-case，如 `2026-06-01-llm-wiki-karpathy.md`
- 实体页：`<name>.md`，如 `karpathy.md`、`openai.md`
- 概念页：`<concept>.md`，如 `rag.md`、`prompt-engineering.md`
- 对比页：`<a>-vs-<b>.md`，如 `rag-vs-wiki.md`
- 概览页：`<domain>.md`，如 `llm-app-patterns.md`
- 选题页：`YYYY-MM-DD-<topic-slug>.md`，如 `2026-06-01-rag-vs-wiki-deep-dive.md`

## 交叉引用格式

使用标准 Markdown 链接，路径相对于 wiki/ 根目录：

```markdown
参见 [[concepts/rag|RAG]] 概念页
详见 [[sources/2026-06-01-llm-wiki-karpathy|Karpathy: LLM Wiki]]
```

wikilink 目标匹配时，**必须大小写不敏感**，并将空格、连字符、下划线视为等价（即 `KV Cache` 匹配 `kv-cache`），避免因格式差异导致断链。

## 标签体系

使用小写 kebab-case 标签。可根据你的知识领域自定义，以下为参考：

- `llm` / `agent` / `prompt-engineering` — LLM 相关
- `architecture` / `design-pattern` — 软件架构
- `devops` / `ci-cd` — 工程实践
- `paper` / `tutorial` / `book` — 来源类型

## 路径安全

生成 wiki 页面时，文件路径必须满足：
- 位于 `wiki/` 目录下（禁止路径遍历，如 `../` 或绝对路径）
- 文件名仅包含小写字母、数字、连字符和点号
- 不允许覆盖 `wiki/index.md`、`wiki/log.md`、`wiki/purpose.md`、`wiki/overview.md`、`wiki/reviews.md`
