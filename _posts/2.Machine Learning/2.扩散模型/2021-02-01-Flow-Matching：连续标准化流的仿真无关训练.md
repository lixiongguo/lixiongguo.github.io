---
layout: post
title: "Flow Matching（一）：连续标准化流与仿真无关训练"
date: 2023-03-01
categories: [DiffusionModel]
mathjax: true
slug: Flow-Matching-连续标准化流的仿真无关训练
---

> 本文是 Flow Matching 系列的第一篇：从离散标准化流到连续标准化流（CNF），再引出 Flow Matching 的核心训练目标。

## 1. 从离散标准化流到 CNF

### 1.1 离散标准化流

“流”描述一个点沿给定路径从一处变换到另一处的动态过程。标准化流以概率分布为对象：把一个简单分布（如标准高斯）经过一系列可逆变换，映射到目标分布。

生成模型本质上是在求分布之间的变换 $T$。与 GAN 的“一步到位”不同，标准化流由多个可逆变换复合而成：

$$
x_1=T(x_0)=T_K\circ\cdots\circ T_1(x_0),\qquad x_0\sim p_0=\mathcal{N}(0,I).
$$

其中每个 $T_i$ 都需要可逆、可微。GLOW、NICE、RealNVP 等通过堆叠**可逆神经网络**来实现；但设计同时满足可逆性与可微性的网络并不容易。

### 1.2 连续标准化流（CNF）

把离散步数推向连续极限：用随时间变化的向量场 $v_t$ 生成一个常微分方程（ODE），它的解给出流映射 $\phi_t$：

$$
\frac{d\phi_t(x)}{dt}=v_t(\phi_t(x)),\qquad \phi_0(x)=x,\qquad t\in[0,1].
$$

- $\phi_t(x)$ 表示从 $x$ 出发、在时刻 $t$ 到达的点；$x_t=\phi_t(x_0)$ 给出从 $x_0$ 到 $x_1$ 的一整条轨迹。
- 若 $v_t$ 关于 $x$ 一致 Lipschitz 连续、关于 $t$ 连续，则由 Picard 存在定理，该 ODE 有唯一解。
- ODE 描述的变换天然可逆：已知 $v_t$ 时，即使 $\phi_t$ 没有解析表达式，也能用数值积分做正向和逆向变换。

积分形式为

$$
\phi_t(x)=x+\int_0^t v_\tau(\phi_\tau(x))\,d\tau.
$$

> **CNF 的训练挑战**：CNF 通过最大化训练样本的似然来训练，但计算似然需要沿 ODE 积分并估计散度，成本很高。Flow Matching 正是为避免 ODE 模拟而提出的。

## 2. 向量场、流与连续性方程

### 2.1 向量场与流

随时间变化的向量场可以写成

$$
v=\{v_t\}_{t\in[0,1]},\qquad v_t:\mathbb{R}^d\to\mathbb{R}^d.
$$

给定 $v_t$，流 $\phi_t:\mathbb{R}^d\to\mathbb{R}^d$ 由上面的 ODE 定义，且在每个 $t$ 是微分同胚。离散化时

$$
\phi_{t+\Delta t}(x)\approx\phi_t(x)+\Delta t\,v_t(\phi_t(x)),
$$

对应 $x_{t+\Delta t}\approx x_t+v_t(x_t)\Delta t$。

CNF 用这个流把简单先验密度 $p_0$ 推为更复杂的分布 $p_1$（push-forward）：

$$
p_t=[\phi_t]_\sharp\,p_0,
$$

写成密度为

$$
p_t(x)=p_0\big(\phi_t^{-1}(x)\big)
\left|\det\frac{\partial\phi_t^{-1}(x)}{\partial x}\right|.
$$

实际中用神经网络建模向量场 $v_t(x;\theta)$，其中 $\theta$ 为网络参数。

### 2.2 概率路径与连续性方程

设 $X_0\sim p_0$，$X_t=\phi_t(X_0)\sim p_t$，则 $p_t$ 称为由 $v_t$ 生成的**概率路径**。由概率质量守恒，$p_t$ 满足**连续性方程**：

$$
\frac{\partial p_t(x)}{\partial t}+\nabla\cdot\big(p_t(x)v_t(x)\big)=0.
$$

这里 $p_t(x)v_t(x)$ 是概率质量流，$-\nabla\cdot(p_tv_t)$ 是净流入密度：流入大于流出时密度增加，流出大于流入时密度减少。Flow Matching 的思路是反过来——先指定从噪声到数据的概率路径 $p_t$，再学习实现它的向量场 $v_t$。

对一条轨迹 $x_t=\phi_t(x_0)$，由链式法则及连续性方程可得

$$
\frac{d}{dt}p_t(x_t)
=\partial_t p_t(x_t)+v_t(x_t)\cdot\nabla p_t(x_t)
=-p_t(x_t)\,\nabla\cdot v_t(x_t),
$$

因此

$$
\frac{d}{dt}\log p_t(x_t)
=-\nabla\cdot v_t(x_t)
=-\operatorname{tr}\!\left(\frac{\partial v_t(x_t)}{\partial x_t}\right).
$$

这说明 $-\nabla\cdot v_t$ 是概率密度沿轨迹的瞬时变化率；对 CNF，上式虽然给出了 $\log p_t$ 的演化，但要沿 ODE 数值积分才能得到密度，训练代价仍然很高。

连续性方程也可看成无扩散项的 Fokker–Planck 方程。扩散模型的**概率流 ODE**（PF-ODE）也是这种确定性流：给定前向 SDE 的漂移 $f(x,t)$ 与扩散系数 $g(t)$，其速度场为

$$
v_t^{\mathrm{PF}}(x)=f(x,t)-\frac{1}{2}g^2(t)\nabla_x\log p_t(x).
$$

PF-ODE 与对应的前向 SDE 共享边缘分布 $p_t$，区别在于它没有随机噪声项；

## 3. Flow Matching 训练目标

Flow Matching 是一个 **simulation-free** 的训练 CNF 的方法：它不模拟 ODE，而是回归能生成给定概率路径的向量场。其出发点正是上面的连续性方程。

这里的 **simulation-free** 仅指**训练时不需要沿 ODE 做数值积分**：每个训练步只需采样 $(t,x_t)$ 并回归目标速度，无需从 $t=0$ 积分到 $t=1$。它不代表采样也无需积分——生成仍要解概率流 ODE 或反向 SDE；Rectified Flow、OT 路径和 DPM-Solver 优化的正是这一步。相比之下，CNF 的极大似然训练需要沿 ODE 积分并估计散度，代价高得多。

### 3.1 概率路径与 OT 路径

Flow Matching 兼容一族通用的高斯概率路径，用于在噪声和数据样本之间变换；现有的扩散路径是其中的特例。其中特别有用的是用**最优传输（OT）位移插值**来定义条件概率路径：这类路径通常比扩散路径更直，训练和采样更快，泛化也更好。作者在 ImageNet 上验证了 Flow Matching 以及 OT 路径构造的有效性。

### 3.2 训练目标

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
