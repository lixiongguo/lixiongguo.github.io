---
layout: post
title: "凸优化与 Lagrangian 对偶"
category: Parameterization
categories: ["Parameterization", "Parameterization-Appendix"]
mathjax: true
---

## 原问题与 Lagrangian

**原问题**最优值记
$$
p^* := \min_{\boldsymbol{x}\in\mathbb{R}^n}\Bigl\{f(\boldsymbol{x})\ :\ c_i(\boldsymbol{x})=0\ (i\in\mathcal{E}),\ c_i(\boldsymbol{x})\le 0\ (i\in\mathcal{I})\Bigr\}.
$$

引入 Lagrange 乘子 $\boldsymbol{\lambda}\in\mathbb{R}^m$（$m=\lvert\mathcal{E}\rvert+\lvert\mathcal{I}\rvert$，仅在 $\mathcal{I}$ 上要求非负），构造 **Lagrangian**
$$
\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda})
:= f(\boldsymbol{x}) + \sum_{i\in\mathcal{E}\cup\mathcal{I}}\lambda_i\,c_i(\boldsymbol{x}).
$$

### 对偶函数与对偶问题

定义**对偶函数**

$$
\theta(\boldsymbol{\lambda})
:= \inf_{\boldsymbol{x}\in\mathbb{R}^n}\;
\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda}),
\qquad \lambda_i\ge 0\ \ (i\in\mathcal{I}).
$$

**对偶问题 (dual)** 为
$$
d^* := \max_{\boldsymbol{\lambda}}\;
\theta(\boldsymbol{\lambda})
\quad\text{s.t.}\quad
\lambda_i\ge 0\ \ (i\in\mathcal{I}).
$$

**对偶问题恒为凸优化**——无论原问题是否凸。理由如下：固定 $\boldsymbol{x}$ 时，$\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda})=f(\boldsymbol{x})+\sum_i\lambda_ic_i(\boldsymbol{x})$ 对 $\boldsymbol{\lambda}$ **仿射**（系数为 $-c_i(\boldsymbol{x})$）。对偶函数
$$
\theta(\boldsymbol{\lambda})=\inf_{\boldsymbol{x}}\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda})
$$

是一族仿射函数的**逐点下确界**，故 $\theta$ 对 $\boldsymbol{\lambda}$ **凹**。对偶问题即在凸集 $\{\boldsymbol{\lambda}:\lambda_i\ge0,\ i\in\mathcal{I}\}$ 上**极大化凹函数**——等价于极小化凸函数 $-\theta$，属于标准凸优化。

| | **原问题 (primal)** | **对偶问题 (dual)** |
|--|---------------------|---------------------|
| 形式 | $\min f(\boldsymbol{x})$ s.t. $c_i=0\ (i\in\mathcal{E})$、$c_i\le0\ (i\in\mathcal{I})$ | $\max \theta(\boldsymbol{\lambda})$ s.t. $\lambda_i\ge0\ (i\in\mathcal{I})$ |
| 凸性 | 一般**非凸** | **恒凸** |

因此：原问题非凸时，对偶仍给出**凸**的松弛/下界问题（弱对偶 $d^*\le p^*$），但 $d^*$ 未必等于 $p^*$——间隙大小取决于原问题结构（Slater 等条件保证强对偶）。对偶的凸性不意味着「好算」：求 $\theta(\boldsymbol{\lambda})$ 本身可能需解一个（一般非凸的）内层极小化。

### 弱对偶

对任意**原问题可行** $\boldsymbol{x}$ 与任意满足 $\lambda_i\ge0\ (i\in\mathcal{I})$ 的 $\boldsymbol{\lambda}$，有

$$
\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda})
:= f(\boldsymbol{x}) - \underbrace{\sum_{i\in\mathcal{E}}\lambda_ic_i(\boldsymbol{x})}_{=0}
+ \underbrace{\sum_{i\in\mathcal{I}}\lambda_ic_i(\boldsymbol{x})}_{\le 0}
\;\le\; f(\boldsymbol{x}).
$$

