---
layout: post
title: "复合优化：近端算子、FISTA 与 ADMM"
category: Parameterization
categories: ["Parameterization", "Parameterization-Appendix"]
mathjax: true
---

**凸共轭**（Fenchel 共轭）与它的特例 **Legendre 变换**，以及由它导出的 Fenchel–Young 不等式、Moreau 分解与包络恒等式，是近端算法与对偶算法的公共语言。本文以复合优化 $\min f+g$ 为主线：§1–§4 从共轭、prox、ISTA/FISTA 走到 Moreau 分解与增广拉格朗日，§5 给出同一问题类的分裂求解法 ADMM。

## 1. 凸共轭与 Legendre 对偶

### 1.1 定义与 Fenchel–Young 不等式

设 $f:\mathbb{R}^n\to\mathbb{R}\cup\{+\infty\}$ 不恒为 $+\infty$。其**凸共轭**（Fenchel 共轭）为

$$
f^*(\boldsymbol{y}):=\sup_{\boldsymbol{x}\in\mathbb{R}^n}\Bigl\{\langle\boldsymbol{x},\boldsymbol{y}\rangle-f(\boldsymbol{x})\Bigr\}.
$$

要点三条：

- $f^*$ 恒为**闭凸**函数（一族仿射函数 $\boldsymbol{y}\mapsto\langle\boldsymbol{x},\boldsymbol{y}\rangle-f(\boldsymbol{x})$ 的逐点上确界），与 $f$ 是否凸无关；
- $f$ 可以取 $+\infty$（用于编码约束），此时 $\sup$ 只在 $\operatorname{dom}f$ 上取；
- 记 $f^{**}:=(f^*)^*$，则恒有 $f^{**}\le f$，且 **Fenchel–Moreau 定理**给出 $f^{**}=f$ 当且仅当 $f$ 闭且凸。

**Fenchel–Young 不等式**对任意 $\boldsymbol{x},\boldsymbol{y}$，
$$
f(\boldsymbol{x})+f^*(\boldsymbol{y})\ \ge\ \langle\boldsymbol{x},\boldsymbol{y}\rangle,
$$

且**等号成立当且仅当** $\boldsymbol{y}\in\partial f(\boldsymbol{x})$（$f$ 可微时即 $\boldsymbol{y}=\nabla f(\boldsymbol{x})$）。

这条不等式是整个对偶理论的起点：它把「$f$ 的上境图」与「$f^*$ 的上境图」用一张双曲抛物面隔开，两侧相切的位置就是次梯度。由它立刻得到

$$
f(\boldsymbol{x})=\sup_{\boldsymbol{y}}\Bigl\{\langle\boldsymbol{x},\boldsymbol{y}\rangle-f^*(\boldsymbol{y})\Bigr\}
=f^{**}(\boldsymbol{x}),
$$

即「$f$ 是其共轭的共轭」——闭凸函数可以由它的支撑超平面完全描述。

### 1.2 Legendre 对偶：共轭的古典形式

当 $f$ **严格凸、可微**且 $\nabla f$ 是 $\mathbb{R}^n\to\mathbb{R}^n$ 的双射时，$f^*$ 的 $\sup$ 由一阶条件唯一确定：

$$
\boldsymbol{y}=\nabla f(\boldsymbol{x})
\quad\Longrightarrow\quad
f^*(\boldsymbol{y})=\langle\nabla f^{-1}(\boldsymbol{y}),\boldsymbol{y}\rangle-f\bigl(\nabla f^{-1}(\boldsymbol{y})\bigr),
\qquad
\nabla f^*=(\nabla f)^{-1}.
$$

这就是经典的 **Legendre 变换**（也写作 $f^*(\boldsymbol{p})=\boldsymbol{p}\cdot\boldsymbol{x}-f(\boldsymbol{x})$，$\boldsymbol{p}=\nabla f$）。它只要求光滑严格凸，不要求 $f$ 有界或无约束以外的结构；一旦 $\nabla f$ 不满足满射（例如定义域有界、函数非光滑），Legendre 形式失效，必须回到 $\sup$ 定义——**这是凸共轭相对 Legendre 变换的推广之处**。

**例（二次型）**：$f(\boldsymbol{x})=\tfrac12\boldsymbol{x}^T\boldsymbol{Q}\boldsymbol{x}+\boldsymbol{b}^T\boldsymbol{x}+c$，$\boldsymbol{Q}\succ0$。由 $\boldsymbol{y}=\boldsymbol{Q}\boldsymbol{x}+\boldsymbol{b}$ 得 $\boldsymbol{x}=\boldsymbol{Q}^{-1}(\boldsymbol{y}-\boldsymbol{b})$，故

$$
f^*(\boldsymbol{y})=\tfrac12(\boldsymbol{y}-\boldsymbol{b})^T\boldsymbol{Q}^{-1}(\boldsymbol{y}-\boldsymbol{b})-c .
$$

特别地 $f=\tfrac12\lVert\cdot\rVert^2$ 时 $f^*=\tfrac12\lVert\cdot\rVert^2$（自共轭）。

## 2. 复合优化与近端算子

光滑目标的常规武器是牛顿法、拟牛顿法或 LM 迭代，等式约束再加乘子；但如果目标不是可微的呢，比如稀疏恢复里的问题：

$$
\min_{\boldsymbol{x}}\;\underbrace{\frac12\lVert \boldsymbol{A}\boldsymbol{x}-\boldsymbol{b}\rVert_2^2}_{f}+\underbrace{\lambda\lVert \boldsymbol{x}\rVert_1}_{g}.
\tag{Lasso}
$$

$f$ 光滑且 $\nabla f$ 是 $L$-Lipschitz 的，$g$ 凸但**不可微**。两半的性质不同：$f$ 提供曲率，$g$ 提供结构（稀疏、非负、约束）。这就是**复合优化 (composite optimization)**：

$$
\min_{\boldsymbol{x}}\; F(\boldsymbol{x}) := f(\boldsymbol{x}) + g(\boldsymbol{x}).
$$

### 2.1 次梯度

**直接套梯度法不行**——$g$ 没有梯度；退一步用次梯度法可以，但只能拿到 $O(1/\sqrt{k})$，而且把 $f$ 的曲率信息丢掉了，更糟的是它**不产生稀疏解**。

把 (Lasso) 写成 $F=f+g$，其中 $f=\frac12\lVert \boldsymbol{A}\boldsymbol{x}-\boldsymbol{b}\rVert_2^2$、$g=\lambda\lVert \boldsymbol{x}\rVert_1$。

$g$ 只是不可微，凸性还在，所以**次微分有闭式**，可以逐坐标写出：
$$
\partial\lVert \boldsymbol{x}\rVert_1=\bigl\{\boldsymbol{s}: s_i=\operatorname{sign}(x_i)\ (x_i\neq0),\quad s_i\in[-1,1]\ (x_i=0)\bigr\}.
$$

于是最直接的算法是把梯度法里的 $\nabla F$ 换成次梯度的任一元素（**次梯度法**）：

$$
\boldsymbol{x}^{k+1}=\boldsymbol{x}^{k}-\gamma_k\,\boldsymbol{s}^{k},
\qquad
\boldsymbol{s}^{k}\in\nabla f(\boldsymbol{x}^{k})+\partial g(\boldsymbol{x}^{k}).
$$

对 (Lasso) 取 $s_i=\operatorname{sign}(x_i)$（约定 $\operatorname{sign}(0)=0$）：

$$
\boldsymbol{x}^{k+1}=\boldsymbol{x}^{k}-\gamma_k\Bigl(\boldsymbol{A}^\top(\boldsymbol{A}\boldsymbol{x}^{k}-\boldsymbol{b})+\lambda\,\operatorname{sign}(\boldsymbol{x}^{k})\Bigr).
\tag{SG}
$$

每步一次 $\boldsymbol{A}$、一次 $\boldsymbol{A}^\top$、一次符号函数。它确实能解 (Lasso)：凸、目标有下界、$\gamma_k\to0$、$\sum_k\gamma_k=\infty$ 时，$\{F(\hat{\boldsymbol{x}}^k)\}$ 收敛到 $F^{*}$。

**收敛速率：只有 $O(1/\sqrt{k})$**

设 $\lVert \boldsymbol{s}^k\rVert_2\le G$，记号 $\hat{\boldsymbol{x}}^k$ 为前 $k$ 步的**历史最优**。由 $\lVert \boldsymbol{x}^{k+1}-\boldsymbol{x}^{*}\rVert^2\le\lVert \boldsymbol{x}^k-\boldsymbol{x}^{*}\rVert^2-2\gamma_k\bigl(F(\boldsymbol{x}^k)-F^{*}\bigr)+\gamma_k^2G^2$（凸性 + 展开平方）求和得

