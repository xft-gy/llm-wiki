---
title: Transformer
type: concept
created: 2026-06-02
updated: 2026-06-02
sources: [2026-06-02-articles--attention-is-all-you-need]
tags: [architecture, llm, deep-learning]
related: [self-attention, multi-head-attention, positional-encoding]
---

# Transformer

## 定义

Transformer 是一种完全基于注意力机制的序列转导模型架构，由 Vaswani 等人在 2017 年提出。它摒弃了传统 RNN 和 CNN 的循环结构，仅使用自注意力机制来捕获输入和输出之间的全局依赖关系。

## 核心原理

- **编码器-解码器结构**：编码器将输入序列映射为连续表示，解码器自回归生成输出序列
- **多头自注意力**：允许模型在不同位置关注不同表示子空间的信息，N=6 层堆叠
- **残差连接 + 层归一化**：每个子层使用残差连接，然后进行层归一化，提升训练稳定性
- **位置编码**：用正弦/余弦函数注入序列顺序信息，弥补无循环结构的不足
- **前馈网络**：每个子层后接位置全连接前馈网络

## 应用场景

- 机器翻译（WMT 2014 英德翻译任务 BLEU 28.4）
- 语言建模（GPT 系列的基础架构）
- 文本分类、摘要、问答等 NLU 任务
- 视觉 Transformer（ViT）等跨模态应用

## 相关概念

- [[concepts/self-attention|自注意力机制]]
- [[concepts/multi-head-attention|多头注意力]]
- [[concepts/positional-encoding|位置编码]]

## 相关实体

- [[entities/google-brain|Google Brain]]