故 $\theta(\boldsymbol{\lambda})\le f(\boldsymbol{x})$。对一切可行 $\boldsymbol{x}$ 取最小，得到**弱对偶 (weak duality)**：

$$
d^* \le p^*
$$

最小化原问题时，对偶最优值 $d^*$ 是原问题最优值 $p^*$ 的一个**下界**。一般非凸问题中，这个下界往往不紧。

**对偶间隙 (duality gap)** 定义为

$$
\mathrm{gap} := p^* - d^* \;\ge\; 0.
$$

若 $\mathrm{gap}=0$，即 $p^*=d^*$，称**强对偶 (strong duality)** 成立：原问题与对偶问题最优值一致。此时求解原问题等价于寻找使间隙为零的 $(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)$。

### Slater 条件

**Slater 条件**：存在可行点 $\boldsymbol{\tilde{x}}$ 使 $c_i(\boldsymbol{\tilde{x}})=0\ (i\in\mathcal{E})$，且 $c_i(\boldsymbol{\tilde{x}})>0\ (i\in\mathcal{I})$（不等式严格成立）。仿射不等式可放宽为 $c_i(\boldsymbol{\tilde{x}})\ge 0$。直观：可行域在不等式意义下有相对内部；椭圆内、多边形内等通常易验证。

凸 + Slater 时，强对偶成立，且 KKT 条件也成为最优性的**充分**条件。


## 附录：

### 经济学视角：$d^*$ 是「可证明的最优成本下界」

在资源约束优化里，可把原问题读作**生产者问题**：

$$
p^* = \min\;\text{成本（或损失）} f(\boldsymbol{x})
\quad\text{s.t.}\quad
\text{资源/技术约束 } c_i=0\ (i\in\mathcal{E}),\ c_i\ge 0\ (i\in\mathcal{I}).
$$

- **$\boldsymbol{x}$**：生产方案（投入、参数、映射坐标等）；
- **$c_i(\boldsymbol{x})\ge 0$**：第 $i$ 种资源的下限或规范（面积、能量、容量）；
- **$p^*$**：在约束下能实现的**最低可行成本**。

**对偶问题**换一个提问方式：不直接找最优方案，而是问——「若允许对违反约束施加**线性惩罚**（由 $\lambda_i\ge 0$ 定价），再让生产者自由选 $\boldsymbol{x}$ 使 Lagrangian 最小，惩罚定价 $\boldsymbol{\lambda}$ 最多能把成本**压到多低**？」

$$
d^* = \max_{\lambda_i\ge 0}
\;
\underbrace{\inf_{\boldsymbol{x}}\bigl(f(\boldsymbol{x})-\sum_i\lambda_ic_i(\boldsymbol{x})\bigr)}_{\text{给定价格后，生产者的最优反应}}.
$$

- **$\lambda_i$**：第 $i$ 条约束的**影子价格 (shadow price)**——约束每放松一单位，最优成本可下降多少；
- **$\theta(\boldsymbol{\lambda})$**：在价格 $\boldsymbol{\lambda}$ 下，生产者按 $\min_{\boldsymbol{x}}\mathcal{L}$ 反应后的**最低广义成本**；
- **$d^*$**：所有合理定价 $\lambda_i\ge 0$ 中，这个下界的**最大值**。

因此 $d^*\le p^*$ 有清晰的经济含义：

> **无论你怎么给约束标定惩罚价，按 Lagrangian 自由优化后得到的成本下界，都不可能超过真正受约束时的最优成本 $p^*$。**

- 若 $d^*<p^*$：**对偶间隙**表示「仅靠线性惩罚无法完全替代硬约束」——惩罚定价再精明，生产者的最优反应仍比真约束下更乐观，下界偏松。
- 若 $d^*=p^*$（强对偶）：存在价格 $\boldsymbol{\lambda}^*$，使「软约束 + 该定价」与「硬约束」给出相同最优值；$\lambda_i^*$ 即约束 $i$ 的**边际价值**——紧约束处 $\lambda_i^*>0$，松弛约束处 $\lambda_i^*=0$（多一单位资源已不值钱）。