$$
F(\hat{\boldsymbol{x}}^k)-F^{*}
\le\frac{\lVert \boldsymbol{x}^0-\boldsymbol{x}^{*}\rVert^2+G^2\sum_{i\le k}\gamma_i^2}{2\sum_{i\le k}\gamma_i}.
$$

取 $\gamma_i=c/\sqrt{i}$，则 $\sum\gamma_i\approx 2c\sqrt{k}$、$\sum\gamma_i^2\approx c^2\ln k$，故

$$
F(\hat{\boldsymbol{x}}^k)-F^{*}=O\Bigl(\frac{1}{\sqrt{k}}\Bigr),
$$

分子里的 $\ln k$ 被 $\sqrt{k}$ 吞掉。这就是次梯度法的一般速率（与维数无关，但只到 $1/2$ 次幂）。它有两个立刻可见的后果：

- **$c$ 没法定.** 最优 $c$ 依赖 $\lVert \boldsymbol{x}^0-\boldsymbol{x}^{*}\rVert$ 与 $G$，两者都不知道。$c$ 太小则前期几乎不动，太大则前期剧烈振荡。
- **固定步长不收敛.** 常数 $\gamma$ 只能把迭代压到解的 $O(\gamma G)$ 邻域里，再近就不动了（上面的界里 $\sum\gamma_i^2/\sum\gamma_i\to\gamma/2\neq0$）。

**近端算子 (proximal operator)** 把"对不可微的 $g$ 走一步"与"对光滑的 $f$ 走一步"分开，每步都解一个强凸的子问题。

### 2.2 问题与假设

$$
\min_{\boldsymbol{x}\in\mathbb{R}^n}\; F(\boldsymbol{x}) = f(\boldsymbol{x}) + g(\boldsymbol{x}).
\tag{P}
$$

- **A1**：$f$ 凸、可微，$\nabla f$ 是 $L$-Lipschitz 的：
  $$
  \lVert \nabla f(\boldsymbol{x})-\nabla f(\boldsymbol{y})\rVert_2\le L\lVert \boldsymbol{x}-\boldsymbol{y}\rVert_2 .
  $$
  
- **A2**：$g$ 是闭的正常凸函数，可以非光滑。

$g\equiv 0$ 时 (P) 退化为光滑凸问题，牛顿法或 L-BFGS 更合适。复合方法的战场是 $g\not\equiv 0$ 且 $g$ 的 $\operatorname{prox}$ 有闭式解的情形：

| 问题 | $f$ | $g$ | $\operatorname{prox}_{\gamma g}$ |
| :--- | :--- | :--- | :--- |
| Lasso | $\frac12\lVert \boldsymbol{A}\boldsymbol{x}-\boldsymbol{b}\rVert^2$ | $\lambda\lVert \boldsymbol{x}\rVert_1$ | 软阈值 |
| 非负最小二乘 | $\frac12\lVert \boldsymbol{A}\boldsymbol{x}-\boldsymbol{b}\rVert^2$ | $I_{\{\boldsymbol{x}\ge\boldsymbol{0}\}}$ | 截断 |
| 稀疏非负分解 | $\frac12\lVert \boldsymbol{A}\boldsymbol{x}-\boldsymbol{b}\rVert^2$ | $\lambda\lVert \boldsymbol{x}\rVert_1+I_{\{\boldsymbol{x}\ge\boldsymbol{0}\}}$ | $\max\{v-\gamma\lambda,0\}$ |
| 组套索 | $\frac12\lVert \boldsymbol{A}\boldsymbol{x}-\boldsymbol{b}\rVert^2$ | $\lambda\sum_j\lVert \boldsymbol{x}_{G_j}\rVert_2$ | 逐组块收缩 |
| 矩阵补全 | $\frac12\lVert \mathcal{P}_\Omega(\boldsymbol{X}-\boldsymbol{M})\rVert_F^2$ | $\lambda\lVert \boldsymbol{X}\rVert_*$ | 奇异值软阈值 |
| 全变差去噪 | $\frac12\lVert \boldsymbol{x}-\boldsymbol{b}\rVert^2$ | $\lambda\lVert \boldsymbol{D}\boldsymbol{x}\rVert_1$ | 无闭式解（$\boldsymbol{D}$ 非正交） |

表中最后一行这类 $\operatorname{prox}$ 无闭式解的情形，可改走 §5 的分裂路线（ADMM）。

### 2.3 定义：近端算子

**定义.** 对 $\gamma>0$，$g$ 的近端算子为

$$
\operatorname{prox}_{\gamma g}(\boldsymbol{v})
:=\arg\min_{\boldsymbol{x}}\Bigl\{g(\boldsymbol{x})+\frac{1}{2\gamma}\lVert \boldsymbol{x}-\boldsymbol{v}\rVert_2^2\Bigr\}.
$$

$\gamma\to 0$ 时二次项占绝对主导，$\operatorname{prox}_{\gamma g}(\boldsymbol{v})\to\boldsymbol{v}$；$\gamma\to\infty$ 时退化为 $\arg\min g$。

由此得到最小化 $g$ 的**近端点算法 (proximal point algorithm)**：

$$
\boldsymbol{x}^{k+1}=\operatorname{prox}_{\gamma g}(\boldsymbol{x}^{k}),
$$

取 $\boldsymbol{x}^{*}$ 为任一极小点，由 $\frac{\boldsymbol{x}^k-\boldsymbol{x}^{k+1}}{\gamma}\in\partial g(\boldsymbol{x}^{k+1})$ 与 $g$ 的凸性：

$$
g(\boldsymbol{x}^{k+1})-g(\boldsymbol{x}^{*})\le\Bigl\langle\frac{\boldsymbol{x}^k-\boldsymbol{x}^{k+1}}{\gamma},\,\boldsymbol{x}^{k+1}-\boldsymbol{x}^{*}\Bigr\rangle
=\frac{1}{2\gamma}\Bigl(\lVert \boldsymbol{x}^k-\boldsymbol{x}^{*}\rVert^2-\lVert \boldsymbol{x}^{k+1}-\boldsymbol{x}^{*}\rVert^2-\lVert \boldsymbol{x}^{k+1}-\boldsymbol{x}^k\rVert^2\Bigr),
$$

丢掉负项并对 $k$ 求和

$$
g(\boldsymbol{x}^{k})-g(\boldsymbol{x}^{*})\le\frac{\lVert \boldsymbol{x}^0-\boldsymbol{x}^{*}\rVert^2}{2\gamma k}.
$$

这就是 $\operatorname{prox}$ 自带的 $O(1/k)$。

### 2.4 近端梯度法（ISTA）

把不动点条件写出来。由 §2.3 的近端算子定义，$\boldsymbol{x}^{*}$ 是 (P) 的解当且仅当对任意 $\gamma>0$

$$
\boldsymbol{x}^{*}=\operatorname{prox}_{\gamma g}\bigl(\boldsymbol{x}^{*}-\gamma\nabla f(\boldsymbol{x}^{*})\bigr),
$$

因为 $\frac{(\boldsymbol{x}^{*}-\gamma\nabla f)-\boldsymbol{x}^{*}}{\gamma}=-\nabla f(\boldsymbol{x}^{*})\in\partial g(\boldsymbol{x}^{*})$ 与 $\boldsymbol{0}\in\nabla f+\partial g$ 等价。把不动点迭代写开就是**近端梯度法**（$g=\lambda\lVert \cdot\rVert_1$ 时又称 ISTA，迭代软阈值算法）：

$$
\boldsymbol{x}^{k+1}=\operatorname{prox}_{\gamma g}\bigl(\boldsymbol{x}^{k}-\gamma\nabla f(\boldsymbol{x}^{k})\bigr).
$$

读法：先对光滑部分做一次梯度步，再对非光滑部分做一次近端步。梯度步可能把点推出 $\operatorname{dom}\,g$（比如推成负值），近端步把它拉回来。

**基本不等式.** 记 $\boldsymbol{y}_k:=\boldsymbol{x}^k$ 为第 $k$ 步的线性化点，$\boldsymbol{x}^{k+1}=\operatorname{prox}_{\gamma g}(\boldsymbol{y}_k-\gamma\nabla f(\boldsymbol{y}_k))$。由近端步的最优性，$\boldsymbol{s}:=\frac{\boldsymbol{y}_k-\boldsymbol{x}^{k+1}}{\gamma}-\nabla f(\boldsymbol{y}_k)\in\partial g(\boldsymbol{x}^{k+1})$。对 $g$ 用凸性、对 $f$ 用下降引理：

