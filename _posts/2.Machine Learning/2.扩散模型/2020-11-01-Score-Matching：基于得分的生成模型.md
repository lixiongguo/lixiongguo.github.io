---
layout: post
title: "Score Matching：基于得分的生成模型"
date: 2022-12-01
categories: [DiffusionModel]
---
给定数据分布 $p_{\text{data}}(x)$，其**得分函数（score function）**定义为对数概率密度的梯度：

$$
s(x) = \nabla_x \log p_{\text{data}}(x)
$$

得分函数是一个向量场——它指向**概率密度增长最快的方向**。直观地，得分函数告诉我们"如何微调 $x$ 以增加它在数据分布下的似然"。

### 数据分布的得分函数

回顾 DDPM 的逆向 SDE：

$$
dx_t = \left[f(x_t, t) - g(t)^2 \nabla_x \log p_t(x_t)\right] dt + g(t) d\bar{w}_t
$$

其中 $\nabla_x \log p_t(x_t)$ 正是时刻 $t$ 边缘分布的**得分函数**。**如果知道所有时刻的得分函数，就能从纯噪声逆转扩散过程生成数据。**得分匹配的目标是训练一个神经网络 $s_\theta(x)$ 来逼近真实得分 $\nabla_x \log p_{\text{data}}(x)$。

朴素想法是直接拟合，使用 $\|s_\theta(x) - \nabla_x \log p_{\text{data}}(x)\|^2$ 作为损失是不可行的，因为我们不知道真实分布 $p_{\text{data}}$。Hyvärinen（2005）提出了**隐式得分匹配**，通过分部积分消去未知的真实得分：
$$
\mathcal{L}_{\text{SM}}(\theta) = \mathbb{E}_{p_{\text{data}}(x)} \left[ \text{tr}(\nabla_x s_\theta(x)) + \frac{1}{2} \|s_\theta(x)\|^2 \right]
$$

当 $s_\theta(x) = \nabla_x \log p_{\text{data}}(x)$ 时该损失达到最小。

隐式得分匹配需要计算 $\nabla_x s_\theta(x)$ 的迹，在高维数据上计算开销大。**去噪得分匹配**（Denoising Score Matching, Vincent 2011）通过引入噪声规避了此问题：

$$
\mathcal{L}_{\text{DSM}}(\theta) = \mathbb{E}_{x \sim p_{\text{data}}, \tilde{x} \sim q_\sigma(\tilde{x}|x)} \left[ \left\| s_\theta(\tilde{x}) - \nabla_{\tilde{x}} \log q_\sigma(\tilde{x}|x) \right\|^2 \right]
$$

当 $q_\sigma(\tilde{x}|x) = \mathcal{N}(\tilde{x}|x, \sigma^2 I)$ 时，有：

$$
\nabla_{\tilde{x}} \log q_\sigma(\tilde{x}|x) = \frac{x - \tilde{x}}{\sigma^2}
$$

这正是 DDPM 中**预测噪声 $\epsilon_\theta(x_t, t)$ 等价于预测得分函数**的原因。

### 训练

实际训练使用上一节的去噪得分匹配，并让一个噪声条件网络 $s_\theta(x,\sigma)$ 同时拟合所有噪声水平。对固定 $\sigma>0$，损失为

$$
\ell(\theta;\sigma)
=\mathbb{E}_{x_0\sim p_{\text{data}},\,\epsilon\sim\mathcal{N}(0,I)}
\left[
\left\|s_\theta(x_0+\sigma\epsilon,\sigma)+\frac{\epsilon}{\sigma}\right\|^2
\right].
$$

其中 $x_0+\sigma\epsilon$ 是加噪样本，目标 $-\epsilon/\sigma$ 正是高斯核 $q_\sigma(\tilde{x}\mid x_0)=\mathcal{N}(x_0,\sigma^2 I)$ 的条件得分。实际训练在 $L$ 个噪声水平 $\sigma_1<\cdots<\sigma_L$ 上联合优化：

$$
\mathcal{L}(\theta)
=\frac{1}{L}\sum_{i=1}^{L}\lambda(\sigma_i)\,
\ell(\theta;\sigma_i).
$$

NCSN 取权重 $\lambda(\sigma_i)=\sigma_i^2$，得到更常用的形式

$$
\mathcal{L}(\theta)
=\frac{1}{L}\sum_{i=1}^{L}
\mathbb{E}_{x_0,\epsilon}\left[
\left\|\sigma_i\,s_\theta(x_0+\sigma_i\epsilon,\sigma_i)+\epsilon\right\|^2
\right].
$$

噪声水平通常在对数尺度上几何分布：

$$
\sigma_i=\sigma_{\min}\left(\frac{\sigma_{\max}}{\sigma_{\min}}\right)^{\frac{i-1}{L-1}},
\qquad i=1,\ldots,L.
$$

其中 $\sigma_{\min}$ 接近数据的最小尺度，$\sigma_{\max}$ 覆盖数据分布的直径（或按数据归一化后取值）。NCSN 使用 $L=10$ 个噪声水平。

**训练算法**（每个 mini-batch）：

1. 采样干净样本 $x_0\sim p_{\text{data}}(x_0)$；
2. 采样噪声水平索引 $i\sim\mathcal{U}\{1,\ldots,L\}$ 与 $\epsilon\sim\mathcal{N}(0,I)$；
3. 构造加噪样本 $\tilde{x}=x_0+\sigma_i\epsilon$；
4. 计算损失 $\mathcal{L}_b=\left\|\sigma_i\,s_\theta(\tilde{x},\sigma_i)+\epsilon\right\|^2$；
5. 反向传播并更新参数 $\theta\leftarrow\theta-\eta\nabla_\theta\mathcal{L}_b$。

