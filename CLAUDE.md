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
│   ├── synthesis/     ← 综合分析页（跨来源的结论性内容）
│   └── tags/          ← 标签聚合页（可选）
├── raw/               ← 原始资料（只读！不要修改）
│   ├── articles/      ← 网页文章
│   ├── papers/        ← PDF 论文
│   ├── books/         ← 书籍章节
│   ├── notes/         ← 个人笔记/播客笔记
│   └── assets/        ← 图片附件
├── .llm-wiki/         ← 框架内部状态（用户无需管理）
│   ├── ingest-cache.json  ← 已处理文件的哈希缓存
│   └── page-history/      ← 合并前的页面备份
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
related: [entity2, concept1]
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
related: [concept2, entity1]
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

### 综合分析页 (synthesis/)

```yaml
---
title: 综合分析标题
type: synthesis
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: [source-page-1, source-page-2, ...]
tags: [tag1, tag2]
confidence: high | medium | low
---
```

正文结构：
- **核心论点**：跨来源的综合结论
- **支持证据**：引用多个来源
- **反对证据**：与论点矛盾的信息（如有）
- **当前判断**：综合评估与置信度
- **待验证**：需要更多来源确认的点

## 来源身份标识

为防止不同目录下同名文件碰撞，来源摘要页的 slug 必须包含路径前缀：

**规则**：从 `raw/` 下的子目录路径生成 slug，用 `--` 连接路径层级。

示例：
- `raw/articles/attention.pdf` → 来源身份 `articles/attention` → slug `articles--attention`
- `raw/papers/attention.pdf` → 来源身份 `papers/attention` → slug `papers--attention`
- `raw/articles/llm-wiki-intro.md` → 来源身份 `articles/llm-wiki-intro` → slug `articles--llm-wiki-intro`

最终文件名格式：`YYYY-MM-DD-<slug>.md`，如 `2026-06-02-articles--attention.md`

frontmatter 中 `source_path` 字段保留完整的 `raw/` 相对路径，用于来源追踪。

## 操作流程

### Ingest（摄入）— 两阶段流程

摄入新资料时，必须分为**分析**和**生成**两个阶段执行，不可合并。

**准备**：
1. 读取 `wiki/purpose.md` 和 `wiki/overview.md`，理解知识库的方向和现有内容
2. 检查 ingest 缓存（见"缓存策略"），跳过已处理的文件

**阶段一：分析**

3. 确认资料已在 `raw/` 对应目录下（如不在，提醒用户放入）
4. 读取原始资料
5. 对照 `purpose.md` 和现有 `index.md`，产出结构化分析：
   - 关键实体：资料中涉及的人物、组织、项目
   - 关键概念：资料中涉及的技术概念、方法论
   - 与现有 wiki 的连接：哪些已有页面相关
   - 矛盾点：与现有 wiki 内容是否冲突
   - 新发现：资料中独特或值得深挖的点
6. 将分析结果暂存，进入阶段二

**阶段二：生成**

7. 使用结构化输出格式（见"结构化输出格式"），生成 `---FILE:---` 和 `---REVIEW:---` 块
8. 在 `wiki/sources/` 创建摘要页
9. 识别资料中涉及的实体和概念
10. 更新相关的 `entities/` 页面——**必须使用合并逻辑**（见"页面合并规则"）
11. 更新相关的 `concepts/` 页面——同上
12. 如发现值得对比或综合分析的内容，创建 `comparisons/`、`overviews/` 或 `synthesis/` 页面
13. 如发现开放问题或有价值的分析，创建 `queries/` 页面
14. 更新 `wiki/overview.md`——反映知识库全局变化（生成完整替换，而非增量追加）
15. 更新 `wiki/index.md`——在对应分类表中添加新条目
16. 追加 `wiki/log.md`——格式：`## [YYYY-MM-DD] ingest | <来源标题>`
17. 如有待确认项，输出 `---REVIEW:---` 块并追加到 `wiki/reviews.md`
18. 更新 ingest 缓存（见"缓存策略"）
19. 对所有生成的页面执行 sanitize 修正（见"LLM 输出修正"）

**长资料处理**：当原始资料很长（超过约 8000 字）时：
- **语义分块**：按标题层级分割，保持标题栈追踪（新 H2 清除 H3+ 栈）
- **块重叠**：相邻块之间保留 800-3000 字的重叠段落，在句子或段落边界处断开
- **全局摘要累积**：每个块分析后更新"全局摘要"，下一块分析时以上一块的全局摘要为上下文
- **断点续传**：长资料处理中断时，从已完成的最后一个块继续
- **生成阶段**：使用最终全局摘要 + 各块分析要点作为源上下文，而非原始全文

### Batch Ingest（批量摄入）