$$
\begin{aligned}
F(\boldsymbol{x}^{k+1})-F(\boldsymbol{y})
&\le\langle\boldsymbol{s},\boldsymbol{x}^{k+1}-\boldsymbol{y}\rangle
+\Bigl\langle\nabla f(\boldsymbol{y}_k),\boldsymbol{x}^{k+1}-\boldsymbol{y}\Bigr\rangle
+\frac{L}{2}\lVert \boldsymbol{x}^{k+1}-\boldsymbol{y}_k\rVert^2\\
&=\frac{1}{\gamma}\Bigl\langle\boldsymbol{y}_k-\boldsymbol{x}^{k+1},\,\boldsymbol{x}^{k+1}-\boldsymbol{y}\Bigr\rangle+\frac{L}{2}\lVert \boldsymbol{x}^{k+1}-\boldsymbol{y}_k\rVert^2\\
&=\frac{1}{2\gamma}\bigl(\lVert \boldsymbol{y}_k-\boldsymbol{y}\rVert^2-\lVert \boldsymbol{x}^{k+1}-\boldsymbol{y}\rVert^2\bigr)
+\Bigl(\frac{L}{2}-\frac{1}{2\gamma}\Bigr)\lVert \boldsymbol{x}^{k+1}-\boldsymbol{y}_k\rVert^2,
\end{aligned}
$$

最后一步用了 $2\langle\boldsymbol{y}_k-\boldsymbol{x}^{k+1},\boldsymbol{x}^{k+1}-\boldsymbol{y}\rangle=\lVert \boldsymbol{y}_k-\boldsymbol{y}\rVert^2-\lVert \boldsymbol{x}^{k+1}-\boldsymbol{y}\rVert^2-\lVert \boldsymbol{y}_k-\boldsymbol{x}^{k+1}\rVert^2$。当 $\gamma\le 1/L$ 时末项非正，于是

$$
\boxed{\;F(\boldsymbol{x}^{k+1})-F(\boldsymbol{y})\le\frac{1}{2\gamma}\bigl(\lVert \boldsymbol{y}_k-\boldsymbol{y}\rVert^2-\lVert \boldsymbol{x}^{k+1}-\boldsymbol{y}\rVert^2\bigr)\;}
\tag{PG}
$$

对一切 $\boldsymbol{y}$ 成立。$\gamma=1/L$ 时系数改成 $L/2$。这条不等式是后面 ISTA 与 FISTA 收敛性论证的引擎：ISTA 的收敛率、FISTA 的加速证明都用它，只是代入的 $\boldsymbol{y}$ 与权重的组织方式不同。

**收敛率.** 在 (PG) 中取 $\boldsymbol{y}=\boldsymbol{x}^{*}$，并用 $\boldsymbol{y}_k=\boldsymbol{x}^k$：

$$
F(\boldsymbol{x}^{k+1})-F^{*}\le\frac{L}{2}\bigl(\lVert \boldsymbol{x}^k-\boldsymbol{x}^{*}\rVert^2-\lVert \boldsymbol{x}^{k+1}-\boldsymbol{x}^{*}\rVert^2\bigr).
$$

对 $k=0,\dots,K-1$ 求和（望远镜），再用 $F(\boldsymbol{x}^K)$ 单调递减（上式取 $\boldsymbol{y}=\boldsymbol{x}^k$ 得 $F(\boldsymbol{x}^{k+1})\le F(\boldsymbol{x}^k)$）：

$$
F(\boldsymbol{x}^{K})-F^{*}\le\frac{L\lVert \boldsymbol{x}^0-\boldsymbol{x}^{*}\rVert^2}{2K}.
\tag{ISTA}
$$

**$O(1/k)$，与次梯度法的 $O(1/\sqrt{k})$ 相比提高一档。**

## 3. Moreau 分解与增广拉格朗日

### 3.1 Moreau 分解

$\operatorname{prox}$ 与共轭函数 $g^*$ 之间有一条恒等式，它同时解释三件事：软阈值为什么是「原向量减去投影」、$\operatorname{prox}$ 与投影的对偶关系、以及怎么算共轭函数的 prox。

**定理（Moreau 分解）**：对任意 $\boldsymbol{v}$ 与 $\gamma>0$，

$$
\boldsymbol{v}=\operatorname{prox}_{\gamma g}(\boldsymbol{v})+\gamma\,\operatorname{prox}_{\gamma^{-1}g^{*}}\!\Bigl(\frac{\boldsymbol{v}}{\gamma}\Bigr),
$$

即 $\operatorname{prox}_{\gamma g}(\boldsymbol{v})=\boldsymbol{v}-\gamma\,\operatorname{prox}_{\gamma^{-1}g^*}(\boldsymbol{v}/\gamma)$，其中 $g^*(\boldsymbol{y})=\sup_{\boldsymbol{x}}\{\langle\boldsymbol{x},\boldsymbol{y}\rangle-g(\boldsymbol{x})\}$。

**证明**：用 $\frac{1}{2\gamma}\lVert \boldsymbol{x}-\boldsymbol{v}\rVert^2=\sup_{\boldsymbol{y}}\{\langle\boldsymbol{x}-\boldsymbol{v},\boldsymbol{y}\rangle-\frac{\gamma}{2}\lVert \boldsymbol{y}\rVert^2\}$ 与 Fenchel 对偶（凸–凹的极小极大可交换）：

$$
\begin{aligned}
\min_{\boldsymbol{x}}\Bigl\{g(\boldsymbol{x})+\frac{1}{2\gamma}\lVert \boldsymbol{x}-\boldsymbol{v}\rVert^2\Bigr\}
&=\min_{\boldsymbol{x}}\sup_{\boldsymbol{y}}\Bigl\{g(\boldsymbol{x})+\langle\boldsymbol{x},\boldsymbol{y}\rangle-\langle\boldsymbol{v},\boldsymbol{y}\rangle-\frac{\gamma}{2}\lVert \boldsymbol{y}\rVert^2\Bigr\}\\
&=\sup_{\boldsymbol{y}}\Bigl\{-g^*(-\boldsymbol{y})-\langle\boldsymbol{v},\boldsymbol{y}\rangle-\frac{\gamma}{2}\lVert \boldsymbol{y}\rVert^2\Bigr\}.
\end{aligned}
$$

令 $\boldsymbol{z}=-\boldsymbol{y}$，内层是

$$
\arg\min_{\boldsymbol{z}}\Bigl\{g^*(\boldsymbol{z})+\frac{\gamma}{2}\Bigl\lVert \boldsymbol{z}-\frac{\boldsymbol{v}}{\gamma}\Bigr\rVert^2\Bigr\}
=\operatorname{prox}_{\gamma^{-1}g^*}\Bigl(\frac{\boldsymbol{v}}{\gamma}\Bigr)=:\boldsymbol{z}^{*} .
$$

原问题与对偶的最优点由内层 $\sup$ 的驻点条件联系：$\boldsymbol{y}=(\boldsymbol{x}-\boldsymbol{v})/\gamma$，故 $\boldsymbol{z}^{*}=(\boldsymbol{v}-\boldsymbol{x}^{*})/\gamma$，即 $\boldsymbol{x}^{*}=\boldsymbol{v}-\gamma\boldsymbol{z}^{*}$，证毕。

### 3.2 增广拉格朗日 = 对偶侧的 Moreau 平滑

等式约束问题 $\min f(\boldsymbol{x})$ s.t. $\boldsymbol{A}\boldsymbol{x}=\boldsymbol{b}$ 的对偶函数

$$
\theta(\boldsymbol{\lambda})=\inf_{\boldsymbol{x}}\bigl\{f(\boldsymbol{x})-\boldsymbol{\lambda}^T(\boldsymbol{A}\boldsymbol{x}-\boldsymbol{b})\bigr\}
$$

未必可微：$\inf$ 与微分不可交换时，$\theta$ 在 $\boldsymbol{\lambda}^{*}$ 附近可能只有次梯度，更谈不上梯度 Lipschitz。修补方式是给目标加二次罚项，而这件事在对偶侧可以精确说出来。记 $\boldsymbol{c}=\boldsymbol{A}\boldsymbol{x}-\boldsymbol{b}$，对任意 $\boldsymbol{\lambda}$：