实现要点：

- 网络必须把噪声水平 $\sigma_i$（或时间 $t$）作为条件输入，常用噪声条件 U-Net / ResNet；
- 可用指数滑动平均（EMA）维护一份参数用于采样，训练更稳定；
- 权重 $\lambda(\sigma)=\sigma^2$ 平衡了不同噪声水平下的梯度尺度；
- 训练完成后 $s_\theta(x,\sigma)\approx\nabla_x\log p_\sigma(x)$，随后用后面的 VE-SDE 逆向过程或退火 Langevin 采样；
- DDPM 的噪声预测训练等价于这一目标：$\epsilon_\theta(x_t,t)\approx-\sqrt{1-\bar\alpha_t}\,s_\theta(x_t,t)$，只是噪声调度随 $t$ 固定。

至此，我们已经在离散噪声水平 $\{\sigma_i\}$ 上训练好了一个得分网络。下面把噪声水平连续化，得到 VE-SDE 框架。

## 3. 从离散噪声水平到连续时间：VE-SDE 与 SMLD

### 3.1 前向 VE-SDE 与训练目标

训练时噪声水平是离散的 $\{\sigma_i\}$；把噪声水平看成随时间连续变化的 $\sigma(t)$，前向加噪便由随机微分方程描述。只加噪、不缩放信号的情形称为 **VE-SDE**（Variance Exploding SDE），它是 SMLD/NCSN 的连续时间形式。取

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

把时间 $t$（等价地，噪声水平 $\sigma(t)$）作为条件，用一个网络 $s_\theta(x,t)$ 同时拟合所有时刻的得分；训练目标正是前面去噪得分匹配的连续时间版本：

$$
\mathcal{L}_{\mathrm{DSM}}(\theta)
=\mathbb{E}_{t\sim\mathcal{U}[0,1],\,x_0\sim p_{\text{data}},\,\epsilon\sim\mathcal{N}(0,I)}
\left[
\left\|s_\theta\big(x_0+\sigma(t)\epsilon,t\big)+\frac{\epsilon}{\sigma(t)}\right\|^2
\right].
$$

训练完成后 $s_\theta(x,t)\approx\nabla_x\log p_t(x)$。上一节的离散噪声水平 $\sigma_1<\cdots<\sigma_L$ 正是对连续调度 $\sigma(t)$ 的采样；反过来，VE-SDE 也为 NCSN 的多噪声水平训练与采样提供了连续时间解释。



### 3.2 VE-SDE 的逆向 SDE 与概率流 ODE

训练好得分网络后，从噪声生成样本需要逆转前向过程。由前面 DDPM 的 Anderson 逆 SDE，代入 VE-SDE 的 $f=0$、$g^2(t)=2\sigma(t)\dot{\sigma}(t)$，得到反向时间 SDE：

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

采样时用训练好的 $s_\theta(x,t)$ 替换 $\nabla_x\log p_t(x)$：逆 SDE 对应随机采样（如 Euler–Maruyama），概率流 ODE 对应确定性数值积分。

### 3.3 Langevin 动力学采样

SMLD 原始论文在离散噪声水平上采用**退火 Langevin 动力学**（Anneal Langevin Dynamics），它可以看作 VE-SDE 逆向过程的离散实现。

对固定噪声水平 $\sigma_i$，Langevin 动力学的更新为

$$
x\leftarrow x+\frac{\alpha_i}{2}s_\theta(x,\sigma_i)+\sqrt{\alpha_i}\,z,
\qquad z\sim\mathcal{N}(0,I).
$$

其平稳分布是 $p_{\sigma_i}(x)$。因此从较大的噪声水平 $\sigma_L$ 开始，逐步降到 $\sigma_1$，并在每一级用 $K$ 步 Langevin 更新，就能让样本先覆盖全局结构、再逐步细化到数据分布：

1. 初始化 $x_L\sim\mathcal{N}(0,I)$
2. **for** $i=L$ **to** $1$ **do**
3. $\quad$ 步长 $\alpha_i=\epsilon\cdot\sigma_i^2/\sigma_L^2$
4. $\quad$ **for** $k=1$ **to** $K$ **do**
5. $\quad\quad z\sim\mathcal{N}(0,I)$
6. $\quad\quad x\leftarrow x+\frac{\alpha_i}{2}s_\theta(x,\sigma_i)+\sqrt{\alpha_i}\,z$
7. $\quad$ **end for**
8. **end for**
9. **return** $x$

### 3.4 与 DDPM 的关系

DDPM 使用 VP-SDE：$f=-\frac{1}{2}\beta(t)x$、$g=\sqrt{\beta(t)}$，通过漂移项收缩信号，使信号方差与噪声方差之和保持有界。VE-SDE 则 $f=0$，信号 $x_0$ 保持原尺度，噪声方差 $\sigma^2(t)$ 随时间增大到 $\sigma_{\max}^2$。两者都是同一「加噪—学 score—逆向采样」框架的特例；EDM 中取 $s(t)=1$ 即得到 VE 型加噪，详见 [EDM §2.4]({% post_url 2.Machine Learning/2.扩散模型/2020-12-01-扩散模型补充：EDM统一框架 %}).

DDPM 的噪声预测与 score 网络之间的关系为

$$
\epsilon_\theta(x_t,t)\approx-\sigma_t\,\nabla_x\log p_t(x_t)=-\sigma_t\,s_\theta(x_t,t),
$$

其中 $\sigma_t$ 是 DDPM 在时刻 $t$ 的噪声标准差。因此，DDPM 的噪声预测网络等价于缩放的得分网络；DDIM 的确定性更新则对应概率流 ODE 的离散化。
