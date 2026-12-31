---
layout: post
title: "Rectified Flow：直线路径的流模型"
date: 2023-05-01
categories: [DiffusionModel]
mathjax: true
---

> 本文是 Flow Matching 系列的第四篇，介绍 Rectified Flow——通过直线路径实现快速生成的流模型。前置阅读：[条件流匹配]({% post_url 2.Machine Learning/2.扩散模型/2021-05-01-条件流匹配：条件概率路径与边缘化 %})。

## 1. 基本思路：学习直线路径

Rectified Flow（RF）用常微分方程学习两个经验分布 $\pi_0,\pi_1$ 之间的传输。给定耦合样本 $(X_0,X_1)$，在二者之间做线性插值：

$$
X_t=tX_1+(1-t)X_0,\qquad t\in[0,1].
$$

RF 学习一个随时间变化的速度场 $v$，使 ODE 轨迹尽可能沿着从 $X_0$ 指向 $X_1$ 的直线方向，即求解非线性最小二乘：

$$
\min_v\int_0^1\mathbb{E}\big[\|(X_1-X_0)-v(X_t,t)\|^2\big]\,dt.
$$

如果学到的流接近直线，就能用很少的 Euler 步精确模拟；完美直线路径甚至用单步 Euler 即可生成。论文在图像生成和翻译任务上观察到，rectified flow 的路径接近直线，单步 Euler 离散化也能得到高质量结果。

## 2. 传输映射视角

生成问题可以看成一个**传输映射问题**：给定 $X_0\sim\pi_0$、$X_1\sim\pi_1$ 的经验观测，求映射 $T:\mathbb{R}^d\to\mathbb{R}^d$，使得 $Z_0\sim\pi_0$ 时

$$
Z_1=T(Z_0)\sim\pi_1.
$$

此时 $(Z_0,Z_1)$ 称为 $\pi_0,\pi_1$ 的一个**耦合（coupling / transport plan）**。实际问题中通常没有有意义的配对观测，因此原始数据对 $(X_0,X_1)$ 往往是独立采样的。

### Rectified Flow 的定义

给定 $X_0\sim\pi_0$、$X_1\sim\pi_1$，rectified flow 是一个 ODE

$$
dZ_t=v(Z_t,t)\,dt,
$$

它将 $Z_0\sim\pi_0$ 传输到服从 $\pi_1$ 的 $Z_1$，其中 $v$ 通过上面的最小二乘问题估计。与直接对插值路径求导得到的 $dX_t=(X_1-X_0)dt$ 不同，学到的 $v(X_t,t)$ 只依赖当前状态和时间，不依赖终点 $X_1$，因此是**因果的**，可以只向前积分完成采样。

## 3. 三个关键性质

1. **非交叉性（Non-crossing）**：ODE $dZ_t=v(Z_t,t)dt$ 的解存在唯一，因此不同轨迹不会在同一时刻穿过同一点。线性插值路径 $X_t$ 可能交叉；rectified flow 在交点处重新连接轨迹，同时保持与插值路径相同的密度演化，从而得到更确定的 $(Z_0,Z_1)$ 配对。

2. **降低传输代价**：若最小二乘解精确，rectified flow 的配对 $(Z_0,Z_1)$ 是 $\pi_0,\pi_1$ 的有效耦合，其依赖关系由 ODE 确定。与任意（通常是独立的）耦合 $(X_0,X_1)$ 相比，它不会增大传输代价。递归应用 rectified flow 可以让路径越来越直，这个过程称为 **reflow**：

$$
\boldsymbol{Z}=\operatorname{RectFlow}\big((X_0,X_1)\big),\qquad
\boldsymbol{Z}^{k+1}=\operatorname{RectFlow}\big((Z_0^k,Z_1^k)\big),\quad (Z_0^0,Z_1^0)=(X_0,X_1).
$$

3. **直线流快速采样**：路径越接近直线，数值离散误差越小；完美直线可以用单步 Euler 精确模拟，相当于一步模型，从而缓解连续时间 ODE/SDE 模型推理成本高的问题。

## 4. 非线性版本

设 $X=\{X_t:t\in[0,1]\}$ 是连接 $X_0$ 与 $X_1$ 的任意时间可微随机过程，$\dot{X}_t$ 为其时间导数。非线性 rectified flow 定义为

$$
dZ_t=v^*(Z_t,t)\,dt,\qquad Z_0=X_0,
$$

其中

$$
v^*(z,t)=\mathbb{E}\big[\dot{X}_t\mid X_t=z\big].
$$

它同样可以通过回归估计：

$$
\min_v\int_0^1\mathbb{E}\big[\|\dot{X}_t-v(X_t,t)\|^2\big]\,dt.
$$
