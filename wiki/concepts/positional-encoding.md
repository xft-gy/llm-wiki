---
title: 位置编码
type: concept
created: 2026-06-02
updated: 2026-06-02
sources: [2026-06-02-articles--attention-is-all-you-need]
tags: [transformer, deep-learning, llm]
related: [transformer, self-attention]
---

# 位置编码

## 定义

位置编码（Positional Encoding）是在 Transformer 中注入序列顺序信息的方法。由于自注意力机制本身是排列不变的（不感知位置），位置编码通过在输入嵌入上叠加位置信息，使模型能够利用序列的顺序。

## 核心原理

- **正弦/余弦编码**：PE(pos, 2i) = sin(pos/10000^(2i/d)), PE(pos, 2i+1) = cos(pos/10000^(2i/d))
- 不同频率的正弦函数允许模型学习相对位置关系
- 对未见过的序列长度有一定泛化能力

## 应用场景

- Transformer 原始论文的默认位置编码
- 后续改进：可学习位置编码（BERT）、旋转位置编码（RoPE）、ALiBi 等

## 相关概念

- [[concepts/transformer|Transformer]]
- [[concepts/self-attention|自注意力机制]]