**小例子（单资源）**：$\min x$ s.t. $x\ge 2$，即 $c(x)=x-2\ge0$。真约束下 $p^*=2$。若用惩罚代替约束，$\mathcal{L}=x-\lambda(x-2)=(1-\lambda)x+2\lambda$：$\lambda\ne 1$ 时生产者可沿下降方向取 $x\to\pm\infty$ 使 $\mathcal{L}\to -\infty$，$\lambda= 1$ 时 $\mathcal{L}\equiv 2$。故 $d^*=\max_{\lambda\ge 0}\inf_x \mathcal{L}=2=p^*$：价格 $\lambda^*=1$ 恰为「每多生产一单位 $x$ 所增加的边际成本」，与约束的边际价值一致。

**与 LP 单纯形法**：最优表最后一行的**检验数**即对偶变量；它们既是 KKT 乘子，也是资源的影子价格——这是 $d^*\le p^*$ 在运筹学里每天被「算出来」的版本。

## 鞍点视角——为何 $d^*\le p^*$

用「鞍点」解释弱对偶，并给出 $d^*\le p^*$ 的代数与几何两种读法。

把 Lagrangian 看成 $\boldsymbol{x}$ 与 $\boldsymbol{\lambda}$ 的**双变量函数**。原问题与对偶问题可写成两个**极值–极值**问题：

$$
\boxed{
p^* = \min_{\boldsymbol{x}\in\mathcal{F}}
\;\max_{\lambda_i\ge 0,\,i\in\mathcal{I}}\;
\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda})
}
\tag{P}
$$

$$
\boxed{
d^* = \max_{\lambda_i\ge 0,\,i\in\mathcal{I}}
\;\min_{\boldsymbol{x}\in\mathbb{R}^n}\;
\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda})
}
\tag{D}
$$

这里 $\mathcal{F}=\{\boldsymbol{x}: c_i=0\ (i\in\mathcal{E}),\ c_i\ge 0\ (i\in\mathcal{I})\}$ 为原可行域。对任意函数 $\mathcal{L}$，**minimax 不等式**恒成立：

$$
\max_{\lambda_i\ge 0}
\min_{\boldsymbol{x}}
\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda})
\;\le\;
\min_{\boldsymbol{x}\in\mathcal{F}}
\max_{\lambda_i\ge 0}
\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda}),
$$

即 $d^*\le p^*$。证明只需一行交换逻辑：设 $\boldsymbol{\lambda}$ 为对偶最优，$\boldsymbol{x}$ 为原可行，则

$$
d^* = \min_{\boldsymbol{x}'} \mathcal{L}(\boldsymbol{x}',\boldsymbol{\lambda})
\le \mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda})
\le f(\boldsymbol{x}) \;\Rightarrow\; d^*\le p^*.
$$

**鞍点** $(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)$ 满足：固定乘子时 $\mathcal{L}$ 对 $\boldsymbol{x}$ 极小，固定 $\boldsymbol{x}^*$ 时对乘子极大——即同时实现 (P) 与 (D) 的等号。此时

$$
\mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)
= p^* = d^*,
$$

**强对偶**等价于 Lagrangian 在最优处存在鞍点。凸 + Slater 保证这种鞍点存在；非凸问题则可能出现「内层 $\min_{\boldsymbol{x}}$ 与外层 $\max$ 换序」后值不相等，留下正的对偶间隙。

**几何直观（$n=1$，单不等式）**：想象 $\mathcal{L}(x,\lambda)$ 为曲面。原问题先在每个 $x$ 上对 $\lambda\ge 0$ 取**上包络**（惩罚违反约束），再对 $x$ 取最小——得到 $p^*$。对偶问题先对每个 $\lambda$ 在 $x$ 上取**下包络**，再对 $\lambda$ 取最大——得到 $d^*$。下包络的最高点不可能超过上包络的最低点，故 $d^*\le p^*$。