当用户要求批量处理时：

1. 扫描 `raw/` 目录中的文件
2. 对比 `wiki/sources/` 已有条目和 ingest 缓存，筛选出未处理的文件
3. 按来源类型和日期排序
4. 逐文件执行两阶段 Ingest 流程
5. 每处理完一个文件，立即更新 index.md 和 log.md
6. 处理完成后输出摘要：新增/更新了多少页面
7. 所有文件处理完成后，执行 review 自动清理（见"审阅队列自动清理"）

### Query（查询）

当用户提问时：

1. 先读 `wiki/index.md` 和 `wiki/overview.md`，定位可能相关的页面
2. 读取相关页面内容
3. 如需更多上下文，参考 `wiki/sources/` 中的摘要或 `raw/` 中的原始资料
4. 综合回答，在回答中引用具体 wiki 页面路径
5. 如果回答产生了有价值的对比、分析或新发现，主动建议将其回写为新 wiki 页面（类型为 query、comparison 或 synthesis）

### Lint（巡检）— 两层检查

巡检分为**结构化检查**和**语义检查**两层，先执行结构化再执行语义。

**结构化检查**（无需 LLM 深度推理，按规则检测，`scripts/lint.sh` 可辅助执行）：

1. **frontmatter 完整性**：每个页面是否有 type、title、created、updated 字段，字段格式是否一致
2. **索引一致性**：index.md 中列出的页面是否都存在，实际存在的页面是否都在 index.md 中
3. **孤立页面**：哪些页面没有被任何其他页面链接
4. **断链检测**：wikilink 引用的目标页面是否存在（使用 normalize 匹配，见"wikilink 规范化匹配"）
5. **孤岛页面**：哪些页面没有任何出站链接
6. **来源身份一致性**：sources/ 页面的文件名 slug 是否与 source_path 一致

**语义检查**（需要 LLM 推理）：

7. **矛盾检测**：不同页面间是否有矛盾描述
8. **过时信息**：是否有信息被较新来源推翻但未更新
9. **缺失页面**：被多次引用但没有独立页面的实体/概念
10. **内容建议**：基于 overview.md 中的方向，建议值得补充的知识

输出一份巡检报告，按严重程度分级（critical / warning / info），列出所有发现的问题和修复建议。

### Delete（删除来源）— 级联清理

当用户要求删除某个来源时：

1. 从 `raw/` 删除原始资料（提醒用户确认）
2. 删除 `wiki/sources/` 中对应的摘要页
3. 清除 ingest 缓存中该来源的条目
4. 扫描所有 wiki 页面的 frontmatter `sources` 字段，使用**来源身份精确匹配**（见下文）找到引用了该来源的页面
5. **仅引用该来源的页面**：将整个页面删除
6. **引用多个来源的页面**：从 `sources` 字段中移除该来源，更新正文中的相关引用
7. 对所有已删除页面，执行级联清理：
   - 从 `wiki/index.md` 中移除已删除页面的条目（使用 wikilink 精确匹配，防止子串误删）
   - 在其他页面中，将指向已删除页面的 wikilink 替换为纯文本（保留别名：`[[deleted|别名]]` → `别名`，`[[deleted]]` → `deleted`）
   - 从其他页面的 `related` 字段中移除已删除页面的引用
8. 更新 `wiki/overview.md`
9. 追加 `wiki/log.md`——格式：`## [YYYY-MM-DD] delete | <来源标题>`

**来源身份精确匹配**：匹配时使用来源身份标识（不含 `raw/` 前缀的相对路径），大小写不敏感。对于包含 `/` 的路径限定引用（如 `papers/attention`），只匹配完整身份，不匹配裸文件名。这防止 `config.yaml` 在一个项目文件夹中误匹配另一个项目文件夹的 `config.yaml`。

**wikilink 精确匹配**：清理 index.md 和 wikilink 时，必须使用完整 wikilink 目标匹配，而非子串匹配。删除 `ai.md` 不应影响 `[[OpenAI]]` 或 `[[AI Safety]]`。具体规则：匹配时提取 wikilink 的完整目标路径，normalize 后与已删除页面的 normalize key 比对。

## 结构化输出格式

Ingest 生成阶段必须使用以下结构化格式输出，禁止在块外输出任何内容：

### FILE 块

```
---FILE: wiki/relative/path/to/page.md---
(frontmatter)
---
(body content)
---END FILE---
```

规则：
- 第一个输出字符必须是 `-`（`---FILE:` 的开头），禁止任何前言或解释
- 每个块必须包含完整的 YAML frontmatter（`---` 开头和结尾）和正文
- 文件路径必须以 `wiki/` 开头
- 块与块之间可以有空行，但不可有非块内容

