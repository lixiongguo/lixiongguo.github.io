---
layout: post
title: "Boolean LP：松弛、对偶与 LP–Lagrangian 等价性"
category: Parameterization
categories: ["Parameterization", "Parameterization-Appendix"]
mathjax: true
---

Boolean LP（0–1 线性规划）是 NP-hard 的，但它有一条特别干净的松弛理论。本文讲三件事：

1. **纯 Boolean LP 上，LP 松弛与 Lagrangian 松弛给出完全相同的界**（两个对偶问题是同一个）；
2. 由此得到**下界链与最优性认证**：不必枚举 $2^n$ 也能给出可证明的界与间隙；
3. 对偶变量的**影子价格解释**与 **reduced-cost 变量固定**。

一般凸优化的敏感性理论（扰动函数、灵敏度方程组、允许变化范围、退化）见 [敏感性分析与影子价格](2019-07-15-敏感性分析.md)，本文只保留 Boolean LP 特有的部分。

## Boolean LP 与两种松弛

**Boolean LP（0–1 线性规划）** 的标准形式：

$$
(P)\quad z^*=\min_{\boldsymbol x}\ \boldsymbol c^\top\boldsymbol x
\quad\text{s.t.}\quad \boldsymbol A\boldsymbol x\ge\boldsymbol b,\ \ \boldsymbol x\in\{0,1\}^n .
$$

$\le$ 型约束乘以 $-1$、等式拆成两条不等式、有界整数用二进制展开 $z=L+\sum_k2^kb_k$ 均可化到此形式，故不失一般性。可行域是**有限点集**，$z^*$ 一般难求（NP-hard）。

**LP 松弛**：把 $\boldsymbol x\in\{0,1\}^n$ 放宽为盒约束 $\boldsymbol 0\le\boldsymbol x\le\boldsymbol 1$，

$$
(P_{\rm LP})\quad z_{\rm LP}=\min_{\boldsymbol x}\ \boldsymbol c^\top\boldsymbol x
\quad\text{s.t.}\quad \boldsymbol A\boldsymbol x\ge\boldsymbol b,\ \ \boldsymbol 0\le\boldsymbol x\le\boldsymbol 1 .
$$

**Lagrangian 松弛**：对 $\boldsymbol A\boldsymbol x\ge\boldsymbol b$ 引入乘子 $\boldsymbol\lambda\ge\boldsymbol 0$，**保留** 0–1 约束，

$$
\theta(\boldsymbol\lambda)=\min_{\boldsymbol x\in\{0,1\}^n}\Bigl[\boldsymbol c^\top\boldsymbol x+\boldsymbol\lambda^\top(\boldsymbol b-\boldsymbol A\boldsymbol x)\Bigr],
\qquad
z_{\rm LR}=\max_{\boldsymbol\lambda\ge\boldsymbol 0}\ \theta(\boldsymbol\lambda).
$$

内层可按分量拆开（记 $\boldsymbol a_i$ 为 $\boldsymbol A$ 的第 $i$ 列）：

$$
\theta(\boldsymbol\lambda)=\boldsymbol b^\top\boldsymbol\lambda+\sum_{i=1}^{n}\min\bigl(0,\ c_i-\boldsymbol a_i^\top\boldsymbol\lambda\bigr),
$$

$\theta$ 是仿射函数的逐点下确界，故**凹**；$z_{\rm LR}$ 是凸优化（凹函数极大），且弱对偶给 $z_{\rm LR}\le z^*$。

## 等价性定理

> **定理.** 若 $(P_{\rm LP})$ 可行有界，则
> $$z_{\rm LR}=z_{\rm LP},$$
> 且更进一步：**$(P_{\rm LP})$ 的对偶问题与 Lagrangian 对偶是同一个问题**，最优 $\boldsymbol\lambda$ 就是 LP 的最优对偶解。

**证明（对偶同一）.** $(P_{\rm LP})$ 的对偶为

$$
\max_{\boldsymbol\lambda,\boldsymbol\mu}\ \boldsymbol b^\top\boldsymbol\lambda-\boldsymbol 1^\top\boldsymbol\mu
\quad\text{s.t.}\quad \boldsymbol A^\top\boldsymbol\lambda-\boldsymbol\mu\le\boldsymbol c,\ \ \boldsymbol\lambda\ge\boldsymbol 0,\ \boldsymbol\mu\ge\boldsymbol 0 .
$$

