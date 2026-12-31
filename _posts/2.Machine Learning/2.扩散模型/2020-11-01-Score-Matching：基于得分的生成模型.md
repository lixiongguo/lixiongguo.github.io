---
layout: post
title: "Score Matching：基于得分的生成模型"
date: 2022-12-01
categories: [DiffusionModel]
---
> 本文介绍 Score Matching（得分匹配，Song & Ermon 2019），它是 DDPM 和扩散模型背后的核心数学框架——通过学习数据分布的得分函数（score function）来实现生成。建议先阅读前两篇 DDPM 和 DDIM。

## 1. 得分函数与逆向 SDE

### 1.1 定义

给定数据分布 $p_{\text{data}}(x)$，其**得分函数（score function）**定义为对数概率密度的梯度：

$$
\nabla_x \log p_{\text{data}}(x)
$$

得分函数是一个向量场——它指向概率密度增长最快的方向。直观地，得分函数告诉我们"如何微调 $x$ 以增加它在数据分布下的似然"。

### 1.2 与扩散模型的联系

回顾 DDPM 的逆向 SDE：

$$
dx_t = \left[f(x_t, t) - g(t)^2 \nabla_x \log p_t(x_t)\right] dt + g(t) d\bar{w}_t
$$

其中 $\nabla_x \log p_t(x_t)$ 正是时刻 $t$ 边缘分布的得分函数。

**如果知道所有时刻的得分函数，就能从纯噪声逆转扩散过程生成数据。**



## 2. 得分匹配（Score Matching）

### 2.1 基本思想

得分匹配的目标是训练一个神经网络 $s_\theta(x)$ 来逼近真实得分 $\nabla_x \log p_{\text{data}}(x)$。直接使用 $\|s_\theta(x) - \nabla_x \log p_{\text{data}}(x)\|^2$ 作为损失是不可行的，因为我们不知道真实分布 $p_{\text{data}}$。

Hyvärinen（2005）提出了**隐式得分匹配**，通过分部积分消去未知的真实得分：

$$
\mathcal{L}_{\text{SM}}(\theta) = \mathbb{E}_{p_{\text{data}}(x)} \left[ \text{tr}(\nabla_x s_\theta(x)) + \frac{1}{2} \|s_\theta(x)\|^2 \right]
$$

当 $s_\theta(x) = \nabla_x \log p_{\text{data}}(x)$ 时该损失达到最小。

### 2.2 去噪得分匹配（DSM）

隐式得分匹配需要计算 $\nabla_x s_\theta(x)$ 的迹，在高维数据上计算开销大。**去噪得分匹配**（Denoising Score Matching, Vincent 2011）通过引入噪声规避了此问题：

$$
\mathcal{L}_{\text{DSM}}(\theta) = \mathbb{E}_{x \sim p_{\text{data}}, \tilde{x} \sim q_\sigma(\tilde{x}|x)} \left[ \left\| s_\theta(\tilde{x}) - \nabla_{\tilde{x}} \log q_\sigma(\tilde{x}|x) \right\|^2 \right]
$$

当 $q_\sigma(\tilde{x}|x) = \mathcal{N}(\tilde{x}|x, \sigma^2 I)$ 时，有：

$$
\nabla_{\tilde{x}} \log q_\sigma(\tilde{x}|x) = \frac{x - \tilde{x}}{\sigma^2}
$$

这正是 DDPM 中预测噪声 $\epsilon_\theta(x_t, t)$ 等价于预测得分函数的原因。

## 3. VE-SDE 与 SMLD

### 3.1 前向 VE-SDE 与去噪得分匹配

VE-SDE（Variance Exploding SDE）是 SMLD/NCSN 的连续时间形式：只向数据加噪、不缩放信号。取

$$
x_t=x_0+\sigma(t)\epsilon,\qquad \epsilon\sim\mathcal{N}(0,I),
$$

其中 $\sigma(t)$ 是随时间递增的噪声标准差（通常从 $\sigma_{\min}$ 增到 $\sigma_{\max}$）。对应的前向 SDE 为

$$
dx_t=g(t)\,dw_t,\qquad
g(t)=\sqrt{\frac{d}{dt}\sigma^2(t)}=\sqrt{2\sigma(t)\dot{\sigma}(t)}.
$$

