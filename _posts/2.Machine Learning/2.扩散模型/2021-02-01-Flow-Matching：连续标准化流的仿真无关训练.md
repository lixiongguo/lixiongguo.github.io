---
layout: post
title: "Flow Matching：连续标准化流的仿真无关训练"
date: 2023-03-01
categories: [DiffusionModel]
mathjax: true
---

> 本文是 Flow Matching 系列的第二篇。前置阅读：[标准化流基础]({% post_url 2.Machine Learning/2.扩散模型/2021-01-01-标准化流基础：从离散流到连续流 %})。

## 1. Flow Matching 的基本思想

Flow Matching 是一个 **simulation-free** 的训练 CNF 的方法：它不模拟 ODE，而是回归能生成给定概率路径的向量场。

### 1.1 连续性方程：密度与向量场

设 $p_t(x)$ 是概率路径（$x_t$ 的边缘密度），$v_t(x)$ 是向量场。概率质量守恒要求二者满足连续性方程：

$$
\underbrace{\frac{\partial p_t(x)}{\partial t}}_{\text{密度变化}}
=-\underbrace{\nabla\cdot\big(p_t(x)v_t(x)\big)}_{\text{净流入}}.
$$

其中 $p_t(x)v_t(x)$ 是概率质量流，$-\nabla\cdot(p_tv_t)$ 是单位时间净流入的密度。直观上：

- 流入大于流出时，该点概率密度增加；
- 流出大于流入时，该点概率密度减少；
- 流入与流出平衡时，密度保持稳定。

这里的散度刻画「净流出量」：传统做法是先给定粒子动力学，再推导密度的演化方程；Flow Matching 则反过来——先指定从噪声到数据的概率路径 $p_t$，再学习实现它的向量场 $v_t$。

### 1.2 概率路径与 OT 路径

Flow Matching 兼容一族通用的高斯概率路径，用于在噪声和数据样本之间变换；现有的扩散路径是其中的特例。

其中特别有用的是用**最优传输（OT）位移插值**来定义条件概率路径。这类路径通常比扩散路径更直，训练和采样更快，泛化也更好。作者在 ImageNet 上验证了 Flow Matching 以及 OT 路径构造的有效性。

## 2. 向量场、流与 CNF

随时间变化的向量场 $v_t:\mathbb{R}^d\to\mathbb{R}^d$ 可以构造一个时间依赖的微分同胚映射，称为**流（flow）** $\phi_t:\mathbb{R}^d\to\mathbb{R}^d$，它由 ODE 定义：

$$
\frac{d}{dt}\phi_t(x)=v_t(\phi_t(x)),\qquad \phi_0(x)=x.
$$

CNF 用这个流把一个简单先验密度 $p_0$ 推为更复杂的分布 $p_1$（push-forward）：

$$
p_t=[\phi_t]_\sharp\,p_0,
$$

写成密度为

$$
p_t(x)=p_0\big(\phi_t^{-1}(x)\big)
\left|\det\frac{\partial\phi_t^{-1}(x)}{\partial x}\right|.
$$

实际中用神经网络建模向量场：

$$
v_t(x;\theta),
$$

其中 $\theta$ 为网络参数。

## 3. Flow Matching 训练目标

把目标分布参数化为 $p_1(x;\theta)$，最小化它到数据分布的 KL 散度：

$$
\begin{aligned}
\mathrm{KL}\big(p_{\text{data}}(x)\,\|\,p_1(x;\theta)\big)
&=\int p_{\text{data}}(x)\log\frac{p_{\text{data}}(x)}{p_1(x;\theta)}\,dx\\
&=-\int p_{\text{data}}(x)\log p_1(x;\theta)\,dx+\text{const}\\
&=-\mathbb{E}_{p_{\text{data}}(x)}\big[\log p_1(x;\theta)\big]+\text{const}.
\end{aligned}
$$

然而要直接优化上式，需要知道生成 $p_t$ 的目标向量场 $u_t(x)$。Flow Matching 的目标是让模型去匹配它：

$$
\mathcal{L}_{\text{FM}}(\theta)
=\mathbb{E}_{t,\,p_t(x)}
\big[\|v_t(x;\theta)-u_t(x)\|^2\big],
$$

其中 $t\sim\mathcal{U}[0,1]$。这个目标很直观：**回归能生成期望概率路径的目标向量场**。但实际中 $p_t$ 和 $u_t$ 往往没有闭式解，这正是下一篇要解决的问题。

下一篇：[条件流匹配：条件概率路径与边缘化]({% post_url 2.Machine Learning/2.扩散模型/2021-05-01-条件流匹配：条件概率路径与边缘化 %}).
