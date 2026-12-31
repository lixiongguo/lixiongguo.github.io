---
layout: post
title: "扩散模型补充：DPM-Solver 高阶求解器"
date: 2023-08-01
categories: [DiffusionSupplement]
mathjax: true
---

**一句话**：DPM-Solver 不把扩散 ODE 当作黑箱，而是把其中的线性项解析积分，只对噪声预测项做指数加权 Taylor 逼近。DDIM 100 步的效果，DPM-Solver-2 约 **20 NFE**、DPM-Solver-3 约 **10 NFE** 即可达到，且无需重训。

## 1. 从扩散模型到概率流 ODE

### 1.1 前向过程与噪声调度

扩散模型定义前向条件分布

$$
q_{0t}(x_t\mid x_0)=\mathcal{N}(x_t\mid \alpha_t x_0,\ \sigma_t^2 I),
$$

其中 $\alpha_t,\sigma_t>0$ 为可微的**噪声调度**，信噪比 $\mathrm{SNR}(t)=\alpha_t^2/\sigma_t^2$ 随 $t$ 严格递减。该前向过程可写成 SDE：

$$
dx_t=f(t)x_t\,dt+g(t)\,dw_t,\qquad x_0\sim q_0(x_0),
$$

其中

$$
f(t)=\frac{d\log\alpha_t}{dt},
\qquad
g^2(t)=\frac{d\sigma_t^2}{dt}-2\frac{d\log\alpha_t}{dt}\sigma_t^2.
$$

离散 DDPM 对应 $\alpha_t=\sqrt{\bar{\alpha}_t}$、$\sigma_t=\sqrt{1-\bar{\alpha}_t}$。

### 1.2 逆向 SDE、噪声预测与 PF-ODE

前向 SDE 的逆向时间 SDE 为

$$
dx_t=\bigl[f(t)x_t-g(t)^2\nabla_x\log q_t(x_t)\bigr]dt+g(t)\,d\bar{w}_t.
$$

用噪声预测网络逼近缩放的得分函数：

$$
\epsilon_\theta(x_t,t)\approx-\sigma_t\nabla_x\log q_t(x_t)
\quad\Longleftrightarrow\quad
\nabla_x\log q_t(x_t)\approx-\frac{\epsilon_\theta(x_t,t)}{\sigma_t}.
$$

网络用标准的去噪损失训练（与 DDPM 等价）。与逆向 SDE 边缘分布相同、但没有随机项的**概率流 ODE**（PF-ODE）为

$$
\frac{dx_t}{dt}=f(t)x_t-\frac{1}{2}g(t)^2\nabla_x\log q_t(x_t).
$$

代入 $\epsilon_\theta$，得到最终要解的**扩散 ODE**：

$$
\frac{dx_t}{dt}=h_\theta(x_t,t)
:=f(t)x_t+\frac{g(t)^2}{2\sigma_t}\epsilon_\theta(x_t,t).
$$

采样就是从 $x_T\sim q_T$ 出发，沿该 ODE 反向积分到 $t=0$。下面关心的问题只有一个：**如何用尽量少的网络求值次数（NFE）把它解准。**

## 2. 通用 ODE 求解器为何不够好

把扩散 ODE 简写为

$$
\frac{dx}{dt}=h_\theta(x,t).
$$

通用求解器把 $h_\theta$ 当作黑箱，在离散节点上组合函数值近似积分。设步长为 $\Delta t$，常见方法有：

- **Euler（1 阶）**：$x_{n+1}=x_n+\Delta t\,h_\theta(x_n,t_n)$，每步 1 NFE，局部误差 $\mathcal{O}(\Delta t^2)$。
- **RK2（2 阶，如 Heun / midpoint）**：
$$
k_1=h_\theta(x_n,t_n),\quad
k_2=h_\theta(x_n+\Delta t\,k_1,t_n+\Delta t),
$$
$$
x_{n+1}=x_n+\frac{\Delta t}{2}(k_1+k_2),
$$
每步 2 NFE，局部误差 $\mathcal{O}(\Delta t^3)$。
- **RK4（4 阶）**：每步 4 NFE，局部误差 $\mathcal{O}(\Delta t^5)$。
- **RK45（4/5 阶自适应）**：用嵌入式 RK 估计局部误差并自适应调步长（如 Dormand–Prince），每步约 6 NFE。