| 操作顺序 | 含义 | 结果 |
| :--- | :--- | :--- |
| $\min_x \max_\lambda \mathcal{L}$ | 先对每个位置选最狠惩罚，再选最优位置 | $p^*$（原问题） |
| $\max_\lambda \min_x \mathcal{L}$ | 先对每个惩罚系数找最省成本的 $x$，再选最有利的系数 | $d^*$（对偶问题） |
| 鞍点 | 两种顺序得到同一值 | $p^*=d^*$（强对偶） |

## KKT 条件

**Karush–Kuhn–Tucker (KKT) 条件**刻画最优解 $\boldsymbol{x}^*$ 与乘子 $\boldsymbol{\lambda}^*$ 在**最优解处**必须（或足以）满足的代数关系。

在 $\boldsymbol{x}^*$ 处满足 **LICQ**（活动约束的梯度 $\nabla c_i(\boldsymbol{x}^*)$，$i\in\mathcal{A}(\boldsymbol{x}^*)$，线性无关）等约束品性时，若 $\boldsymbol{x}^*$ 为**局部最优**，则存在乘子 $\boldsymbol{\lambda}^*$ 使下列条件成立，其中 $\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda})=f(\boldsymbol{x})-\sum_i\lambda_ic_i(\boldsymbol{x})$，$\lambda_i\ge0$ 仅对 $i\in\mathcal{I}$ 要求：

$$
\boxed{
\begin{aligned}
&\text{（平稳性）}\quad
\nabla_{\boldsymbol{x}} \mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda}^*) = \boldsymbol{0} \\[4pt]
&\text{（原始可行性）}\quad
c_i(\boldsymbol{x}^*)=0\ (i\in\mathcal{E}),\;\; c_i(\boldsymbol{x}^*)\ge 0\ (i\in\mathcal{I}) \\[4pt]
&\text{（对偶可行性）}\quad \lambda_i^* \ge 0,\quad i\in\mathcal{I} \\[4pt]
&\text{（互补松弛）}\quad
\lambda_i^*\, c_i(\boldsymbol{x}^*) = 0,\quad i\in\mathcal{I}
\end{aligned}
}
$$

等式约束上 $c_i(\boldsymbol{x}^*)=0$，故 $\lambda_i^*c_i(\boldsymbol{x}^*)=0$ 自动成立，$\lambda_i^*$ 的符号不受限制。

一般非凸问题中，KKT 只是**必要条件**：满足 KKT 的点可能是鞍点，未必是局部最优。

## 必要性与充分性

| 方向       | 所需条件                                                     | 结论                                                 |
| :--------- | :----------------------------------------------------------- | :--------------------------------------------------- |
| **充分性** | $f$ 凸、$c_i\ (i\in\mathcal{I})$ **凹**、$c_i\ (i\in\mathcal{E})$ 仿射；$(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)$ 满足 KKT | $\boldsymbol{x}^*$ 为**全局最优**（**不必** Slater） |
| **必要性** | 同上 + **Slater**；$\boldsymbol{x}^*$ 为全局最优             | 存在乘子使 KKT 成立；**强对偶** $p^*=d^*$            |

**Slater 条件**：存在严格可行的内点——$c_i(\boldsymbol{\tilde{x}})=0\ (i\in\mathcal{E})$ 且 $c_i(\boldsymbol{\tilde{x}})>0\ (i\in\mathcal{I})$，仿射不等式放宽为 $c_i(\boldsymbol{\tilde{x}})\ge 0$。它保证强对偶，从而补上「全局最优 $\Rightarrow$ 存在 KKT 乘子」这一侧（$p^*$、$d^*$ 分别为原、对偶最优值）。

凸 + Slater 时二者合并为等价：