$$
-\boldsymbol{\lambda}^T\boldsymbol{c}+\frac{\mu}{2}\lVert \boldsymbol{c}\rVert_2^2
=\max_{\boldsymbol{\nu}}\Bigl\{-\boldsymbol{\nu}^T\boldsymbol{c}-\frac{1}{2\mu}\lVert \boldsymbol{\nu}-\boldsymbol{\lambda}\rVert_2^2\Bigr\},
\qquad\text{极大点}\ \ \boldsymbol{\nu}=\boldsymbol{\lambda}-\mu\boldsymbol{c}.
$$

右端是「线性项 + 以 $\boldsymbol{\lambda}$ 为锚点的二次回拉」，极大点正是增广拉格朗日内层驻点的有效乘子。代回 $\inf_{\boldsymbol{x}}$ 并交换 $\inf$ 与 $\max$（凸–凹，Slater 下成立）：

$$
\theta_\mu(\boldsymbol{\lambda}):=\inf_{\boldsymbol{x}}\Bigl\{f(\boldsymbol{x})-\boldsymbol{\lambda}^T\boldsymbol{c}+\frac{\mu}{2}\lVert \boldsymbol{c}\rVert_2^2\Bigr\}
=\max_{\boldsymbol{\nu}}\Bigl\{\theta(\boldsymbol{\nu})-\frac{1}{2\mu}\lVert \boldsymbol{\nu}-\boldsymbol{\lambda}\rVert_2^2\Bigr\}
=-e_{\mu^{-1}(-\theta)}(\boldsymbol{\lambda}),
$$

末式即把 Moreau 包络（见附录 D(e)）换成凹函数（$\theta$ 凹，故 $-\theta$ 凸），平滑参数为 $\mu$。

于是罚项的作用一目了然：**它在对偶侧给 $\theta$ 加一个以当前 $\boldsymbol{\lambda}$ 为锚点的二次正则**；原侧与之对应的是 $\mu\boldsymbol{A}^T\boldsymbol{A}$ 带来的强凸化。把这里的联合极小化拆成对两个块的交替极小化，就是 §5 的 ADMM。

## 4. Nesterov 加速与 FISTA

### 4.1 加速从哪来：下界、多项式与动量

**下界.** 对 $L$-光滑凸函数，任何只使用一阶信息（$f$ 值与 $\nabla f$）的算法在最坏情形下都有

$$
f(\boldsymbol{x}^k)-f^{*}\;\ge\;\Omega\Bigl(\frac{L\lVert \boldsymbol{x}^0-\boldsymbol{x}^{*}\rVert^2}{k^2}\Bigr),
$$

即 $O(1/k)$ 的梯度法不是最优的，**$O(1/k^2)$** 才是一阶方法的天花板。

### 4.2 Nesterov 的加速梯度格式

$g\equiv 0$（光滑凸）时，Nesterov 格式为（$k\ge 1$，$\boldsymbol{x}^0=\boldsymbol{x}^{-1}$）：

$$
\begin{aligned}
\boldsymbol{y}_k&=\boldsymbol{x}^{k}+\frac{k-1}{k+2}\bigl(\boldsymbol{x}^{k}-\boldsymbol{x}^{k-1}\bigr),\\
\boldsymbol{x}^{k+1}&=\boldsymbol{y}_k-\frac{1}{L}\nabla f(\boldsymbol{y}_k),
\end{aligned}
\qquad
f(\boldsymbol{x}^{k})-f^{*}\le\frac{2L\lVert \boldsymbol{x}^0-\boldsymbol{x}^{*}\rVert^2}{(k+1)^2}.
$$

动量系数 $\frac{k-1}{k+2}\to 1$：前期几乎按梯度法走（$k=1$ 时系数为 $0$，就是普通梯度步），后期动量接近满格。

### 4.3 FISTA

把 §4.2 的动量套到 §2.4 的近端梯度步上，就得到 **FISTA**（快速迭代软阈值算法）。

对 §2.2 的 (P)：
$$
\begin{aligned}
\boldsymbol{x}^{k}&=\operatorname{prox}_{\gamma g}\bigl(\boldsymbol{y}_{k}-\gamma\nabla f(\boldsymbol{y}_{k})\bigr),\\
t_{k+1}&=\frac{1+\sqrt{1+4t_{k}^{2}}}{2},\\
\boldsymbol{y}_{k+1}&=\boldsymbol{x}^{k}+\frac{t_{k}-1}{t_{k+1}}\bigl(\boldsymbol{x}^{k}-\boldsymbol{x}^{k-1}\bigr),
\end{aligned}
\qquad \boldsymbol{y}_1=\boldsymbol{x}^0,\ t_1=1,\ \gamma=\frac{1}{L}.
$$

两处与 Nesterov 格式的差别：

- 两个序列：$\boldsymbol{y}_k$ 是**外推点**（只进入 $\nabla f$ 与 prox），$\boldsymbol{x}^k$ 是**近端梯度步的输出**，动量加在 $\boldsymbol{x}$ 序列上（$\boldsymbol{x}^k-\boldsymbol{x}^{k-1}$）。这是梯度映射意义上的两序列写法，在 $g\equiv0$ 时与 Nesterov 格式同阶（$t_k$ 与 $(k+1)/2$ 只差常数）。每步只多算一个动量系数、一次向量加法，**代价与 ISTA 相同**。
- 系数由 $t$ 的递推给出。$t_{k+1}$ 是 $t^2-t-t_k^2=0$ 的正根，故

$$
t_{k+1}^2-t_{k+1}=t_k^2,
\qquad
t_k\approx\frac{k+1}{2}\ \ (k\ \text{大}),
\qquad
\frac{t_k-1}{t_{k+1}}\to 1-\frac{3}{k}.
$$

$t_k$ 是多项式次数的记账变量：它让每一步的权重按 $t_k^2\sim k^2/4$ 累加，**从而把 $O(1/k)$ 的总量摊成 $O(1/k^2)$。**

**定理（FISTA 收敛率）** $\gamma=1/L$。FISTA 满足
$$
F(\boldsymbol{x}^{k})-F^{*}\le\frac{2L\lVert \boldsymbol{x}^{0}-\boldsymbol{x}^{*}\rVert^{2}}{(k+1)^{2}} .
\tag{FISTA}
$$

**证明骨架.** 只需两条引理。

*引理 1（§2.4 的 (PG)）.* 对任意 $\boldsymbol{y}$，$F(\boldsymbol{x}^{k})-F(\boldsymbol{y})\le\frac{1}{2\gamma}\bigl(\lVert \boldsymbol{y}_k-\boldsymbol{y}\rVert^2-\lVert \boldsymbol{x}^{k}-\boldsymbol{y}\rVert^2\bigr)$。

*引理 2（动量恒等式）.* 记 $\boldsymbol{u}_k=\boldsymbol{x}^k-\boldsymbol{x}^{*}$，$\beta_k=(t_k-1)/t_{k+1}$，则 $\boldsymbol{y}_{k+1}-\boldsymbol{x}^{*}=(1+\beta_k)\boldsymbol{u}_k-\beta_k\boldsymbol{u}_{k-1}$，展开平方得
$$
\lVert \boldsymbol{y}_{k+1}-\boldsymbol{x}^{*}\rVert^{2}
=(1+\beta_k)\lVert \boldsymbol{u}_k\rVert^{2}-\beta_k\lVert \boldsymbol{u}_{k-1}\rVert^{2}
+\beta_k(1+\beta_k)\lVert \boldsymbol{x}^{k}-\boldsymbol{x}^{k-1}\rVert^{2},
$$

（验证：右端 $=(1+\beta)^2\lVert \boldsymbol{u}_k\rVert^2+\beta^2\lVert \boldsymbol{u}_{k-1}\rVert^2-2\beta(1+\beta)\langle\boldsymbol{u}_k,\boldsymbol{u}_{k-1}\rangle$，正是 $\lVert (1+\beta)\boldsymbol{u}_k-\beta\boldsymbol{u}_{k-1}\rVert^2$）。

把引理 1 与引理 2 代入归纳假设 $F(\boldsymbol{x}^{k})-F^{*}\le\frac{2L\lVert \boldsymbol{x}^0-\boldsymbol{x}^{*}\rVert^2}{(k+1)^2}$，用 $t_{k+1}^2-t_{k+1}=t_k^2$ 把 $\beta_k$ 的交叉项与 $\lVert \boldsymbol{x}^k-\boldsymbol{x}^{k-1}\rVert$ 项配成完全平方，剩下的不等式恰好可以整理成 $t_{k+1}^2\bigl(F(\boldsymbol{x}^{k+1})-F^{*}\bigr)\le\frac{L}{2}\lVert \boldsymbol{x}^0-\boldsymbol{x}^{*}\rVert^2$；再用 $t_{k+1}\ge(k+2)/2$ 得到 (FISTA)。

