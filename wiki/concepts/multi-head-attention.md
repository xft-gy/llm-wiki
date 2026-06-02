---
title: 多头注意力
type: concept
created: 2026-06-02
updated: 2026-06-02
sources: [2026-06-02-articles--attention-is-all-you-need]
tags: [attention, deep-learning, llm]
related: [transformer, self-attention]
---

# 多头注意力

## 定义

多头注意力（Multi-Head Attention）将注意力函数并行执行多次（即多个"头"），每个头学习不同的线性投影，然后将结果拼接并投影回原始维度。这让模型能同时关注不同表示子空间的信息。

## 核心原理

- 将 Q/K/V 分别通过 h 组不同的线性投影
- 每组并行计算缩放点积注意力
- 拼接所有头的输出，再通过最终线性投影
- 原论文使用 h=8 个头，d_k = d_v = d_model / h = 64

## 应用场景

- Transformer 编码器和解码器的核心组件
- 解码器中的掩码多头注意力（防止信息泄露）
- 编码器-解码器交叉注意力

## 相关概念

- [[concepts/transformer|Transformer]]
- [[concepts/self-attention|自注意力机制]]