$$
\boldsymbol{x}^* \text{ 满足 KKT} \quad \Longleftrightarrow \quad \boldsymbol{x}^* \text{ 为全局最优},
\qquad p^*=d^*.
$$

充分性的严格证明走「KKT 点 $\Rightarrow$ Lagrangian 鞍点 $\Rightarrow$ 全局最优」这条线，只用到凸性、不用 Slater；完整推导见文末附录。

## 互补松弛、影子价格与灵敏度

互补松弛 $\lambda_i^*\, c_i(\boldsymbol{x}^*) = 0$ 刻画不等式约束与乘子的分工。由 $c_i(\boldsymbol{x}^*)\ge 0$ 与 $\lambda_i^*\ge 0$，每一项 $\lambda_i^* c_i(\boldsymbol{x}^*)\ge 0$，逐项为零意味着：

| 情形              | 约束状态                    | 乘子                | 含义                                 |
| ----------------- | --------------------------- | ------------------- | ------------------------------------ |
| **松弛 (slack)**  | $c_i(\boldsymbol{x}^*) > 0$ | $\lambda_i^* = 0$   | 约束不紧，去掉它最优解不变           |
| **活跃 (active)** | $c_i(\boldsymbol{x}^*) = 0$ | $\lambda_i^* \ge 0$ | 约束紧；$\lambda_i^*$ 为**影子价格** |

活跃约束对应 $\lambda_i^*\ge 0$，此时 $\lambda_i^*$ 称为第 $i$ 条不等式约束的**影子价格 (shadow price)**（亦称**对偶价格**）：它度量**放松该约束一单位时，最优目标值可改善的幅度**。

将约束写为 $c_i(\boldsymbol{x})\ge 0$，若将其放松为 $c_i(\boldsymbol{x})\ge -\delta$（可行域扩大），对最小化问题最优值 $p^*$ 只能下降或不变。在约束活跃且正则性良好时，一阶灵敏度为

$$
\left.\frac{\mathrm{d} p^*}{\mathrm{d}\delta}\right|_{\delta=0} = -\lambda_i^*.
$$

即 $\lambda_i^*>0$ 表示该约束**紧**地限制了解：边界向外挪一点，目标还能下降 $\lambda_i^*$ 那么多。互补松弛保证**仅活跃约束**可有 $\lambda_i^*>0$；松弛约束处 $\lambda_i^*=0$，因其放松已不改变最优值。

**与对偶问题的关系**：对偶变量 $\boldsymbol{\lambda}^*$ 正是 KKT 乘子；强对偶成立时（凸 + Slater），$\lambda_i^*$ 同时是对偶最优解的分量，故 LP 单纯形法最优表中的「对偶价格」、MILP 分支定界中的 **LP 松弛界** 都直接读取影子价格。

## 附录：鞍点定理证明 KKT 充分性

**定理（KKT 充分性）.** 设 $f$ 凸、各 $c_i\ (i\in\mathcal{I})$ **凹**、各 $c_i\ (i\in\mathcal{E})$ 仿射。若 $(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)$ 满足 KKT，则 $\boldsymbol{x}^*$ 为原问题的**全局最优解**，且 $f(\boldsymbol{x}^*)=\mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)$。

证明核心：在凸性假设下，KKT 点使 Lagrangian 成为**鞍点**；鞍点右侧不等式给出对任意可行 $\boldsymbol{x}$ 的 $f(\boldsymbol{x})\ge f(\boldsymbol{x}^*)$。

### 鞍点定义与强对偶

记对偶函数 $\theta(\boldsymbol{\lambda}):=\inf_{\boldsymbol{x}}\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda})$，对偶最优值 $d^*:=\max_{\lambda_i\ge0}\theta(\boldsymbol{\lambda})$。点 $(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)$（$\lambda_i^*\ge0,\ i\in\mathcal{I}$）称为 $\mathcal{L}$ 的**鞍点**，若

$$
\mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda})
\;\le\;
\mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)
\;\le\;
\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda}^*),
\qquad
\forall\,\boldsymbol{x},\;\forall\,\lambda_i\ge 0\ (i\in\mathcal{I}).
\tag{SP}
$$