| 求解器 | 阶数 | NFE/步 | 线性项处理 | 特点 |
| :--- | :---: | :---: | :--- | :--- |
| Euler | 1 | 1 | 黑箱离散 | 最简单，误差大 |
| RK2（Heun / midpoint） | 2 | 2 | 黑箱离散 | EDM 的 Heun 采样器 |
| RK4 | 4 | 4 | 黑箱离散 | 单步精度高，NFE 较多 |
| RK45（Dormand–Prince） | 4/5 | 约 6 | 黑箱离散 | 自适应步长，通用 |
| DPM-Solver-1/2/3 | 1/2/3 | 1/2/3 | **线性部分解析积分** | 只逼近非线性积分项 |

这些方法的共同问题是：**它们没有利用扩散 ODE 的半线性结构**。ODE 右端可拆成

$$
h_\theta(x,t)=\underbrace{f(t)x}_{\text{线性项}}+\underbrace{\frac{g^2(t)}{2\sigma_t}\epsilon_\theta(x,t)}_{\text{非线性项}}.
$$

线性项 $f(t)x$ 的系数随时间变化已知，其解就是乘上 $\alpha_t/\alpha_s$，可以精确计算。通用 RK / Euler 却在每个阶段重新离散这部分，引入不必要的截断误差；大步长、少步采样时，这个误差尤其明显。隐式方法虽然稳定域更大，但每步需要解方程或迭代，计算成本更高，通常不划算。

实验上，CIFAR-10 在 12 NFE 时：RK2 的 FID 约为 16.40，DPM-Solver-2 约为 5.28。即使把 RK 改到 log-SNR 坐标，结果仍不如显式利用半线性结构的 DPM-Solver。

## 3. 关键观察：半线性结构

### 3.1 线性部分可解析积分

把扩散 ODE 写成

$$
\frac{dx_t}{dt}=f(t)x_t+\frac{g^2(t)}{2\sigma_t}\epsilon_\theta(x_t,t).
$$

由常数变易公式（variation of constants），从 $x_s$ 到 $x_t$ 的精确解为

$$
x_t=\exp\!\left(\int_s^t f(\tau)\,d\tau\right)x_s
+\int_s^t\exp\!\left(\int_\tau^t f(r)\,dr\right)
\frac{g^2(\tau)}{2\sigma_\tau}\epsilon_\theta(x_\tau,\tau)\,d\tau.
$$

而 $\exp\!\left(\int_s^t f(\tau)d\tau\right)=\alpha_t/\alpha_s$ 可以**精确计算**，因此误差只来自对 $\epsilon_\theta$ 的积分近似。

### 3.2 换元到 log-SNR

定义半 log-SNR：

$$
\lambda_t:=\log\frac{\alpha_t}{\sigma_t}.
$$

由于 SNR 随 $t$ 严格递减，$\lambda_t$ 也随 $t$ 严格递减，故存在反函数 $t_\lambda(\cdot)$。由前面的 $f,g$ 关系可得

$$
g^2(t)=-2\sigma_t^2\frac{d\lambda_t}{dt}.
$$

代入精确解并换元 $\lambda=\lambda_\tau$，得到

$$
x_t=\frac{\alpha_t}{\alpha_s}x_s
-\alpha_t\int_{\lambda_s}^{\lambda_t}e^{-\lambda}\,
\hat{\epsilon}_\theta(\hat{x}_\lambda,\lambda)\,d\lambda,
$$