$\boldsymbol\mu$ 只出现在「$\mu_i\ge(\boldsymbol A^\top\boldsymbol\lambda)_i-c_i$ 且 $\mu_i\ge0$」中且系数为 $-1$，故最优取 $\mu_i=\max\bigl(0,(\boldsymbol A^\top\boldsymbol\lambda)_i-c_i\bigr)$。回代：

$$
\boldsymbol b^\top\boldsymbol\lambda-\sum_i\max\bigl(0,(\boldsymbol A^\top\boldsymbol\lambda)_i-c_i\bigr)
=\boldsymbol b^\top\boldsymbol\lambda+\sum_i\min\bigl(0,c_i-\boldsymbol a_i^\top\boldsymbol\lambda\bigr)
=\theta(\boldsymbol\lambda).
$$

于是 $(P_{\rm LP})$ 的对偶目标函数**逐点等于** $\theta$，两个对偶问题完全重合。LP 强对偶给出 $z_{\rm LP}=z_{\rm LR}$。$\blacksquare$

### 为什么必然成立：凸包只有一行

整个等价性的全部内容是

$$
\min_{\boldsymbol x\in[0,1]^n}\boldsymbol d^\top\boldsymbol x=\min_{\boldsymbol x\in\{0,1\}^n}\boldsymbol d^\top\boldsymbol x
\qquad\Longleftrightarrow\qquad
\operatorname{conv}\bigl(\{0,1\}^n\bigr)=[0,1]^n .
$$

线性函数在多面体上的最优必在顶点取得，而**盒的顶点恰是 0/1 点**。因此

$$
\theta(\boldsymbol\lambda)=\min_{\boldsymbol x\in\operatorname{conv}(\{0,1\}^n)}\bigl[\boldsymbol c^\top\boldsymbol x+\boldsymbol\lambda^\top(\boldsymbol b-\boldsymbol A\boldsymbol x)\bigr],
$$

Lagrangian 对偶本质上就是「在 $\operatorname{conv}(\{0,1\}^n)$ 上做 LP」，而对纯 Boolean LP 来说 $\operatorname{conv}$ 就是盒本身——与 LP 松弛的可行域完全一样，界自然相同。

**推论**：对纯 Boolean LP，Lagrangian 松弛**不可能**给出比 LP 松弛更紧的界。

## 数值算例一：界相同

$$
\max\ 3x_1+2x_2\quad\text{s.t.}\quad 2x_1+2x_2\le 3,\ \ \boldsymbol x\in\{0,1\}^2 .
$$

- 整数最优：$\boldsymbol x=(1,0)$，$z^*=3$。
- LP 松弛：顶点 $(1,\,0.5)$ 可行且最优，$z_{\rm LP}=3+1=4$。
- Lagrangian（对 $2x_1+2x_2\le3$ 松弛，$\lambda\ge0$，此时为**极小化** $\theta$）：

$$
\theta(\lambda)=3\lambda+\max(0,3-2\lambda)+\max(0,2-2\lambda),
\qquad
\min_{\lambda\ge0}\theta(\lambda)=\theta(1)=4 .
$$

故 $z_{\rm LR}=4=z_{\rm LP}$，界一致。注意 $\lambda=1$ 时子问题的解是 $x_1=1$、$x_2$ 任意（$x_2$ 的既约代价为 $2-2\lambda=0$）——**对偶最优给不出分数顶点 $(1,0.5)$**。这正是等价性的一个侧面：值相同，但对偶侧丢失了原问题的分数解信息。

## 对偶视角：下界链与最优性认证

### 下界链

沿用上文 $\min/\boldsymbol A\boldsymbol x\ge\boldsymbol b$ 记号，任一 $\boldsymbol\lambda\ge\boldsymbol 0$ 都给出合法下界：

$$
\theta(\boldsymbol\lambda)\ \le\ z_{\rm LP}=z_{\rm LR}\ \le\ z^*\ \le\ U .
$$

左侧不等号对**任意**乘子成立（弱对偶），右侧 $U=\boldsymbol c^\top\hat{\boldsymbol x}$ 是任一 Boolean 可行解的目标值。于是

$$
\boxed{L:=\theta(\boldsymbol\lambda)\ \le\ z^*\ \le\ U}
$$