### REVIEW 块

```
---REVIEW: type | title---
描述：具体描述待确认的问题
页面：wiki/path/to/page1.md, wiki/path/to/page2.md
操作：建议的处理方式
---END REVIEW---
```

类型：`contradiction` | `missing-page` | `confirm` | `suggestion`

规则：
- REVIEW 块可以穿插在 FILE 块之间
- 每个 REVIEW 块的内容会追加到 `wiki/reviews.md`

## LLM 输出修正（Sanitize）

在将 LLM 生成的页面内容写入文件前，必须检测并修正以下 4 种常见损坏模式：

1. **代码块包裹**：整个页面被 ` ```yaml ... ``` ` 或 ` ```markdown ... ``` ` 包裹 → 剥离代码块标记
2. **frontmatter 前缀**：YAML 字段前出现 `frontmatter:` 前缀（如 `frontmatter:title: xxx`）→ 移除前缀
3. **缺失开头 `---`**：有结尾 `---` 但缺少开头 `---` → 补齐开头分隔符
4. **非法 YAML 数组**：`related: [[a]], [[b]]` → 修正为 `related: ["[[a]]", "[[b]]"]`

## 页面合并规则

当新来源涉及已有实体/概念/综合页面时，**必须合并，绝不能覆盖**。

### 合并前准备

在覆盖任何已有页面前，将当前内容备份到 `.llm-wiki/page-history/<sanitized-path>-<timestamp>.md`。

### frontmatter 合并（确定性，无需 LLM）

- `sources` 字段：取并集（新增来源追加到已有列表），大小写不敏感去重，保留首次出现的拼写
- `tags` 字段：同上
- `related` 字段：同上
- `title`、`type`、`created`：**锁定字段，不可修改**（修改 title 会破坏 wikilink，修改 type 会破坏目录结构，created 是一次性时间戳）
- `updated`：更新为当前日期

### 正文合并（LLM 辅助）

- 读取已有页面正文和新分析内容
- 将新信息**融入**已有正文结构中，而非简单追加
- 保留已有页面中的所有事实性陈述
- 新信息按已有结构的主题分类插入
- 如新信息与已有内容矛盾，保留两者并标注矛盾，同时追加到 `wiki/reviews.md`

### 合并完整性校验

- 合并后正文的长度应不少于合并前较长者的 70%（防止 LLM 意外截断丢失内容）
- 合并后的 frontmatter 必须是合法的 YAML
- 如校验失败，回退到：frontmatter 并集合并 + 保留已有正文，丢弃新正文，并在 log.md 中记录合并失败

### 快速路径

- 不存在已有页面 → 直接写入新内容
- 新旧内容字节级相同 → 跳过（保持引用稳定）
- frontmatter 数组合并后正文完全相同 → 跳过 LLM 合并，直接写入数组合并结果

## 缓存策略

### Ingest 缓存

维护 `.llm-wiki/ingest-cache.json`，记录已处理的源文件：

```json
{
  "entries": {
    "articles/attention.pdf": {
      "hash": "sha256-of-file-content",
      "timestamp": "2026-06-02T10:30:00Z",
      "filesWritten": [
        "wiki/sources/2026-06-02-articles--attention.md",
        "wiki/entities/transformer.md",
        "wiki/concepts/attention-mechanism.md"
      ]
    }
  }
}
```

**缓存命中**（跳过 ingest）的条件：
1. 源文件的 SHA-256 哈希与缓存中的 hash 一致
2. 缓存中 `filesWritten` 列出的所有文件仍然存在

**缓存失效**（重新 ingest）的情况：
- 源文件内容变更（哈希不匹配）
- 之前写入的任何 wiki 文件被删除（可能需要重新生成）

**缓存写入**：ingest 成功完成后（无写入失败时）才保存缓存条目。

**缓存清除**：删除来源时同步清除对应缓存条目。

## 审阅队列

Ingest 和 Lint 过程中发现的待确认项，必须持久化到 `wiki/reviews.md`，而非仅输出到对话中。

### 审阅项格式

```markdown
### [YYYY-MM-DD] 类型 | 标题

- **类型**：contradiction | missing-page | confirm | suggestion
- **描述**：具体描述待确认的问题
- **相关页面**：涉及的 wiki 页面链接
- **建议操作**：建议的处理方式
```

### 审阅项去重

添加新审阅项时，检查是否已存在相同 `(类型, 标题)` 的条目（normalize 后比对：去除前缀如"缺失页面:""Missing page:"、折叠空白、小写化）。如已存在，合并 `相关页面` 和 `建议操作`，保留较新的描述。

### 审阅队列自动清理

在 batch ingest 完成后，自动扫描 reviews.md 中的待审阅项：