其中

$$
\hat{x}_\lambda:=x_{t_\lambda(\lambda)},\qquad
\hat{\epsilon}_\theta(\hat{x}_\lambda,\lambda)
:=\epsilon_\theta\big(x_{t_\lambda(\lambda)},t_\lambda(\lambda)\big).
$$

现在格式变得很清楚：**线性部分已精确解出，剩下只需近似 $\hat{\epsilon}_\theta$ 在 $[\lambda_s,\lambda_t]$ 上的指数加权积分。**

## 4. DPM-Solver 的构造

采样从 $t_0=T$ 递减到 $t_M=0$。记

$$
h_i=\lambda_{t_i}-\lambda_{t_{i-1}}>0
$$

（因为 $\lambda$ 随 $t$ 减小而增大）。

### 4.1 只逼近非线性积分

从 $t_{i-1}$ 到 $t_i$ 的精确一步为

$$
x_{t_{i-1}\to t_i}
=\frac{\alpha_{t_i}}{\alpha_{t_{i-1}}}\tilde{x}_{t_{i-1}}
-\alpha_{t_i}\int_{\lambda_{t_{i-1}}}^{\lambda_{t_i}}e^{-\lambda}\,
\hat{\epsilon}_\theta(\hat{x}_\lambda,\lambda)\,d\lambda.
$$

在 $\lambda_{t_{i-1}}$ 处对 $\hat{\epsilon}_\theta$ 做 $(k-1)$ 阶 Taylor 展开：

$$
\hat{\epsilon}_\theta(\hat{x}_\lambda,\lambda)
=\sum_{n=0}^{k-1}\frac{(\lambda-\lambda_{t_{i-1}})^n}{n!}\,
\hat{\epsilon}_\theta^{(n)}
\big(\hat{x}_{\lambda_{t_{i-1}}},\lambda_{t_{i-1}}\big)
+\mathcal{O}\big((\lambda-\lambda_{t_{i-1}})^k\big).
$$

代入后，每项积分 $\int e^{-\lambda}(\lambda-\lambda_{t_{i-1}})^n/n!\,d\lambda$ 都可以解析计算，得到

$$
\tilde{x}_{t_i}
=\frac{\alpha_{t_i}}{\alpha_{t_{i-1}}}\tilde{x}_{t_{i-1}}
-\alpha_{t_i}\sum_{n=0}^{k-1}
\hat{\epsilon}_\theta^{(n)}
\big(\hat{x}_{\lambda_{t_{i-1}}},\lambda_{t_{i-1}}\big)
\int_{\lambda_{t_{i-1}}}^{\lambda_{t_i}}e^{-\lambda}
\frac{(\lambda-\lambda_{t_{i-1}})^n}{n!}\,d\lambda
+\mathcal{O}(h_i^{k+1}).
$$

用有限差分近似各阶时间导数，就得到 **DPM-Solver-$k$**：每步 $k$ 次 NFE，$k$ 阶精度。

### 4.2 DPM-Solver-1

$k=1$ 时只保留常数项，得到

$$
\tilde{x}_{t_i}
=\frac{\alpha_{t_i}}{\alpha_{t_{i-1}}}\tilde{x}_{t_{i-1}}
-\sigma_{t_i}\big(e^{h_i}-1\big)\,
\epsilon_\theta(\tilde{x}_{t_{i-1}},t_{i-1}),
\qquad
h_i=\lambda_{t_i}-\lambda_{t_{i-1}}.
$$

每步 1 次 NFE，误差 $\mathcal{O}(h_i^2)$。

### 4.3 DPM-Solver-2

在 $\lambda$ 空间取中点

$$
s_i=t_\lambda\!\left(\frac{\lambda_{t_{i-1}}+\lambda_{t_i}}{2}\right).
$$

从 $\tilde{x}_{t_0}=x_T$ 出发，对 $i=1,\ldots,M$：