**关键点**：下界不需要求解 Boolean LP，也不需要求解整个 LP——一次子问题（对 $\theta$ 求极小）加一个乘子 $\boldsymbol\lambda$ 就得到数学严格的下界。次梯度法每次迭代都在产出合法界，这是 Lagrangian 松弛作为「界机器」的实用价值。

### 最优性认证 (Certification)

设启发式（贪心、局部搜索、求解器启发式）给出可行解 $\hat{\boldsymbol x}$ 与上界 $U$，LP 松弛给出下界 $L=z_{\rm LP}$。则

$$
L\ \le\ z^*\ \le\ U,\qquad \text{对偶间隙}=U-L .
$$

- $U=L$ ⟹ $\hat{\boldsymbol x}$ **被认证为全局最优**，无需枚举 $2^n$；
- 否则 $U-L$ 是「当前解离最优最远差多少」的**定量保证**，相对间隙 $(U-L)/|U|$ 即启发式的近似比。

对偶间隙为零的一个常见充分条件：**LP 松弛存在整数最优顶点**（此时 $P_{\rm LP}$ 的某顶点落在 $\{0,1\}^n$）。反过来，间隙为正说明 LP 多面体切掉了整数包，需要割平面或分支。

### 数值算例二：4 变量背包

为直观起见，算例写成 $\max/\boldsymbol A\boldsymbol x\le\boldsymbol b$ 形式；与上文的 $\min$ 形式只差整体取负，对偶结论逐条对应（对 max 问题，对偶给的是**上界**）。

$$
\max\ 9x_1+7x_2+5x_3+3x_4
\quad\text{s.t.}\quad 5x_1+4x_2+3x_3+2x_4\le 6,\ \ \boldsymbol x\in\{0,1\}^4 .
$$

- **整数最优**：$\boldsymbol x=(0,1,0,1)$，重量 $6$，$z^*=10$（枚举 $2^4=16$ 可验证）。
- **LP 松弛**：$\boldsymbol x=(1,\,0.25,\,0,\,0)$，$z_{\rm LP}=9+1.75=10.75$。
- **对偶最优**：$z=1.75$、$\boldsymbol\mu=(0.25,0,0,0)$，对偶目标 $6\times1.75+0.25=10.75$。

| 量 | 值 | 含义 |
|--|--|--|
| 上界 $U$ | $10$ | 已找到的 Boolean 可行解 |
| 下界 $L$ | $10.75$ | 任何 Boolean 解都不可能更优（max 问题） |
| 间隙 $U-L$ | $0.75$ | 相对间隙 $7.5\%$，解未被认证 |
| $z^{*}=1.75$ | 容量影子价格 | 容量 $6\to7$ 时界改善 $1.75$（$10.75\to12.5$，可验） |
| $\mu_1^{*}=0.25$ | $x_1\le1$ 紧绷 | LP 中 $x_1=1$ 且想再要，被容量卡住 |

$x_2=0.25$ 是分数——正是这个分数顶点让间隙非零；$x_2$ 的既约代价为 $7-4\times1.75=0$，故它在 LP 中「无差异」地取到 $0.25$。

### 影子价格与变量固定

**(a) 资源扰动**。$z_i^{*}$（$\min$ 形式下的 $\lambda_i^{*}$）是约束 $i$ 的影子价格：右端放宽 $\Delta$ 时最优界改善约 $z_i^{*}\Delta$。它只在最优基不变的小范围内有效（允许范围见 [敏感性分析](2019-07-15-敏感性分析.md) §5.3）。

**(b) 变量界扰动**。$\mu_i^{*}$ 度量 $x_i\le1$ 的紧绷程度：$\mu_i^{*}>0$ ⟹ LP 最优中 $x_i=1$，收紧上界会损害目标；$\mu_i^{*}=0$ 且 $x_i=0$ ⟹ 该变量「倾向于不选」。

**(c) Reduced-cost 变量固定**。把 (a)(b) 用到离散搜索上，就是 B&B 中的变量固定。记既约代价 $r_j=c_j-\boldsymbol a_j^\top\boldsymbol\lambda$。对任意 Boolean 可行 $\boldsymbol x$，

$$
\boldsymbol c^\top\boldsymbol x\ \ge\ \boldsymbol b^\top\boldsymbol\lambda+\sum_j r_jx_j
\ \ge\ \theta(\boldsymbol\lambda)+\sum_j\max(0,r_j)\,x_j ,
$$

