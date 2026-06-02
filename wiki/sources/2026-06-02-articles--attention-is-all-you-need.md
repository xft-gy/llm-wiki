---
title: Attention Is All You Need
type: source
created: 2026-06-02
updated: 2026-06-02
source_type: article
source_path: raw/articles/attention-is-all-you-need.md
tags: [paper, transformer, attention, llm]
---

# Attention Is All You Need

## 核心要点

- 提出 Transformer 架构，完全基于注意力机制，摒弃了 RNN 和 CNN
- 在 WMT 2014 英德翻译任务上达到 28.4 BLEU，比最佳模型高 2.0+
- 训练并行化程度高，显著减少训练时间
- 多头注意力允许模型关注不同表示子空间的信息
- 位置编码弥补了无循环/卷积结构下的序列顺序信息缺失

## 关键引用

> 我们提出 Transformer，第一个完全基于注意力的序列转导模型，用多头自注意力替换了编码器-解码器架构中最常用的循环层。

> 注意力机制允许建模依赖关系，而不考虑它们在输入或输出序列中的距离。

## 关联实体

- [[entities/google-brain|Google Brain]]
- [[entities/ashish-vaswani|Ashish Vaswani]]

## 关联概念

- [[concepts/transformer|Transformer]]
- [[concepts/self-attention|自注意力机制]]
- [[concepts/multi-head-attention|多头注意力]]
- [[concepts/positional-encoding|位置编码]]