1. 预测中间点：
$$
u_i=\frac{\alpha_{s_i}}{\alpha_{t_{i-1}}}\tilde{x}_{t_{i-1}}
-\sigma_{s_i}\big(e^{h_i/2}-1\big)\,
\epsilon_\theta(\tilde{x}_{t_{i-1}},t_{i-1});
$$
2. 用一个中间点做校正：
$$
\tilde{x}_{t_i}
=\frac{\alpha_{t_i}}{\alpha_{t_{i-1}}}\tilde{x}_{t_{i-1}}
-\sigma_{t_i}\big(e^{h_i}-1\big)\,
\epsilon_\theta(u_i,s_i).
$$

每步 2 次 NFE。CIFAR-10 上 12 NFE 时 FID 约 5.28，同 NFE 的 RK2 约 16.40。

### 4.4 DPM-Solver-3

取 $r_1=1/3$、$r_2=2/3$，在区间内取两个中间点 $s_{2i-1}=t_\lambda(\lambda_{t_{i-1}}+r_1h_i)$、$s_{2i}=t_\lambda(\lambda_{t_{i-1}}+r_2h_i)$：

$$
\begin{aligned}
u_{2i-1}
&=\frac{\alpha_{s_{2i-1}}}{\alpha_{t_{i-1}}}\tilde{x}_{t_{i-1}}
-\sigma_{s_{2i-1}}\big(e^{r_1h_i}-1\big)\,
\epsilon_\theta(\tilde{x}_{t_{i-1}},t_{i-1}),\\
D_{2i-1}
&=\epsilon_\theta(u_{2i-1},s_{2i-1})
-\epsilon_\theta(\tilde{x}_{t_{i-1}},t_{i-1}),\\
u_{2i}
&=\frac{\alpha_{s_{2i}}}{\alpha_{t_{i-1}}}\tilde{x}_{t_{i-1}}
-\sigma_{s_{2i}}\big(e^{r_2h_i}-1\big)\,
\epsilon_\theta(\tilde{x}_{t_{i-1}},t_{i-1})
-\frac{\sigma_{s_{2i}}r_2}{r_1}
\left(\frac{e^{r_2h_i}-1}{r_2h_i}-1\right)D_{2i-1},\\
D_{2i}
&=\epsilon_\theta(u_{2i},s_{2i})
-\epsilon_\theta(\tilde{x}_{t_{i-1}},t_{i-1}),\\
\tilde{x}_{t_i}
&=\frac{\alpha_{t_i}}{\alpha_{t_{i-1}}}\tilde{x}_{t_{i-1}}
-\sigma_{t_i}\big(e^{h_i}-1\big)\,
\epsilon_\theta(\tilde{x}_{t_{i-1}},t_{i-1})
-\frac{\sigma_{t_i}}{r_2}
\left(\frac{e^{h_i}-1}{h_i}-1\right)D_{2i}.
\end{aligned}
$$

每步 3 次 NFE；步数大幅减少，总 NFE 通常更低。

### 4.5 收敛阶

在 $\epsilon_\theta$ 满足正则性条件时，DPM-Solver-$k$（$k=1,2,3$）是 **$k$ 阶求解器**：

$$
\tilde{x}_{t_M}-x_0=\mathcal{O}(h_{\max}^k),
\qquad
h_{\max}=\max_{1\le i\le M}\big(\lambda_{t_i}-\lambda_{t_{i-1}}\big).
$$

$k\ge4$ 需要更多中间点，原论文只实现到 3 阶。

## 5. 实现细节

### 5.1 时间步调度与 NFE 分配

- **均匀 $\lambda$ 分割**（推荐）：
$$
\lambda_{t_i}=\lambda_T+\frac{i}{M}(\lambda_0-\lambda_T),
\qquad i=0,\ldots,M.
$$
少步采样时，它通常优于按 $t$ 均匀分割。
- **自适应步长**：组合不同阶的 DPM-Solver 动态调整 $h_i$（见论文 Appendix C）。
- **NFE 分配**：优先使用 DPM-Solver-3，余数用 1 步 Solver-1 或 Solver-2 补足；$\mathrm{NFE}\le20$ 时用均匀 $\lambda$，更大 NFE 可用自适应。