（第一个不等号来自 $\boldsymbol A\boldsymbol x\ge\boldsymbol b$ 与 $\boldsymbol\lambda\ge\boldsymbol 0$，第二个来自 $\min(0,r_j)\le r_jx_j$）。于是

$$
r_j>0\ \text{且}\ L+r_j>U
\quad\Longrightarrow\quad
\text{不存在优于 }U\text{ 的可行解取 }x_j=1,\ \text{可永久固定 }x_j=0 .
$$

镜像地，若 LP 最优中 $x_j=1$，把 $x_j$ 压到 $0$ 至少损失 $|r_j|$，故 $L+|r_j|>U$ 时可固定 $x_j=1$。这就是 reduced-cost fixing，能在分支前成批删变量。

## 等价性的实践含义

| | LP 松弛 | Lagrangian 松弛 |
|--|--|--|
| 界（纯 Boolean LP） | $z_{\rm LP}$ | 相同，$z_{\rm LR}=z_{\rm LP}$ |
| 求解方式 | 单纯形 / 内点，有限或多项式终止 | 次梯度 / 束方法，一般无有限终止 |
| 输出 | 界 + 分数原解 | 界 + 整数子问题解（通常不可行） |
| 可分解性 | 无（需整体求解 $\boldsymbol A$） | 强，$\theta$ 按 $i$ 分离，可并行/分布式 |
| 加割收紧 | 可以，割平面能单调逼近整数包 | 不能，界固定于所选的子问题 |

1. **界质量上无收益**。B&B 以 LP 松弛定界是正确的选择；任何「Lagrangian 松弛能得到更好界」的说法在纯 Boolean LP 上都是错的。
2. **价值在分解与规模**。$\theta(\boldsymbol\lambda)$ 天然按分量/按块分离：不必显式存储巨大的 $\boldsymbol A$，可在多商品流、设施选址、随机规划的场景分解中按块并行求解，而界与整体 LP 完全一致——等价性正是这种分解不损失界质量的保证。
3. **精确解 Lagrangian 对偶 = 解 LP 对偶**。次梯度、对偶上升、束方法只是「用一阶法解 LP 对偶」，收敛率 $O(1/\sqrt k)$ 量级；且只给对偶值，原解需 ergodic 平均或回代 LP 才能恢复。
4. **何时 Lagrangian 严格更强**：当松弛时保留的子问题不再是盒（例如保留背包约束）。此时 $\theta(\lambda)$ 相当于在子问题的凸包上取极小，可行域比 LP 松弛小，界可以严格更紧。例：

$$
\min\ -x_1-x_2-x_3\quad\text{s.t.}\quad 2(x_1+x_2+x_3)\le3\ (\text{留子问题}),\ \ x_1+x_2\ge1\ (\text{松弛}),\ \ \boldsymbol x\in\{0,1\}^3 .
$$

整数最优 $-1$（$2\sum x\le3$ 强制 $\sum x\le1$）；LP 松弛取 $(0.5,0.5,0.5)$ 得 $-1.5$；而 $\operatorname{conv}(X)=\{\boldsymbol x\ge0,\sum x\le1\}$ 与 $x_1+x_2\ge1$ 相交的最优为 $-1$，即 $z_{\rm LR}=-1>z_{\rm LP}=-1.5$，间隙被关闭。此时子问题是背包而不是盒，等价性破裂。

## 小结

纯 Boolean LP 中 LP 松弛与 Lagrangian 松弛的等价性不是巧合，而是「$\operatorname{conv}(\{0,1\}^n)=[0,1]^n$」这一几何事实的对偶表述：两个对偶问题逐点相同，故值相同、最优乘子相同。它划定了一条清晰的界线——**Lagrangian 在 Boolean LP 上换不来更紧的界，只换来可分解性**；一旦子问题不再是盒（如保留背包约束），等价性立即失效，Lagrangian 才可能真正更强。

同一个对偶却带来三项实用产出：任一乘子给出**可证明的下界**，上下界之差给出**最优性认证与近似比**，对偶变量给出**影子价格与 reduced-cost 变量固定**。一般凸优化的敏感性框架见 [敏感性分析与影子价格](2019-07-15-敏感性分析.md)。