**规则匹配（无需 LLM）**：
- `missing-page` 类型：如果相关页面已经创建 → 自动移除该审阅项
- `contradiction` 类型：如果相关页面内容已更新且矛盾已标注 → 自动移除

**LLM 判断（批量处理）**：
- 将剩余待审阅项的摘要（类型 + 标题 + 描述首句）批量发送给 LLM
- LLM 判断该问题是否仍然存在
- 不再存在的审阅项自动移除
- 保守策略：`confirm` 类型和需要人工判断的项默认保留

## wikilink 规范化匹配

所有 wikilink 目标匹配必须使用 normalize 后的 key 比对，规则：

1. 去除路径前缀（只保留最后一段文件名）
2. 去除 `.md` 后缀
3. 转为小写
4. 折叠空格、连字符、下划线（均视为等价）

示例：
- `[[KV Cache]]` → normalize key: `kvcache`
- `[[concepts/kv-cache]]` → normalize key: `kvcache`
- `[[kv_cache]]` → normalize key: `kvcache`

这三个互相匹配。

**匹配方式**：构建 `slugMap`（所有 wiki 页面的 normalize key → 实际文件路径 映射），用 normalize key 查找。

## 模板系统

项目支持领域专用 Schema，通过 `wiki/purpose.md` 中的 `template` 字段声明：

```yaml
template: general | research | reading | personal | business
```

### 通用模板 (general)

基础页面类型：entity、concept、source、comparison、query、synthesis、overview。

### 研究模板 (research)

额外目录：`wiki/thesis/`、`wiki/methodology/`、`wiki/findings/`

额外页面类型：
- **thesis**：frontmatter 增加 `confidence: high|medium|low`、`status: draft|refined|validated`
- **methodology**：研究方法描述页
- **finding**：frontmatter 增加 `source`、`confidence: high|medium|low`、`replicated: true|false`

### 阅读模板 (reading)

额外目录：`wiki/characters/`、`wiki/themes/`、`wiki/plot-threads/`、`wiki/chapters/`

额外页面类型：
- **character**：frontmatter 增加 `first_appearance`、`role: protagonist|antagonist|supporting|minor`
- **theme**：主题分析页
- **plot-thread**：情节线索追踪页
- **chapter**：frontmatter 增加 `chapter: N`、`pages: "xx-yy"`

### 个人成长模板 (personal)

额外目录：`wiki/goals/`、`wiki/habits/`、`wiki/reflections/`、`wiki/journal/`

额外页面类型：
- **goal**：frontmatter 增加 `target_date`、`status: active|achieved|abandoned`、`progress: 0-100`
- **habit**：frontmatter 增加 `frequency: daily|weekly|monthly`、`streak: N`、`status: active|paused`
- **reflection**：frontmatter 增加 `period: weekly|monthly|quarterly`

### 商业模板 (business)

额外目录：`wiki/meetings/`、`wiki/decisions/`、`wiki/projects/`、`wiki/stakeholders/`

额外页面类型：
- **meeting**：frontmatter 增加 `date`、`attendees: [list]`、`action_items: [list]`
- **decision**：frontmatter 增加 `status: proposed|accepted|deprecated`、`deciders: [list]`、`supersedes: prev-decision`
- **project**：frontmatter 增加 `status: planning|active|completed`、`owner`

Ingest 时，根据 `purpose.md` 中的 `template` 字段决定路由：模板定义的额外页面类型写入模板定义的目录，而非强制归入 `wiki/entities/` 或 `wiki/concepts/`。

## 命名规范

- 来源摘要页：`YYYY-MM-DD-<slug>.md`，slug 使用来源身份标识（含路径前缀），如 `2026-06-02-articles--attention.md`
- 实体页：`<name>.md`，如 `karpathy.md`、`openai.md`
- 概念页：`<concept>.md`，如 `rag.md`、`prompt-engineering.md`
- 对比页：`<a>-vs-<b>.md`，如 `rag-vs-wiki.md`
- 概览页：`<domain>.md`，如 `llm-app-patterns.md`
- 选题页：`YYYY-MM-DD-<topic-slug>.md`，如 `2026-06-01-rag-vs-wiki-deep-dive.md`
- 综合页：`<synthesis-topic>.md`，如 `llm-scaling-laws.md`

## 交叉引用格式

使用标准 Markdown 链接，路径相对于 wiki/ 根目录：

```markdown
参见 [[concepts/rag|RAG]] 概念页
详见 [[sources/2026-06-02-articles--llm-wiki-karpathy|Karpathy: LLM Wiki]]
```

wikilink 匹配规则见"wikilink 规范化匹配"。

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
- Windows 设备名检查：文件名不得为 `CON`、`PRN`、`AUX`、`NUL` 等