### 5.2 离散时间 DDPM

离散模型在 $n=0,\ldots,N-1$ 上训练，记为 $\tilde{\epsilon}_\theta(x_n,n)$。用连续化映射

$$
\epsilon_\theta(x,t):=\tilde{\epsilon}_\theta\!\left(x,\frac{(N-1)t}{T}\right)
$$

即可把已训练的离散 DDPM 网络直接用于 DPM-Solver，无需重训。

## 6. 与 DDIM、RK 的关系

DDIM 的单步更新（$t_{i-1}\to t_i$）为

$$
\tilde{x}_{t_i}
=\frac{\alpha_{t_i}}{\alpha_{t_{i-1}}}\tilde{x}_{t_{i-1}}
-\alpha_{t_i}\left(
\frac{\sigma_{t_{i-1}}}{\alpha_{t_{i-1}}}
-\frac{\sigma_{t_i}}{\alpha_{t_i}}
\right)\epsilon_\theta(\tilde{x}_{t_{i-1}},t_{i-1}).
$$

由 $\sigma_t/\alpha_t=e^{-\lambda_t}$ 与 $h_i=\lambda_{t_i}-\lambda_{t_{i-1}}$，它可以化为

$$
\tilde{x}_{t_i}
=\frac{\alpha_{t_i}}{\alpha_{t_{i-1}}}\tilde{x}_{t_{i-1}}
-\sigma_{t_i}(e^{h_i}-1)\,
\epsilon_\theta(\tilde{x}_{t_{i-1}},t_{i-1}),
$$

与 DPM-Solver-1 完全相同。所以：

- **DDIM = DPM-Solver-1**（更新式相同，解释角度不同）；
- **为何通常优于 Euler**：Euler 把 $h_\theta$ 整体离散，没有解析处理线性因子 $\alpha_t/\alpha_s$；DPM-Solver-1 只近似 $\epsilon_\theta$ 的积分项；
- DPM-Solver 把同一思想推广到 2/3 阶并给出收敛阶证明，与 [DDIM 的 ODE 视角]({% post_url 2.Machine Learning/2.扩散模型/2020-09-01-DDPM：去噪扩散概率模型 %}#ddim) 以及 [Flow Matching（一）]({% post_url 2.Machine Learning/2.扩散模型/2021-02-01-Flow-Matching：连续标准化流的仿真无关训练 %}) 一致。

## 7. 总结

| 方法 | 阶数 | NFE/步 | 核心 |
| :--- | :--- | :--- | :--- |
| **DDPM 祖先采样** | 1（SDE） | 1 | 随机，需约 1000 步 |
| **DDIM** | 1（ODE） | 1 | 等价于 DPM-Solver-1 |
| **RK45** | 4–5 | 约 6 | 黑箱 ODE，约 60 NFE |
| **DPM-Solver-2** | 2 | 2 | $\lambda$ 中点 + 指数积分 |
| **DPM-Solver-3** | 3 | 3 | 两个中间点，约 10 NFE |

**训练无关（training-free）**：直接用于已有的 $\epsilon_\theta$，无需重训。后续 DPM-Solver++ 等工作在此基础上进一步改进高阶组合与引导采样。

## 参考文献

- Lu et al., *DPM-Solver*, NeurIPS 2022. [arXiv:2206.00927](https://arxiv.org/abs/2206.00927)
- Song et al., *Score-Based Generative Modeling through SDEs*, ICLR 2021.
- Song et al., *DDIM*, ICLR 2021.
- Hochbruck & Ostermann, *Exponential integrators*, Acta Numerica 2010.