于是

$$
p_t(x_t\mid x_0)=\mathcal{N}\big(x_t;x_0,\sigma(t)^2 I\big),
\qquad
\nabla_{x_t}\log p_t(x_t\mid x_0)
=-\frac{x_t-x_0}{\sigma(t)^2}
=-\frac{\epsilon}{\sigma(t)}.
$$

把噪声水平作为条件，用一个网络 $s_\theta(x,t)$ 同时拟合所有 $t$ 的得分，训练目标就是上一节的去噪得分匹配：

$$
\mathcal{L}_{\mathrm{DSM}}(\theta)
=\mathbb{E}_{t\sim\mathcal{U}[0,1],\,x_0\sim p_{\text{data}},\,\epsilon\sim\mathcal{N}(0,I)}
\left[
\left\|s_\theta\big(x_0+\sigma(t)\epsilon,t\big)+\frac{\epsilon}{\sigma(t)}\right\|^2
\right].
$$

训练完成后 $s_\theta(x,t)\approx\nabla_x\log p_t(x)$。SMLD/NCSN 用一组离散的噪声水平 $\sigma_1<\cdots<\sigma_L$ 近似这条连续过程。



### 3.2 Langevin 动力学采样

在离散噪声水平上，SMLD 用**退火 Langevin 动力学**（Anneal Langevin Dynamics）采样，这也是 VE-SDE 的离散采样方式。从 $L$ 到 $1$ 逐步降低噪声水平：

1. 初始化 $x_L \sim \mathcal{N}(0, I)$
2. **for** $i = L$ **to** $1$ **do**
3. $\quad$ 步长 $\alpha_i = \epsilon \cdot \sigma_i^2 / \sigma_L^2$
4. $\quad$ **for** $k = 1$ **to** $K$ **do**
5. $\quad\quad z \sim \mathcal{N}(0, I)$
6. $\quad\quad x \leftarrow x + \frac{\alpha_i}{2} s_\theta(x, \sigma_i) + \sqrt{\alpha_i} z$
7. $\quad$ **end for**
8. **end for**
9. **return** $x$

### 3.3 VE-SDE 的逆向 SDE 与概率流 ODE

由 §1 的 Anderson 逆 SDE，代入 VE-SDE 的 $f=0$、$g^2(t)=2\sigma(t)\dot{\sigma}(t)$，得到

$$
dx_t
=-g^2(t)\,\nabla_x\log p_t(x_t)\,dt+g(t)\,d\bar{w}_t
=-2\sigma(t)\dot{\sigma}(t)\,\nabla_x\log p_t(x_t)\,dt
+\sqrt{2\sigma(t)\dot{\sigma}(t)}\,d\bar{w}_t.
$$

与它边缘分布相同的概率流 ODE（确定性版本）为

$$
\frac{dx_t}{dt}
=-\frac{1}{2}g^2(t)\,\nabla_x\log p_t(x_t)
=-\sigma(t)\dot{\sigma}(t)\,\nabla_x\log p_t(x_t).
$$

采样时用训练好的 $s_\theta(x,t)$ 替换 $\nabla_x\log p_t(x)$ 即可：逆 SDE 对应随机采样，概率流 ODE 对应确定性数值积分。

与 VP-SDE（DDPM）相比：VE-SDE 没有漂移项，信号 $x_0$ 保持原尺度，噪声方差 $\sigma^2(t)$ 随时间增大到 $\sigma_{\max}^2$；VP-SDE 则同时收缩信号，使信号方差与噪声方差之和保持有界。EDM 统一框架中取 $s(t)=1$ 即得到 VE 型加噪，详见 [EDM §3.4]({% post_url 2.Machine Learning/2.扩散模型/2020-12-01-扩散模型补充：EDM统一框架 %}).

### 3.4 与 DDPM 的关系

$$
\epsilon_\theta(x_t, t) \approx -\sigma_t \cdot \nabla_x \log p_t(x_t) = -\sigma_t \cdot s_\theta(x_t, t)
$$

即 DDPM 的噪声预测网络 $\epsilon_\theta$ 实际上等价于缩放的得分网络。三种框架本质相同，只是参数化形式不同。
