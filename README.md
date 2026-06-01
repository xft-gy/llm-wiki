# LLM Wiki — 个人知识库框架

基于 [Karpathy 的 LLM Wiki 模式](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f)，用 LLM Agent 持续维护结构化个人知识库，替代传统 RAG 的"每次重新检索"模式，让知识编译一次、持续累积。

> "Obsidian 是 IDE，LLM 是程序员，Wiki 是代码库。"

## 快速开始

```bash
# 1. Clone
git clone https://github.com/xft-gy/llm-wiki.git
cd llm-wiki

# 2. 初始化
bash init.sh

# 3. 编辑知识库方向
# 修改 wiki/purpose.md，定义你的关注领域和核心问题

# 4. 启动 Agent，开始使用
# Claude Code: cd 进目录后 CLAUDE.md 自动加载
# 其他 Agent: 将 CLAUDE.md 内容作为系统提示
```

## 目录结构

```
.
├── CLAUDE.md              # Agent 行为规范（Schema）
├── init.sh                # 一键初始化脚本
├── README.md              # 本文件
├── .gitignore
├── docs/
│   └── obsidian-setup.md  # Obsidian 配置指南
├── scripts/
│   ├── search.sh          # 搜索（支持 qmd + grep fallback + 标签/日期搜索）
│   └── lint.sh            # 结构化巡检（frontmatter、断链、索引一致性）
├── wiki/                  # [Agent 维护] 知识页面
│   ├── index.md           # 内容索引
│   ├── log.md             # 操作日志
│   ├── purpose.md         # 知识库方向声明
│   ├── overview.md        # 知识库全局摘要
│   ├── reviews.md         # 待审阅项队列
│   ├── entities/          # 实体页（人物、组织、项目）
│   ├── concepts/          # 概念页（技术概念、方法论）
│   ├── sources/           # 来源摘要页
│   ├── comparisons/       # 对比分析页
│   ├── overviews/         # 领域概览页
│   ├── queries/           # 选题与分析页
│   └── tags/              # 标签聚合页
└── raw/                   # [只读] 原始资料
    ├── articles/          # 网页文章
    ├── papers/            # PDF 论文
    ├── books/             # 书籍章节
    ├── notes/             # 个人笔记
    └── assets/            # 图片附件
```

## 五种操作

### Ingest（摄入）— 两阶段流程

将原始资料放入 `raw/`，然后告诉 Agent：

> 摄入 raw/articles/xxx.md

Agent 自动执行两阶段处理：
1. **分析阶段**：识别实体、概念、与现有 wiki 的连接、矛盾点
2. **生成阶段**：创建摘要页 → 更新实体/概念页（合并非覆盖）→ 更新概览 → 更新索引 → 追加日志

一个来源可能影响 10-15 个 wiki 页面。

### Batch Ingest（批量摄入）

> 批量摄入 raw/ 中所有未处理的资料

Agent 自动扫描 raw/ 目录，逐文件执行两阶段 Ingest。

### Query（查询）

直接提问：

> RAG 和 LLM Wiki 各自的优缺点是什么？

Agent 自动：读索引和概览定位 → 读相关页面 → 综合回答 → 如有新发现建议回写。

### Lint（巡检）— 两层检查

> 巡检 Wiki

**结构化检查**（`scripts/lint.sh` 可辅助）：frontmatter 完整性、索引一致性、孤立页面、断链检测。

**语义检查**（LLM 推理）：矛盾检测、过时信息、缺失页面、内容建议。

### Delete（删除来源）

> 删除来源 raw/articles/xxx.md

Agent 自动：删除摘要页 → 清理引用该来源的页面（仅单来源的页面删除，多来源的页面合并移除）→ 清理断链 → 更新索引和概览。

## 三层架构

| 层 | 职责 | 读写权限 |
|---|---|---|
| **raw/** | 原始资料，不可变 | 用户管理，Agent 只读 |
| **wiki/** | Agent 编译的知识页面 | Agent 写，用户读 |
| **CLAUDE.md** | Agent 行为规范 | 用户与 Agent 共同迭代 |

## 核心设计

### 页面合并（非覆盖）

当新来源涉及已有页面时，Agent **合并而非覆盖**：
- `sources`/`tags` 字段取并集
- `title`/`type`/`created` 锁定不可修改
- 正文融入已有结构，保留所有事实性陈述

### 审阅队列

Ingest 中发现的待确认项（矛盾、不确定信息）持久化到 `wiki/reviews.md`，而非丢失在对话中。条件变化时自动清理。

### 知识库方向

`wiki/purpose.md` 定义关注领域和核心问题，Agent 每次 ingest 前读取，确保内容与方向一致。`wiki/overview.md` 每次 ingest 后自动更新，反映知识库全局状态。

## 工具脚本

```bash
# 搜索（优先 qmd，回退 grep）
./scripts/search.sh "prompt engineering"
./scripts/search.sh --tag llm
./scripts/search.sh --date 2026-06-01

# 结构化巡检
./scripts/lint.sh
```

## 与 Obsidian 配合

1. 用 Obsidian 打开项目目录作为 Vault
2. 安装 Web Clipper 插件，一键抓取网页到 `raw/articles/`
3. 用 Graph View 可视化知识图谱
4. 详见 [docs/obsidian-setup.md](docs/obsidian-setup.md)

## 自定义

- **知识库方向**：编辑 `wiki/purpose.md`，定义你的关注领域
- **标签体系**：编辑 CLAUDE.md 底部的标签分类
- **页面模板**：修改 CLAUDE.md 中的模板定义
- **搜索工具**：大规模时安装 [qmd](https://github.com/nicholasgasior/qmd)
- **LLM Agent**：CLAUDE.md 适用于 Claude Code；其他 Agent 将其内容作为系统提示

## 为什么有效

人类放弃 Wiki 的原因是维护成本增长快于价值。LLM 不会厌倦、不会遗漏交叉引用、一次可更新 15 个文件——维护成本趋近于零。人负责选材、提问、思考；LLM 负责一切繁琐的整理工作。

灵感来自 Vannevar Bush 的 Memex（1945）——个人知识库 + 关联线索，LLM 解决了 Memex 无法解决的维护问题。