注意 (FISTA) 的常数是 $2L$、(ISTA) 的是 $L/2$：**加速的收益在 $k$ 较大时才体现**，小 $k$ 时 ISTA 的界更紧。

## 5. 交替方向乘子法（ADMM）

**交替方向乘子法 (Alternating Direction Method of Multipliers, ADMM)** 可视为增广拉格朗日法在**变量分裂**情形下的实现：把「两项缠在同一变量上」的困难问题拆成两个子问题，交替对各自变量做极小化，再更新乘子。

### 5.1 原形式

许多实际能量可写成**同一变量上的两项之和**：

$$
\min_{\boldsymbol{x}}\; f(\boldsymbol{x}) + g(\boldsymbol{x}).
$$

典型情形：

- $f$ **光滑**，$g$ **非光滑**无法对 $f+g$ 直接做牛顿法；
- $f$ 与 $g$ 各自有高效的 **proximal 算子**或闭式极小化，但**合在一起**没有；
- 参数化中常见 $f(\boldsymbol{x}) + g(\boldsymbol{D}\boldsymbol{x})$（$\boldsymbol{D}$ 为差分/梯度算子）：$f$ 在变量 $\boldsymbol{x}$ 上简单，$g$ 在「图像梯度」$\boldsymbol{D}\boldsymbol{x}$ 上简单，直接联合优化仍困难。

若对 $f+g$ 整体调用 ALM 或牛顿法，每步都要同时处理光滑项与非光滑项（或跨算子 $\boldsymbol{D}$ 的耦合），内层代价高、数值不稳。**ADMM 的思路是引入辅助变量，把两项拆到不同变量上，再用线性等式把它们绑在一起。**

### 5.2 分裂形式

引入辅助变量 $\boldsymbol{z}$，将原问题**等价**改写为

$$
\min_{\boldsymbol{x},\,\boldsymbol{z}}\; f(\boldsymbol{x}) + g(\boldsymbol{z})
\quad\text{s.t.}\quad \boldsymbol{x} - \boldsymbol{z} = \boldsymbol{0}.
$$

在约束 $\boldsymbol{x}=\boldsymbol{z}$ 满足时，目标恰为 $f(\boldsymbol{x})+g(\boldsymbol{x})$，故与原形式等价；分裂后 $f$ 只出现在 $\boldsymbol{x}$ 上、$g$ 只出现在 $\boldsymbol{z}$ 上，为交替求解创造条件。

对约束 $\boldsymbol{x}-\boldsymbol{z}=\boldsymbol{0}$ 套用增广拉格朗日的模板（约束记为 $\boldsymbol{c}(\boldsymbol{x},\boldsymbol{z})=\boldsymbol{x}-\boldsymbol{z}$）：

$$
\mathcal{L}_c(\boldsymbol{x},\boldsymbol{z},\boldsymbol{\lambda})
:= f(\boldsymbol{x}) + g(\boldsymbol{z})
- \boldsymbol{\lambda}^T(\boldsymbol{x}-\boldsymbol{z})
+ \frac{c}{2}\lVert \boldsymbol{x}-\boldsymbol{z}\rVert_2^2.
$$

**标准 ALM** 每步联合极小化 $\mathcal{L}_c$ over $(\boldsymbol{x},\boldsymbol{z})$，再做乘子步 $\boldsymbol{\lambda}^{k+1}=\boldsymbol{\lambda}^{k}-c(\boldsymbol{x}^{k+1}-\boldsymbol{z}^{k+1})$；**ADMM** 改为**交替**极小化——先固定 $\boldsymbol{z}^k$ 优化 $\boldsymbol{x}$，再固定 $\boldsymbol{x}^{k+1}$ 优化 $\boldsymbol{z}$：

$$
\begin{aligned}
\boldsymbol{x}^{k+1} &= \arg\min_{\boldsymbol{x}}\;
\Bigl\{ f(\boldsymbol{x}) + \frac{c}{2}\bigl\lVert \boldsymbol{x}-\boldsymbol{z}^k-\boldsymbol{\lambda}^k/c\bigr\rVert_2^2 \Bigr\}, \\\\
\boldsymbol{z}^{k+1} &= \arg\min_{\boldsymbol{z}}\;
\Bigl\{ g(\boldsymbol{z}) + \frac{c}{2}\bigl\lVert \boldsymbol{x}^{k+1}-\boldsymbol{z}+\boldsymbol{\lambda}^k/c\bigr\rVert_2^2 \Bigr\}, \\\\
\boldsymbol{\lambda}^{k+1} &= \boldsymbol{\lambda}^k - c\bigl(\boldsymbol{x}^{k+1}-\boldsymbol{z}^{k+1}\bigr).
\end{aligned}
$$

两处符号都来自 $\mathcal{L}_c$ 的负号：$\boldsymbol{x}$-步把 $\boldsymbol{x}$ 拉向 $\boldsymbol{z}^k+\boldsymbol{\lambda}^k/c$，故式中出现 $-\boldsymbol{\lambda}^k/c$；$\boldsymbol{z}$-步把 $\boldsymbol{z}$ 拉向 $\boldsymbol{x}^{k+1}-\boldsymbol{\lambda}^k/c$，故式中出现 $+\boldsymbol{\lambda}^k/c$。

$\boldsymbol{x}$-步与 $\boldsymbol{z}$-步各自是「原项 + 二次近端项」，记 $\boldsymbol{u}^k=\boldsymbol{\lambda}^k/c$，常写成

$$
\boldsymbol{x}^{k+1} = \operatorname{prox}_{f/c}\!\bigl(\boldsymbol{z}^k + \boldsymbol{u}^k\bigr),
\qquad
\boldsymbol{z}^{k+1} = \operatorname{prox}_{g/c}\!\bigl(\boldsymbol{x}^{k+1} - \boldsymbol{u}^k\bigr),
\qquad
\boldsymbol{u}^{k+1}=\boldsymbol{u}^k-\bigl(\boldsymbol{x}^{k+1}-\boldsymbol{z}^{k+1}\bigr),
$$

其中 $\operatorname{prox}_{h/c}(\boldsymbol{v})=\arg\min_{\boldsymbol{u}} h(\boldsymbol{u})+\frac{c}{2}\lVert \boldsymbol{u}-\boldsymbol{v}\rVert_2^2$（与 §2.3 同，$\gamma=1/c$）。乘子更新与 ALM 完全相同；差别在于 $\boldsymbol{x}$、$\boldsymbol{z}$ **不同时**做内层极小化。

### 5.3 一般分裂形式

$\boldsymbol{x}=\boldsymbol{z}$ 只是最常用的一种分裂。更一般地取 $\boldsymbol{A}\boldsymbol{x}+\boldsymbol{B}\boldsymbol{z}=\boldsymbol{c}$：

$$
\begin{aligned}
\min_{\boldsymbol{x},\boldsymbol{z}}\quad & f(\boldsymbol{x})+g(\boldsymbol{z})\\
\text{s.t.}\quad & \boldsymbol{A}\boldsymbol{x}+\boldsymbol{B}\boldsymbol{z}=\boldsymbol{c}.
\end{aligned}
$$

$\boldsymbol{A}=\boldsymbol{I}$、$\boldsymbol{B}=-\boldsymbol{I}$、$\boldsymbol{c}=\boldsymbol{0}$ 回到 $\boldsymbol{x}=\boldsymbol{z}$；取 $\boldsymbol{A}=\boldsymbol{D}$、$\boldsymbol{B}=-\boldsymbol{I}$ 得 $\boldsymbol{D}\boldsymbol{x}=\boldsymbol{z}$（全变差、按块分布式问题的通用写法）。按本篇的负号约定，增广拉格朗日写成

$$
\mathcal{L}_c(\boldsymbol{x},\boldsymbol{z},\boldsymbol{\lambda})
=f(\boldsymbol{x})+g(\boldsymbol{z})
-\boldsymbol{\lambda}^T\bigl(\boldsymbol{A}\boldsymbol{x}+\boldsymbol{B}\boldsymbol{z}-\boldsymbol{c}\bigr)
+\frac{c}{2}\bigl\lVert \boldsymbol{A}\boldsymbol{x}+\boldsymbol{B}\boldsymbol{z}-\boldsymbol{c}\bigr\rVert_2^2 .
$$

ALM 每轮对 $(\boldsymbol{x},\boldsymbol{z})$ **联合**极小化，再做乘子步 $\boldsymbol{\lambda}^{k+1}=\boldsymbol{\lambda}^k-c(\boldsymbol{A}\boldsymbol{x}^{k+1}+\boldsymbol{B}\boldsymbol{z}^{k+1}-\boldsymbol{c})$；ADMM 把联合极小化换成**交替**极小化，且每步都用**最新**的块（Gauss–Seidel 而非 Jacobi）：

