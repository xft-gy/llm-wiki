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

# 3. 启动 Agent，开始使用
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
│   └── search.sh          # qmd 搜索封装
├── wiki/                  # [Agent 维护] 知识页面
│   ├── index.md           # 内容索引
│   ├── log.md             # 操作日志
│   ├── entities/          # 实体页（人物、组织、项目）
│   ├── concepts/          # 概念页（技术概念、方法论）
│   ├── sources/           # 来源摘要页
│   ├── comparisons/       # 对比分析页
│   ├── overviews/         # 领域概览页
│   └── tags/              # 标签聚合页
└── raw/                   # [只读] 原始资料
    ├── articles/          # 网页文章
    ├── papers/            # PDF 论文
    ├── books/             # 书籍章节
    ├── notes/             # 个人笔记
    └── assets/            # 图片附件
```

## 三种操作

### Ingest（摄入）

将原始资料放入 `raw/`，然后告诉 Agent：

> 摄入 raw/articles/xxx.md

Agent 自动：创建摘要页 → 更新实体/概念页 → 更新索引 → 追加日志。一个来源可能影响 10-15 个 wiki 页面。

### Query（查询）

直接提问：

> RAG 和 LLM Wiki 各自的优缺点是什么？

Agent 自动：读索引定位 → 读相关页面 → 综合回答 → 如有新发现建议回写。

### Lint（巡检）

> 巡检 Wiki

Agent 逐项检查：矛盾、孤立页面、缺失页面、过时信息、索引一致性、frontmatter 完整性。

## 三层架构

| 层 | 职责 | 读写权限 |
|---|---|---|
| **raw/** | 原始资料，不可变 | 用户管理，Agent 只读 |
| **wiki/** | Agent 编译的知识页面 | Agent 写，用户读 |
| **CLAUDE.md** | Agent 行为规范 | 用户与 Agent 共同迭代 |

## 与 Obsidian 配合

1. 用 Obsidian 打开项目目录作为 Vault
2. 安装 Web Clipper 插件，一键抓取网页到 `raw/articles/`
3. 用 Graph View 可视化知识图谱
4. 详见 [docs/obsidian-setup.md](docs/obsidian-setup.md)

## 自定义

- **标签体系**：编辑 CLAUDE.md 底部的标签分类，匹配你的知识领域
- **页面模板**：修改 CLAUDE.md 中的模板定义，调整正文结构
- **搜索工具**：大规模时安装 [qmd](https://github.com/nicholasgasior/qmd)，配合 `scripts/search.sh`
- **LLM Agent**：CLAUDE.md 适用于 Claude Code；其他 Agent 将其内容作为系统提示即可

## 为什么有效

人类放弃 Wiki 的原因是维护成本增长快于价值。LLM 不会厌倦、不会遗漏交叉引用、一次可更新 15 个文件——维护成本趋近于零。人负责选材、提问、思考；LLM 负责一切繁琐的整理工作。

灵感来自 Vannevar Bush 的 Memex（1945）——个人知识库 + 关联线索，LLM 解决了 Memex 无法解决的维护问题。
