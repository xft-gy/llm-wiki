---
title: 自注意力机制
type: concept
created: 2026-06-02
updated: 2026-06-02
sources: [2026-06-02-articles--attention-is-all-you-need]
tags: [attention, deep-learning, llm]
related: [transformer, multi-head-attention]
---

# 自注意力机制

## 定义

自注意力（Self-Attention）是一种注意力机制，其中查询、键和值都来自同一个输入序列。它允许序列中的每个位置关注同一序列中的所有其他位置，从而捕获全局依赖关系。

## 核心原理

- **Query-Key-Value 机制**：将输入映射为查询(Q)、键(K)、值(V)三组向量
- **缩放点积注意力**：Attention(Q,K,V) = softmax(QK^T / sqrt(d_k)) V，缩放因子防止梯度消失
- **时间复杂度**：O(n^2 * d)，其中 n 为序列长度，d 为维度
- **优势**：相比 RNN 的 O(n) 路径长度，自注意力的路径长度为 O(1)，更易学习长距离依赖

## 应用场景

- Transformer 的核心组件
- BERT 等预训练语言模型
- 跨模态注意力（图像-文本对齐）

## 相关概念

- [[concepts/transformer|Transformer]]
- [[concepts/multi-head-attention|多头注意力]]