$$
\begin{aligned}
\boldsymbol{x}^{k+1}&=\arg\min_{\boldsymbol{x}}\;\mathcal{L}_c(\boldsymbol{x},\boldsymbol{z}^{k},\boldsymbol{\lambda}^{k}), \\\\
\boldsymbol{z}^{k+1}&=\arg\min_{\boldsymbol{z}}\;\mathcal{L}_c(\boldsymbol{x}^{k+1},\boldsymbol{z},\boldsymbol{\lambda}^{k}), \\\\
\boldsymbol{\lambda}^{k+1}&=\boldsymbol{\lambda}^{k}-c\bigl(\boldsymbol{A}\boldsymbol{x}^{k+1}+\boldsymbol{B}\boldsymbol{z}^{k+1}-\boldsymbol{c}\bigr).
\end{aligned}
$$

交替后每个子问题只对一个块极小化，形如「$f$ + 二次」或「$g$ + 二次」，通常有闭式解或只需解一个线性系统；代价是收敛性要单独论证——凸、闭、正常且鞍点存在时 ADMM 收敛，遍历意义下最优性间隙为 $O(1/k)$。

### 5.4 缩放形式：记 $\boldsymbol{r}=\boldsymbol{A}\boldsymbol{x}+\boldsymbol{B}\boldsymbol{z}-\boldsymbol{c}$

实现里不直接维护 $\boldsymbol{\lambda}$，而用**缩放对偶变量** $\boldsymbol{u}=\boldsymbol{\lambda}/c$：$c$ 会调，$\boldsymbol{\lambda}$ 的量级跟着 $c$ 变，$\boldsymbol{u}$ 则对 $c$ 不敏感。把 $\boldsymbol{r}$ 代进 $\mathcal{L}_c$：

$$
\mathcal{L}_c=f(\boldsymbol{x})+g(\boldsymbol{z})+\frac{c}{2}\bigl\lVert \boldsymbol{r}-\boldsymbol{u}\bigr\rVert_2^2-\frac{c}{2}\lVert \boldsymbol{u}\rVert_2^2
$$

（展开得 $-c\langle\boldsymbol{r},\boldsymbol{u}\rangle=-\boldsymbol{\lambda}^T\boldsymbol{r}$，多出的 $-\frac{c}{2}\lVert \boldsymbol{u}\rVert^2$ 与 $\boldsymbol{r}$ 的二次项组合后，与上面的 $\boldsymbol{\lambda}$ 形式只差常数）。三步相应为

$$
\begin{aligned}
\boldsymbol{x}^{k+1}&=\arg\min_{\boldsymbol{x}}\Bigl\{f(\boldsymbol{x})+\frac{c}{2}\bigl\lVert \boldsymbol{A}\boldsymbol{x}+\boldsymbol{B}\boldsymbol{z}^{k}-\boldsymbol{c}-\boldsymbol{u}^{k}\bigr\rVert_2^2\Bigr\}, \\\\
\boldsymbol{z}^{k+1}&=\arg\min_{\boldsymbol{z}}\Bigl\{g(\boldsymbol{z})+\frac{c}{2}\bigl\lVert \boldsymbol{A}\boldsymbol{x}^{k+1}+\boldsymbol{B}\boldsymbol{z}-\boldsymbol{c}-\boldsymbol{u}^{k}\bigr\rVert_2^2\Bigr\}, \\\\
\boldsymbol{u}^{k+1}&=\boldsymbol{u}^{k}-\bigl(\boldsymbol{A}\boldsymbol{x}^{k+1}+\boldsymbol{B}\boldsymbol{z}^{k+1}-\boldsymbol{c}\bigr).
\end{aligned}
$$

注意 $\boldsymbol{r}-\boldsymbol{u}$ 与 $\boldsymbol{u}^{k+1}$ 里的**减号**：若改用 $+\boldsymbol{\lambda}^T\boldsymbol{r}$ 的约定，则写成 $\boldsymbol{r}+\boldsymbol{u}$、$\boldsymbol{u}\leftarrow\boldsymbol{u}+\boldsymbol{r}$，两套写法只差 $\boldsymbol{u}$ 的符号。除以 $c$ 看：$\boldsymbol{x}$ 步是 $f/c$ 的 prox，$\boldsymbol{z}$ 步是 $g/c$ 的 prox——**ADMM 就是 prox 的交替求值**，把一个难算的 $\operatorname{prox}_{(f+g)/c}$ 换成两个易算的 prox 反复调用。

### 5.5 计算举例：Circle Pattern 相干角系统 QP

相干角系统这一步要在满足内角和与顶点角和的前提下，找最接近原始角的 $\hat{\boldsymbol{\alpha}}$：

$$
\min_{\boldsymbol{x}}\ \frac12\lVert \boldsymbol{x}-\boldsymbol{\alpha}\rVert_2^2
\quad\text{s.t.}\quad
\underbrace{\boldsymbol{A}\boldsymbol{x}=\boldsymbol{b}}_{\text{三角内角和}=\pi,\ \text{顶点角和}=\widehat\Theta_i},\qquad
\boldsymbol{x}\ge\boldsymbol{0},\qquad
\underbrace{\boldsymbol{D}\boldsymbol{x}\le\pi}_{\text{local Delaunay}} .
$$

$\boldsymbol{x}\in\mathbb{R}^{3|F|}$，$\boldsymbol{A}$ 每行 3 个非零元、$\boldsymbol{D}$ 每行 2 个（内边两侧的角）。

目标 Hessian 是 $\boldsymbol{I}$，所以这本质上是把 $\boldsymbol{\alpha}$ **投影到多面体上**。

两条不等式用松弛吸收：$\boldsymbol{x}=\boldsymbol{w}\ (\boldsymbol{w}\ge\boldsymbol{0})$、$\boldsymbol{D}\boldsymbol{x}+\boldsymbol{s}=\pi\ (\boldsymbol{s}\ge\boldsymbol{0})$，
则每步都有闭式：
$$
\begin{aligned}
\boldsymbol{x}^{k+1}&=\Bigl[\boldsymbol{I}+c\bigl(\boldsymbol{A}^\top\boldsymbol{A}+\boldsymbol{D}^\top\boldsymbol{D}+\boldsymbol{I}\bigr)\Bigr]^{-1}
\Bigl(\boldsymbol{\alpha}+c\boldsymbol{A}^\top(\boldsymbol{b}+\boldsymbol{u}^{k})+c\boldsymbol{D}^\top(\pi-\boldsymbol{s}^{k}-\boldsymbol{v}^{k})+c(\boldsymbol{w}^{k}-\boldsymbol{t}^{k})\Bigr), \\\\
\boldsymbol{w}^{k+1}&=\max\{\boldsymbol{0},\ \boldsymbol{x}^{k+1}-\boldsymbol{t}^{k}\},\qquad
\boldsymbol{s}^{k+1}=\max\{\boldsymbol{0},\ \pi-\boldsymbol{D}\boldsymbol{x}^{k+1}-\boldsymbol{v}^{k}\}, \\\\
\boldsymbol{u}^{k+1}&=\boldsymbol{u}^{k}+\boldsymbol{A}\boldsymbol{x}^{k+1}-\boldsymbol{b},\quad
\boldsymbol{v}^{k+1}=\boldsymbol{v}^{k}+\boldsymbol{D}\boldsymbol{x}^{k+1}+\boldsymbol{s}^{k+1}-\pi,\quad
\boldsymbol{t}^{k+1}=\boldsymbol{t}^{k}+\boldsymbol{x}^{k+1}-\boldsymbol{w}^{k+1}.
\end{aligned}
$$

### 5.6 分布式：全局变量一致性形式（Consensus ADMM）

ADMM 在分布式计算中最常用的形态是**全局变量一致性**：把全局问题按数据或子问题拆到 $N$ 个节点，每个节点只有自己的局部目标 $f_i$，再用一致性约束把所有局部变量绑到同一个全局变量 $\boldsymbol{z}$ 上：

$$
\min_{\boldsymbol{x}_1,\dots,\boldsymbol{x}_N,\boldsymbol{z}}\ \sum_{i=1}^{N} f_i(\boldsymbol{x}_i)
\quad\text{s.t.}\quad
\boldsymbol{x}_i-\boldsymbol{z}=\boldsymbol{0},\quad i=1,\dots,N .
$$