**鞍点定理（约束优化版）**：若鞍点存在，则

$$
\mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)
= p^* = d^*,
$$

即**强对偶**成立，且 $\boldsymbol{x}^*$ 解原问题、$\boldsymbol{\lambda}^*$ 解对偶问题。理由：由 (SP) 右半，$\boldsymbol{x}^*$ 最小化 $\mathcal{L}(\cdot,\boldsymbol{\lambda}^*)$，故

$$
d^* \le \theta(\boldsymbol{\lambda}^*)
:= \inf_{\boldsymbol{x}}\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda}^*)
= \mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda}^*);
$$

由 (SP) 左半，对任意原可行 $\boldsymbol{x}$（$c_i=0\ (i\in\mathcal{E})$、$c_i\ge 0\ (i\in\mathcal{I})$），注意负号使可行域上 $\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda}^*)\le f(\boldsymbol{x})$，于是

$$
\mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)
\le \mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda}^*)
\le f(\boldsymbol{x})
\quad\Longrightarrow\quad
\mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)\le p^*.
$$

另一方面 $\boldsymbol{x}^*$ 可行且 $\mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)=f(\boldsymbol{x}^*)$，故 $\mathcal{L}^*\ge p^*$。两式合并得 $\mathcal{L}^*=p^*$，再由弱对偶 $d^*\le p^*$ 得 $p^*=d^*=\mathcal{L}^*$。

因此：**证 KKT 充分性 $\Leftrightarrow$ 证 KKT 点必是鞍点**（凸情形下）。

### 第一步：KKT $\Rightarrow$ 鞍点右侧（$\boldsymbol{x}^*$ 最小化 $\mathcal{L}$）

固定 $\boldsymbol{\lambda}^*$，记

$$
\phi(\boldsymbol{x})=\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda}^*)
:= f(\boldsymbol{x})-\sum_{i\in\mathcal{E}\cup\mathcal{I}}\lambda_i^*\,c_i(\boldsymbol{x}).
$$

$f$ 凸、$c_i\ (i\in\mathcal{I})$ **凹**、$c_i\ (i\in\mathcal{E})$ 仿射 $\Rightarrow$ $\phi$ 为**凸函数**：$-\lambda_i^*c_i$ 在 $\lambda_i^*\ge0$ 且 $c_i$ 凹时是凸的，等式项 $c_i$ 仿射故 $-\lambda_i^*c_i$ 也是仿射。KKT **平稳性** $\nabla_{\boldsymbol{x}}\mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)=\boldsymbol{0}$ 即 $\nabla\phi(\boldsymbol{x}^*)=\boldsymbol{0}$。凸可微函数在梯度为零处取**全局极小**，故

$$
\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda}^*)
=\phi(\boldsymbol{x})
\ge \phi(\boldsymbol{x}^*)
=\mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda}^*),
\qquad \forall\,\boldsymbol{x}.
$$

这正是 (SP) 的**右半不等式**。

### 第二步：KKT $\Rightarrow$ 鞍点左侧（对乘子极大）

固定 $\boldsymbol{x}^*$，考察

$$
\psi(\boldsymbol{\lambda})
=\mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda})
:= f(\boldsymbol{x}^*)-\sum_{i\in\mathcal{E}\cup\mathcal{I}}\lambda_i\,c_i(\boldsymbol{x}^*).
$$

**等式约束**：$c_i(\boldsymbol{x}^*)=0$ 使对应项为零，与 $\lambda_i$ 无关。

**不等式部分**：记 $\Delta\lambda_i=\lambda_i-\lambda_i^*$，则

$$
\psi(\boldsymbol{\lambda})-\psi(\boldsymbol{\lambda}^*)
=-\sum_{i\in\mathcal{I}}(\lambda_i-\lambda_i^*)\,c_i(\boldsymbol{x}^*).
$$