按缩放形式（$\boldsymbol{u}_i=\boldsymbol{\lambda}_i/c$）展开，三步为

$$
\begin{aligned}
\boldsymbol{x}_i^{k+1} &= \arg\min_{\boldsymbol{x}}\Bigl\{ f_i(\boldsymbol{x})+\frac{c}{2}\bigl\lVert \boldsymbol{x}-\boldsymbol{z}^k+\boldsymbol{u}_i^k\bigr\rVert_2^2 \Bigr\}, \\\\
\boldsymbol{z}^{k+1} &= \frac{1}{N}\sum_{i=1}^{N}\bigl(\boldsymbol{x}_i^{k+1}+\boldsymbol{u}_i^k\bigr), \\\\
\boldsymbol{u}_i^{k+1} &= \boldsymbol{u}_i^k+\boldsymbol{x}_i^{k+1}-\boldsymbol{z}^{k+1}.
\end{aligned}
$$

- **$\boldsymbol{x}_i$ 步各节点独立并行**：只用自己的 $f_i$ 与本地 $\boldsymbol{u}_i$，不需要其他节点的数据；
- **$\boldsymbol{z}$ 步只是一次加权平均**（主节点聚合或 all-reduce）：即 $\bigl(\frac{cN}{2}\bigr)\lVert\cdot\bigr\rVert_2^2$ 的 prox，通信量远小于本地计算；
- **$\boldsymbol{u}_i$ 步本地更新**，把各节点与全局平均的偏差累积进对偶变量，推动 $\boldsymbol{x}_i$ 趋于一致。

这相当于 §5.3 的一般分裂 $\boldsymbol{A}\boldsymbol{x}+\boldsymbol{B}\boldsymbol{z}=\boldsymbol{c}$ 在分布式场景下的形态：把多块耦合拆成「各节点局部子问题 + 全局一次聚合」。

## 附录

### A. 常见函数的共轭

| $f(\boldsymbol{x})$                                          | $f^*(\boldsymbol{y})$                                        | 备注                        |
| :----------------------------------------------------------- | :----------------------------------------------------------- | :-------------------------- |
| $\tfrac12\lVert \boldsymbol{x}\rVert_2^2$                    | $\tfrac12\lVert \boldsymbol{y}\rVert_2^2$                    | 自共轭                      |
| $\tfrac12\boldsymbol{x}^T\boldsymbol{Q}\boldsymbol{x}$，$\boldsymbol{Q}\succ0$ | $\tfrac12\boldsymbol{y}^T\boldsymbol{Q}^{-1}\boldsymbol{y}$  | Legendre                    |
| $\lVert \boldsymbol{x}\rVert$（任意范数）                    | $I_{B_*}(\boldsymbol{y})$，$B_*=\{\lVert \boldsymbol{y}\rVert_*\le1\}$ | 共轭 = 对偶单位球的指示函数 |
| $\lVert \boldsymbol{x}\rVert_1$                              | $I_{\{\lVert \boldsymbol{y}\rVert_\infty\le1\}}$             | 软阈值/投影对偶的根据       |
| $\lVert \boldsymbol{x}\rVert_2$                              | $I_{\{\lVert \boldsymbol{y}\rVert_2\le1\}}$                  |                             |
| $I_C(\boldsymbol{x})$（$C$ 凸）                              | $\sigma_C(\boldsymbol{y})=\sup_{\boldsymbol{x}\in C}\langle\boldsymbol{x},\boldsymbol{y}\rangle$ | 指示函数 ↔ 支撑函数         |
| $\sigma_C(\boldsymbol{x})$                                   | $I_C(\boldsymbol{y})$                                        | 自反                        |
| $-\log x$（$x>0$）                                           | $-1-\log(-y)$（$y<0$）                                       | 障碍项的共轭                |
| $e^{x}$                                                      | $y\log y-y$（$y>0$）                                         | 指数族的标准例              |
| $I_{\{\boldsymbol{A}\boldsymbol{x}=\boldsymbol{b}\}}$        | $\langle\boldsymbol{A}^{-T}\boldsymbol{b},\boldsymbol{y}\rangle$（在 $\boldsymbol{A}^T$ 的像上） | 等式约束的对偶化            |

从表里可以读出两条通用规律：**指示函数与支撑函数互为共轭**，**范数与对偶单位球的指示函数互为共轭**。近端算法里"软阈值 = 原向量减去投影""约束的对偶变量落在某个支撑函数的 prox 里"这些现象，都源自这两条。

### B. 三个特例

**特例 1：软阈值 = 减去投影。** 取 $\gamma=1$、$g=\lVert \cdot\rVert_1$，则 $g^*=I_{\{\lVert \boldsymbol{y}\rVert_\infty\le1\}}$，$\operatorname{prox}_{I_{B_\infty}}=\Pi_{B_\infty}$（逐坐标截断到 $[-1,1]$）：

$$
\boldsymbol{v}=S_{1}(\boldsymbol{v})+\Pi_{B_\infty}(\boldsymbol{v}).
$$

即**硬阈值（保留大幅值坐标）= 原向量减去软阈值结果**。三维数值例：$\boldsymbol{v}=(3,\,-1,\,0.5)$，

$$
S_1(\boldsymbol{v})=(2,0,0),\qquad \Pi_{B_\infty}(\boldsymbol{v})=(1,-1,0.5),\qquad (2,0,0)+(1,-1,0.5)=(3,-1,0.5).
$$

**特例 2：包络的共轭恒等式。** 由上面的对偶表达式也可读出

$$
e_{\gamma g}(\boldsymbol{v})+e_{\gamma^{-1}g^*}\!\Bigl(\frac{\boldsymbol{v}}{\gamma}\Bigr)=\frac{\lVert \boldsymbol{v}\rVert^2}{2\gamma},
$$

其中 $e_{\gamma g}$ 是 Moreau 包络。以 $\boldsymbol{v}=(3,-1,0.5)$、$\gamma=1$、$g=\lVert \cdot\rVert_1$ 验证（逐坐标，$\boldsymbol{p}=S_1(\boldsymbol{v})=(2,0,0)$）：$e_g(\boldsymbol{v})=\bigl(2+\frac12\cdot1^2\bigr)+\bigl(0+\frac12\cdot1^2\bigr)+\bigl(0+\frac12\cdot0.5^2\bigr)=3.125$；$g^*=I_{B_\infty}$，$e_{g^*}(\boldsymbol{v})=\frac12\bigl[(1-3)^2+(-1+1)^2+(0.5-0.5)^2\bigr]=2$。两者和为 $5.125=\lVert \boldsymbol{v}\rVert^2/2$。

**特例 3：支撑函数的 prox。** 取 $g=I_C$、$\gamma=1$，则 $g^*=\sigma_C$（$C$ 的支撑函数），Moreau 分解读作

$$
\Pi_C(\boldsymbol{v})+\operatorname{prox}_{\sigma_C}(\boldsymbol{v})=\boldsymbol{v}.
$$

对偶问题里的对偶变量常常正好落在「某个凸集的支撑函数」的 prox 里，这时它只需要一次投影：$\operatorname{prox}_{\sigma_C}(\boldsymbol{v})=\boldsymbol{v}-\Pi_C(\boldsymbol{v})$。

**用法**：需要 $\operatorname{prox}_{g^*}$ 却只有 $\operatorname{prox}_g$ 的闭式解时（或反过来），用 Moreau 分解在两者之间转换；$\gamma$ 也可以吸收进 $g$ 的尺度。这是对偶算法里最常见的恒等式。

### C. 常见 $g$ 的 prox 闭式解

**(a) $g=\lambda\lVert \cdot\rVert_1$：软阈值.**
$g$ 可分，逐坐标解 $\min_{x}\lambda|x|+\frac{1}{2\gamma}(x-v)^2$。$x>0$ 时一阶条件 $\lambda+(x-v)/\gamma=0$ 给出 $x=v-\gamma\lambda$，要求 $v>\gamma\lambda$；$x<0$ 对称。合起来

$$
\operatorname{prox}_{\gamma\lambda\lVert \cdot\rVert_1}(\boldsymbol{v})
=S_{\gamma\lambda}(\boldsymbol{v}),
\qquad
[S_{t}(\boldsymbol{v})]_i=\operatorname{sign}(v_i)\max\{|v_i|-t,\,0\}.
$$

软阈值把 $|v_i|\le t$ 的坐标**压成精确的零**，其余坐标向零收缩 $t$。稀疏就是这样来的：不是"很小"，而是"恰好为零"。

**(b) $g=I_C$（约束集的指示函数）：欧氏投影.**
$I_C(\boldsymbol{x})=0$（$\boldsymbol{x}\in C$），$+\infty$（否则）。此时

$$
\operatorname{prox}_{\gamma I_C}(\boldsymbol{v})=\arg\min_{\boldsymbol{x}\in C}\lVert \boldsymbol{x}-\boldsymbol{v}\rVert^2=\Pi_C(\boldsymbol{v}),
$$

与 $\gamma$ 无关。所以**投影是近端算子的特例**，$\operatorname{prox}$ 可以理解为"在 $g$ 的度量下的广义投影"——这也是"近端投影"这个叫法的来源。常用两例：

$$
\Pi_{\{\boldsymbol{x}\ge\boldsymbol{0}\}}(\boldsymbol{v})=\max\{\boldsymbol{v},\boldsymbol{0}\},
\qquad
\Pi_{\{\boldsymbol{A}\boldsymbol{x}=\boldsymbol{b}\}}(\boldsymbol{v})=\boldsymbol{v}-\boldsymbol{A}^\top(\boldsymbol{A}\boldsymbol{A}^\top)^{-1}(\boldsymbol{A}\boldsymbol{v}-\boldsymbol{b}).
$$

**(c) $g=\frac{m}{2}\lVert \cdot\rVert_2^2$：二次型压缩.**
$m\boldsymbol{x}+(\boldsymbol{x}-\boldsymbol{v})/\gamma=\boldsymbol{0}$ 给出

$$
\operatorname{prox}_{\gamma\cdot\frac{m}{2}\lVert \cdot\rVert^2}(\boldsymbol{v})=\frac{\boldsymbol{v}}{1+\gamma m}.
$$

**(d) $g=\lambda\lVert \cdot\rVert_2$（整块 $\ell_2$，组套索的单组）：**
$\boldsymbol{v}\neq\boldsymbol{0}$ 时

$$
\operatorname{prox}_{\gamma\lambda\lVert \cdot\rVert_2}(\boldsymbol{v})
=\Bigl(1-\frac{\gamma\lambda}{\lVert \boldsymbol{v}\rVert_2}\Bigr)_{+}\boldsymbol{v},
$$

沿 $\boldsymbol{v}$ 方向整块收缩，$\lVert \boldsymbol{v}\rVert\le\gamma\lambda$ 时整块归零；$\boldsymbol{v}=\boldsymbol{0}$ 时解为 $\boldsymbol{0}$。注意它不会把块内的单个坐标压零，所以是"组稀疏"而非"元素稀疏"。

**(e) $g=\lambda\lVert \cdot\rVert_0$：硬阈值.**
逐坐标比较"取 $x=v$"与"取 $x=0$"两个候选：

$$
\operatorname{prox}_{\gamma\lambda\lVert \cdot\rVert_0}(\boldsymbol{v})
=H_{\sqrt{2\gamma\lambda}}(\boldsymbol{v}),
\qquad
[H_t(\boldsymbol{v})]_i=\begin{cases}v_i,&|v_i|>t,\\0,&|v_i|\le t.\end{cases}
$$

阈值是 $\sqrt{2\gamma\lambda}$ 而不是 $\gamma\lambda$，因为 $\ell_0$ 的"代价"是常数、不是线性。$\operatorname{prox}$ 对非凸的 $g$ 也有定义（只要子问题有唯一解），这是近端方法能推广到 $\ell_0$、SCAD、MCP 的原因；(Lasso) 换成 $\ell_0$ 就是 IHT（迭代硬阈值）。

**(f) 弹性网 $g=\lambda_1\lVert \cdot\rVert_1+\frac{\lambda_2}{2}\lVert \cdot\rVert^2$：** 由 (a)(c) 组合（见附录 D(c)），

$$
\operatorname{prox}_{\gamma g}(\boldsymbol{v})=\frac{S_{\gamma\lambda_1}(\boldsymbol{v})}{1+\gamma\lambda_2}.
$$

汇总：

$$
\begin{array}{l|l}
g(\boldsymbol{x}) & \operatorname{prox}_{\gamma g}(\boldsymbol{v}) \\ \hline
0 & \boldsymbol{v} \\
I_C & \Pi_C(\boldsymbol{v}) \\
\lambda\lVert \boldsymbol{x}\rVert_1 & S_{\gamma\lambda}(\boldsymbol{v}) \\
\frac{m}{2}\lVert \boldsymbol{x}\rVert^2 & \boldsymbol{v}/(1+\gamma m) \\
\lambda\lVert \boldsymbol{x}\rVert_2 & (1-\gamma\lambda/\lVert \boldsymbol{v}\rVert)_+\,\boldsymbol{v} \\
\lambda\lVert \boldsymbol{x}\rVert_0 & H_{\sqrt{2\gamma\lambda}}(\boldsymbol{v})
\end{array}
$$

### D. prox 运算规则

这些规则让 $\operatorname{prox}$ 变成一个可"代数运算"的对象，实际实现里几乎只用它们拼装。

**(a) 可分.** $g(\boldsymbol{x})=\sum_i g_i(x_i)$ 时逐坐标作 prox：

$$
[\operatorname{prox}_{\gamma g}(\boldsymbol{v})]_i=\operatorname{prox}_{\gamma g_i}(v_i).
$$

**(b) 线性项平移.** $\tilde g(\boldsymbol{x})=g(\boldsymbol{x})+\langle\boldsymbol{a},\boldsymbol{x}\rangle$ 时

$$
\operatorname{prox}_{\gamma\tilde g}(\boldsymbol{v})=\operatorname{prox}_{\gamma g}(\boldsymbol{v}-\gamma\boldsymbol{a}),
$$

因为 $\langle\boldsymbol{a},\boldsymbol{x}\rangle+\frac{1}{2\gamma}\lVert \boldsymbol{x}-\boldsymbol{v}\rVert^2=\frac{1}{2\gamma}\lVert \boldsymbol{x}-(\boldsymbol{v}-\gamma\boldsymbol{a})\rVert^2+\operatorname{const}$。分裂方法里的 $z$ 步就靠这条（$\langle\boldsymbol{u},\cdot\rangle$ 被平移掉）。

**(c) 加二次项.** $\tilde g=g+\frac{m}{2}\lVert \cdot\rVert^2$ 时

$$
\operatorname{prox}_{\gamma\tilde g}(\boldsymbol{v})
=\operatorname{prox}_{\gamma' g}\Bigl(\frac{\boldsymbol{v}}{1+\gamma m}\Bigr),
\qquad \gamma'=\frac{\gamma}{1+\gamma m}.
$$

**(d) 正交变换.** $Q$ 正交、$\tilde g(\boldsymbol{x})=g(Q\boldsymbol{x})$ 时

$$
\operatorname{prox}_{\gamma\tilde g}(\boldsymbol{v})=Q^\top\operatorname{prox}_{\gamma g}(Q\boldsymbol{v}).
$$

正交不变范数（$\ell_2$、核范数）因此容易处理；$\boldsymbol{D}$ 这类非正交算子就不行，全变差要用分裂方法处理。

**(e) 平滑：Moreau 包络.** 把 $g$ 换成它的**包络 (Moreau envelope)**

$$
e_{\gamma g}(\boldsymbol{v}):=\min_{\boldsymbol{x}}\Bigl\{g(\boldsymbol{x})+\frac{1}{2\gamma}\lVert \boldsymbol{x}-\boldsymbol{v}\rVert^2\Bigr\}
=g(\boldsymbol{p})+\frac{1}{2\gamma}\lVert \boldsymbol{p}-\boldsymbol{v}\rVert^2,
\quad \boldsymbol{p}=\operatorname{prox}_{\gamma g}(\boldsymbol{v}),
$$

就把一个非光滑函数换成了光滑函数：

$$
\nabla e_{\gamma g}(\boldsymbol{v})=\frac{\boldsymbol{v}-\operatorname{prox}_{\gamma g}(\boldsymbol{v})}{\gamma},
$$

且 $\nabla e_{\gamma g}$ 是 $(1/\gamma)$-Lipschitz 的。$g=\lambda\lVert \cdot\rVert_1$ 时 $e_{\gamma g}$ 逐坐标就是 Huber 函数：$|v_i|\le\gamma\lambda$ 段是抛物线、外面是直线。这条在"把 Lasso 光滑化后交给 L-BFGS"的实现里很常见。

包络在共轭侧的对应恒等式是 $(e_{\gamma g})^*(\boldsymbol{y})=g^*(\boldsymbol{y})+\frac{\gamma}{2}\lVert \boldsymbol{y}\rVert^2$——**原侧平滑 ⇔ 对偶侧二次正则**。