由 **原始可行性** $c_i(\boldsymbol{x}^*)\ge 0$、**对偶可行性** $\lambda_i\ge 0$，逐项分析：

| 情形                      | KKT 蕴含                           | $-(\lambda_i-\lambda_i^*)c_i(\boldsymbol{x}^*)$ |
| :------------------------ | :--------------------------------- | :---------------------------------------------- |
| $c_i(\boldsymbol{x}^*)>0$ | 互补松弛 $\lambda_i^*=0$           | $-\lambda_ic_i(\boldsymbol{x}^*)\le 0$          |
| $c_i(\boldsymbol{x}^*)=0$ | —                                  | $0$                                             |
| $\lambda_i^*>0$           | 互补松弛 $c_i(\boldsymbol{x}^*)=0$ | $0$                                             |

故 $-\sum_i(\lambda_i-\lambda_i^*)c_i(\boldsymbol{x}^*)\le 0$，即

$$
\mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda})
\le
\mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda}^*),
\qquad \forall\,\lambda_i\ge 0\ (i\in\mathcal{I}).
$$

这是 (SP) 的**左半不等式**。等式约束在 $\boldsymbol{x}^*$ 处自动满足，$\lambda_i\ (i\in\mathcal{E})$ 方向无约束，左侧对它们自动取等。

### 第三步：由鞍点得出全局最优

由上两步，KKT 点 $(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)$ 是 $\mathcal{L}$ 的鞍点，代入鞍点定理。对任意原可行 $\boldsymbol{x}$，注意 $\mathcal{L}$ 带负号，故可行域上 $\mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda}^*)\le f(\boldsymbol{x})$：

$$
\mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)
= f(\boldsymbol{x}^*)-\underbrace{\sum_{i}\lambda_i^*c_i(\boldsymbol{x}^*)}_{=\,0}
= f(\boldsymbol{x}^*)
\le \mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda}^*)
\le f(\boldsymbol{x}).
$$

其中第一个等号用 $c_i(\boldsymbol{x}^*)=0\ (i\in\mathcal{E})$ 与互补松弛 $\lambda_i^*c_i(\boldsymbol{x}^*)=0\ (i\in\mathcal{I})$；倒数第二个不等号是鞍点右半；最后一个不等号用 $-\sum_i\lambda_i^*c_i(\boldsymbol{x})\le 0$（$\lambda_i^*\ge0$、$c_i(\boldsymbol{x})\ge0$）。

故 $\boldsymbol{x}^*$ 为**全局最优**。□

### 逻辑链小结

```mermaid
flowchart LR
  KKT["KKT 条件"] --> SP["Lagrangian 鞍点 (SP)"]
  SP --> Strong["强对偶 p*=d*"]
  SP --> Global["x* 全局最优"]
  Convex["f 凸；c_i(i∈I) 凹；c_i(i∈E) 仿射"] --> KKT
```

| 步骤 | 用到的 KKT 式                                                | 得到的鞍点不等式                                             |
| :--- | :----------------------------------------------------------- | :----------------------------------------------------------- |
| 右半 | 平稳性 $\nabla_{\boldsymbol{x}}\mathcal{L}=0$ + $\mathcal{L}$ 对 $\boldsymbol{x}$ 凸 | $\mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)\le \mathcal{L}(\boldsymbol{x},\boldsymbol{\lambda}^*)$ |
| 左半 | 原始可行 + 对偶可行 + 互补松弛                               | $\mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda})\le \mathcal{L}(\boldsymbol{x}^*,\boldsymbol{\lambda}^*)$ |

鞍点同时实现 $\min_{\boldsymbol{x}}\max_{\lambda_i\ge 0}\mathcal{L}$ 与 $\max_{\lambda_i\ge 0}\min_{\boldsymbol{x}}\mathcal{L}$ 的**换序等号**，即 minimax 定理在凸问题上的体现；KKT 则是这一鞍点的代数刻画（平稳性 + 可行性 + 互补松弛）。

