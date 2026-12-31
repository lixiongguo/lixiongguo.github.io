# TreeMaker 的非线性优化算法：ALM 与 FSQP

> 本系列（相关问题2）共三篇：①《折纸设计中的圆填充与 Tree Method》；②《TreeMaker 的非线性优化算法：ALM 与 FSQP》；③《Circle-River 设计与计算复杂性》。

## 1. TreeMaker 中的非线性优化算法

Robert Lang 的 TreeMaker 并不是简单调用一个“圆填充公式”就结束，而是把 tree method 写成一个 **非线性约束优化问题**。核心任务是：在给定纸张边界内，寻找叶节点位置，并最大化整个树能够放大的尺度。

设目标树有 $n$ 个叶节点，纸面坐标为

$$
p_i=(x_i,y_i),\qquad i=1,\dots,n,
$$

优化变量可以写成

$$
X=(x_1,y_1,\dots,x_n,y_n,s),
$$

其中 $s$ 是整体尺度。TreeMaker 的基本优化形式可以写成：

$$
\begin{aligned}
\max_{p_i,s}\quad & s\\
\text{s.t.}\quad
& p_i\in \Omega,\qquad i=1,\dots,n,\\
& \|p_i-p_j\|^2-s^2d_T(i,j)^2\ge 0,\qquad \forall i<j.
\end{aligned}
$$

理论分析中常把距离约束平方化，以避免出现根号：

$$
g_{ij}(X)=
(x_i-x_j)^2+(y_i-y_j)^2-s^2d_T(i,j)^2\ge 0.
$$

当 $s\ge0$ 时它与距离约束 $\|p_i-p_j\|_2\ge s\,d_T(i,j)$ 等价，只是代数改写。需要注意，TreeMaker 5 源码中的 `PathFn1` 实际使用的是未平方形式

$$
f_{ij}(X)=s\,d_T(i,j)-\|p_i-p_j\|_2\le 0,
$$

即 `m*l_ij - sqrt((x_i-x_j)^2+(y_i-y_j)^2) <= 0`；两种写法可行域相同，差别只在梯度与数值实现，下文仍按平方形式书写只是记号方便。

纸张边界若是正方形 $\Omega=[0,1]^2$，则还有线性约束

$$
0\le x_i\le 1,\qquad 0\le y_i\le 1.
$$

所以 TreeMaker 要解的是一个带有大量二次不等式约束的非线性规划（NLP）。如果叶节点数为 $n$，仅叶-叶距离约束就有

$$
\frac{n(n-1)}{2}
$$

条。复杂模型的约束数会迅速增长。

![Lang Figure 2：TreeMaker 中的 stick figure 与尺度优化结果](imgs/treemaker-lang-fig2.png)

*Figure 2（Lang [1]）：左：TreeMaker 中画出的蝎子 stick figure；右：尺度优化的结果（仅画圆）。当两个圆与中间 river 全部相切时，TreeMaker 在圆心之间画出绿线——这些线满足路径约束取等（active），并成为后续 crease pattern 的骨架。*

### 1.1 第一版 TreeMaker：Augmented Lagrangian Method

Lang 在早期几个 TreeMaker 实现中曾写过自己的约束优化器，使用的是 **Augmented Lagrangian Method（ALM，增广拉格朗日法）**。它比单纯罚函数法更稳定，因为它不仅惩罚约束违反，还显式维护拉格朗日乘子；

为了统一记号，把 TreeMaker 的最大化问题写成最小化

$$
\min_X f(X),\qquad f(X)=-s,
$$

并把约束写成

$$
g_m(X)\ge 0,\qquad m=1,\dots,M.
$$

ALM 常把不等式约束改写为“违反量”

$$
c_m(X)=\max(0,-g_m(X)),
$$

其中 $c_m(X)=0$ 表示第 $m$ 条约束满足，$c_m(X)>0$ 表示违反约束。一个直观的增广拉格朗日目标可以写成：

$$
\mathcal{L}_\rho(X,\lambda)
=
f(X)
+\sum_{m=1}^M \lambda_m c_m(X)
+\frac{\rho}{2}\sum_{m=1}^M c_m(X)^2.
$$

其中：

- $\lambda_m\ge 0$ 是第 $m$ 条约束的拉格朗日乘子；
- $\rho>0$ 是罚参数；
- 线性项 $\lambda_m c_m(X)$ 记录“哪个约束一直在被违反”；
- 二次项 $\frac{\rho}{2}c_m(X)^2$ 强制约束违反逐渐变小。

ALM 的典型流程是：

1. 固定 $\lambda^k,\rho_k$，近似求解无约束或带简单边界的子问题
   $$
   X^{k+1}\approx \arg\min_X \mathcal{L}_{\rho_k}(X,\lambda^k);
   $$
2. 根据新的约束违反更新乘子
   $$
   \lambda_m^{k+1}=\max\bigl(0,\lambda_m^k+\rho_k c_m(X^{k+1})\bigr);
   $$
3. 如果约束违反下降不够，就增大罚参数
   $$
   \rho_{k+1}=\tau\rho_k,\qquad \tau>1.
   $$

对 TreeMaker 来说，$g_m$ 包括所有叶节点间距离约束：

$$
g_{ij}(X)=
(x_i-x_j)^2+(y_i-y_j)^2-s^2d_T(i,j)^2\ge 0,
$$

以及纸张边界约束。于是 ALM 会试图同时做到两件事：

- 让 $s$ 尽可能大；
- 让所有 $c_{ij}(X)=\max(0,-g_{ij}(X))$ 尽可能为零。

相比普通罚函数

$$
f(X)+\frac{\rho}{2}\sum_m c_m(X)^2,
$$

ALM 的优势是乘子 $\lambda_m$ 会逐渐估计约束的“压力”。那些接近相切、经常限制尺度增长的约束，会获得较大的乘子；这与折纸中的 active constraints 有一定对应关系。

但它在 TreeMaker 中有几个明显问题：

1. **罚参数难调**：$\rho$ 太小，约束违反消不掉；$\rho$ 太大，子问题病态；
2. **中间解可能不可行**：圆和 flap 可能在迭代中重叠，几何拓扑解释不稳定；
3. **非光滑违反量**：$\max(0,-g_m)$ 在 $g_m=0$ 处不可微，实际实现中往往要做平滑或分情况处理；
4. **子问题仍然非凸**：每次最小化 $\mathcal{L}_\rho$ 本身也可能很难；
5. **大量约束导致慢**：叶节点多时 $M=O(n^2)$，每轮乘子和罚项都很多。

所以 ALM 是一个合理的早期选择：它比纯罚函数更像真正的约束优化，也容易自己实现；但当 Lang 需要让 TreeMaker 处理更复杂的模型时，当时这套自写 ALM 的效率成为瓶颈。

### 1.2 TreeMaker 4.0：FSQP / SQP

到 TreeMaker 4.0，Lang 将自写 ALM 替换为 **FSQP**（Feasible Sequential Quadratic Programming，可行序列二次规划），这是 André Tits 及其合作者在 University of Maryland 发展的一类 SQP 算法。很多文献和软件说明中也会出现 **CFSQP** 这个名字，它通常指 FSQP 算法的 C 语言实现/软件包；因此更准确的说法是：**TreeMaker 4 使用 FSQP 思想，工程实现上调用了 CFSQP 这类实现**。

Lang 在 Bridges 2009 中说，这个替换让求解速度大约提升了两个数量级，使 TreeMaker 从“玩具程序”变成了能设计复杂 base 的实用工具。不过 FSQP 也并非完美：它偶尔会把演化中的解送到可行域中很远的角落。Lang 接受了这个缺点，因为速度提升非常显著。

SQP 的思想是：在当前迭代点 $X^k$ 附近，把非线性优化问题近似成一个二次规划（QP）。若把最大化 $s$ 写成最小化

$$
f(X)=-s,
$$

那么一次 SQP 子问题可写成：

$$
\begin{aligned}
\min_{\Delta X}\quad
& \nabla f(X^k)^T\Delta X
+\frac12\Delta X^T B_k\Delta X\\
\text{s.t.}\quad
& g_m(X^k)+\nabla g_m(X^k)^T\Delta X\ge 0,\qquad m=1,\dots,M.
\end{aligned}
$$

其中：

- $\Delta X$ 是本轮更新方向；
- $B_k$ 是拉格朗日函数 Hessian 的近似，常用 BFGS 类型更新；
- $g_m$ 包括所有距离约束和边界约束。

求得 $\Delta X$ 后，算法更新

$$
X^{k+1}=X^k+\alpha_k\Delta X,
$$

其中步长 $\alpha_k$ 由线搜索或可行性维护策略决定。

### 1.3 为什么要用“可行”SQP

普通 SQP 的中间迭代点可能暂时违反约束，例如两个 flap 圆发生重叠。FSQP 的特点是尽量保持每一步都在可行域内，即

$$
g_m(X^k)\ge 0
$$

在迭代过程中始终成立或尽快恢复。对 TreeMaker 这类几何设计问题来说，这很重要：如果中间解严重不可行，圆和 river 的拓扑关系会变得混乱，后续生成 crease pattern 时很难解释。

直观地说，FSQP 每轮都做三件事：

1. 线性化所有非线性距离约束；
2. 解一个二次规划，得到既能增大 $s$ 又不破坏约束的方向；
3. 用可行步长更新叶节点位置。

当优化收敛时，许多约束会变成等号：

$$
\|p_i-p_j\|=s\,d_T(i,j).
$$

这些等号约束称为 **active constraints**。在折纸解释中，它们对应圆相切、river 相接或 flap 距离刚好被用满的关系，也正是后续构造 crease pattern 的重要骨架信息。

### 1.4 这个优化与“圆填充”的关系

圆填充图像给人的直觉是“把圆尽量塞大”。TreeMaker 真正做的是更一般的尺度优化：

$$
\max s
$$

并且用树上距离 $d_T(i,j)$ 控制所有叶节点之间的最小纸面距离。圆只是这个问题的可视化方式；当叶节点对应半径为 $r_i$ 的 flap 圆时，$d_T(i,j)$ 中就包含 $r_i+r_j$ 以及中间 river 的长度贡献。

因此，Lang 的 TreeMaker 可以理解为：

> 用 FSQP/SQP 解一个带二次距离约束的非线性规划，得到最大尺度的 tree embedding；再根据 active constraints 与几何分子构造 crease pattern。

### 1.5 算法的输入、输出与 active / axial paths

不管 TreeMaker 内部使用 ALM、FSQP，还是其他非线性优化器，优化结束后最重要的输出其实很简单：

$$
\{p_i=(x_i,y_i)\}_{i=1}^n,\qquad s.
$$

也就是说，算法输出的是：

- 每个叶节点 $V_i$ 在纸面上的位置 $p_i$；
- 最大可实现的整体尺度 $s$；
- 哪些距离约束成为等式，也就是 active constraints。

给定这些输出后，就能在每个顶点 $V_i$ 对应的位置上画出圆。若叶节点的 flap 长度为 $r_i$，则纸面圆半径为

$$
R_i=s\,r_i.
$$

于是第 $i$ 个 flap 圆为

$$
C_i=\{x\in\mathbb{R}^2:\|x-p_i\|\le R_i\}.
$$

更一般地，若两个叶节点 $i,j$ 之间的树上路径包含若干内部边（river），则路径长度为

$$
d_T(i,j)=r_i+r_j+\sum_{e\in P(i,j)}\ell(e),
$$

对应的距离约束是

$$
\|p_i-p_j\|\ge s\,d_T(i,j).
$$

当优化结束后，如果某一对叶节点满足

$$
\|p_i-p_j\|=s\,d_T(i,j),
$$

就表示从 $i$ 到 $j$ 的整条树路径在纸面上“刚好用满”。几何上，这意味着两个端点圆以及中间所有 river 正好连续接触；优化语言中，该不等式约束是 **active**，于是这条树路径也称为 **active path**。

Lang 的关键观察是：

> active paths 总是对应圆填充关联的 crease pattern 中的折线。

这些折线位于折叠后模型的轴线方向，所以也叫 **axial paths**。它们不是最终 crease pattern 的全部线条，但它们构成了后续构造的骨架：

1. 优化得到 $p_i$ 和 $s$；
2. 由 $p_i$ 和 $s$ 画出 flap circles；
3. 检查哪些约束 active；
4. 把 active paths 转换成 axial crease lines；
5. 以这些 axial paths 为框架，填入剩余 crease molecules；
6. 得到完整 crease pattern。

![Demaine & Lang Figure 4：树图、universal molecule 与 folded form](imgs/treemaker-facet-fig4.png)

*Figure 4（Demaine & Lang [3]）：左：树图；中：universal molecule，标出 ridge、gusset、folded / unfolded hinge 与 pseudohinge 折痕；右：对应的 folded form，显示每条折痕折叠后的位置。active paths 先确定轴向骨架，再由这些 crease molecules 补全展开图。*

因此，TreeMaker 的优化算法输入/输出可以概括为：

$$
\boxed{
\text{输入：目标树 }(T,\ell),\ \text{纸张区域 }\Omega,\ \text{可选对称/固定点约束}
}
$$

$$
\boxed{
\text{输出：叶节点位置 }p_i,\ \text{尺度 }s,\ \text{active paths / axial paths}
}
$$

这也解释了为什么 active constraints 不只是数值优化里的诊断信息，而是折纸设计本身的重要结构信息：它们决定了 crease pattern 的轴向骨架。

### 1.6 FSQP 方法本身

FSQP 的目标不是把所有约束都变成罚项后“差不多满足”，而是在优化过程中尽量维护一个 **feasible iterate sequence**。也就是说，若当前布局已经满足所有非重叠和边界约束，下一步更新也尽量仍然满足：

$$
g_m(X^k)\ge 0,\qquad g_m(X^{k+1})\ge 0.
$$

这和折纸设计的几何需求非常契合：两个 flap 一旦重叠，或者点跑出纸张边界，虽然数值上可以用罚函数拉回来，但中间的 circle/river 接触关系已经不再有清晰的几何解释。

FSQP 一般可理解为如下流程：

1. **可行性检查**：确认当前点 $X^k$ 是否满足约束；若不满足，先做可行性恢复；
2. **线性化约束**：把非线性约束 $g_m(X)\ge 0$ 在 $X^k$ 处近似为
   $$
   g_m(X^k)+\nabla g_m(X^k)^T\Delta X\ge 0;
   $$
3. **构造 QP 子问题**：用二次模型近似目标函数或拉格朗日函数；
4. **求解 QP**：得到候选方向 $\Delta X$；
5. **可行线搜索**：选择步长 $\alpha_k$，使
   $$
   X^{k+1}=X^k+\alpha_k\Delta X
   $$
   尽可能仍保持可行；
6. **更新 Hessian 近似**：通常用 BFGS 类方法更新 $B_k$。

FSQP 与普通 SQP 的差异重点在“可行性维护”。普通 SQP 可能允许中间点不可行，只要最后收敛到可行解即可；FSQP 更强调从一个可行布局出发，沿着尽可能可行的路径提升目标。

### 1.7 与其他优化方法的比较

下面把 TreeMaker 这类问题中几种可能方法放在一起比较。

| 方法 | 基本思想 | 优点 | 在 TreeMaker 中的问题 |
|:---|:---|:---|:---|
| **FSQP / CFSQP** | 逐步解 QP 子问题，并尽量保持迭代点可行 | 直接处理非线性不等式；能最大化尺度；active constraints 清晰；几何解释稳定 | 实现复杂；需要梯度和 QP 求解器；非凸问题仍可能落入局部最优 |
| **普通 SQP** | 每步用 QP 近似 NLP，但不一定保持中间点可行 | 收敛快；理论和工程工具成熟 | 中间布局可能严重重叠，circle/river 拓扑解释不稳定 |
| **Active-set QP** | 猜测并维护一组活跃约束，把子问题化成等式约束问题 | 很适合解 SQP 里的 QP 子问题；能识别相切/用满约束 | 它本身通常只是 QP 子问题求解器；直接处理原始非线性非凸 NLP 还需要外层线性化与步长机制 |
| **内点法（Interior Point）** | 用 barrier 保持在约束内部，逐渐逼近边界 | 大规模约束问题中常很强；数值稳定 | 最优时很多约束恰好 active，但 barrier 会避免贴边，需要后期逼近；active 关系不如 active-set/SQP 直观 |
| **Augmented Lagrangian (ALM)** | 用乘子 + 二次罚项处理约束违反 | 比纯罚函数更稳定；可自己实现；Lang 第一版 TreeMaker 曾使用 | 罚参数和乘子更新敏感；中间解可能不可行；大量约束时效率较低 |
| **普通罚函数** | 只把约束违反写进目标函数 | 最容易实现；可用无约束优化器 | 罚权难调；可能得到轻微重叠的“近似可行”解；几何合法性不如 FSQP/ALM |
| **Levenberg-Marquardt (LM)** | 非线性最小二乘，阻尼 Gauss-Newton | 对拟合类问题很高效 | TreeMaker 是最大化尺度 + 不等式约束，不是纯残差拟合；需额外罚项/投影处理边界和非重叠 |
| **启发式 circle packing** | 迭代推开重叠圆、模拟力或局部搜索 | 易可视化；适合交互初值 | 难保证最优尺度；river 拓扑和 active constraints 不严谨 |

因此，active-set 方法并不是“不能用”。更准确地说：

- 原始 TreeMaker 问题是非凸 NLP；
- FSQP/SQP 是外层 NLP 求解框架；
- active-set 常可作为 **QP 子问题求解器**；
- 最终的 active constraints 对折纸构造很重要，因为它们给出圆相切、river 相接和 skeleton 结构。

如果直接使用 LM 或简单罚函数法，也可以写成：

$$
\min_X
\sum_{i<j}
\Bigl[\max\bigl(0,\ s\,d_T(i,j)-\|p_i-p_j\|\bigr)\Bigr]^2
-\lambda s,
$$

但这里的 $\max(0,\cdot)$ 不光滑，且 $\lambda$ 很难调。更关键的是，这种形式只能鼓励约束被满足，不能像 FSQP 那样自然维护严格可行的几何布局。

### 1.8 ALM、FSQP、再回到 ALM

需要修正一个容易误解的时间线：Lang 并不是简单地“从 ALM 永久换到 FSQP”。根据 Bridges 2009 的描述，实际过程更接近：

1. **早期 TreeMaker**：Lang 自己实现 ALM，速度慢，但可用；
2. **TreeMaker 4.0**：换成 André Tits 的 FSQP / CFSQP，速度约快百倍；
3. **TreeMaker 5**：由于处理器速度提高约千倍，且希望代码可开源，Lang 又回到自己写的 ALM。

从折纸设计角度看，Lang 在 TreeMaker 4 中从自写 ALM 换到 FSQP 很合理：

1. **几何约束是硬约束**：flap 不能重叠，点不能跑出纸张；
2. **目标是最大化尺度**：不是最小化残差，而是把模型尽量做大；
3. **active constraints 有设计意义**：相切约束决定后续 crease pattern 的骨架；
4. **约束数量多但结构清楚**：叶节点距离约束可显式计算梯度；
5. **FSQP 更重视可行迭代**：比 ALM 更适合保持圆/river 不重叠的几何解释；
6. **已有成熟实现**：使用 Tits 等人的 FSQP/CFSQP，比继续维护自写 ALM 求解器更实际。

而 TreeMaker 5 又回到自写 ALM，原因并不是 ALM 在算法理论上优于 FSQP，而是工程条件改变了：现代 CPU 足够快，慢一些的 ALM 也能近乎即时给出高质量局部最优；同时自写代码更容易开源和维护。Lang 还指出，局部最优不一定是全局最优，但这在艺术设计中反而有价值：设计者可以从不同初始位置出发，得到多个候选 packing，再根据审美标准选择最合适的一个。

## 2. 小结

- TreeMaker 把 tree method 写成一个带二次距离约束的非线性规划：最大化尺度 $s$，约束包括 $p_i\in\Omega$ 与 $\|p_i-p_j\|^2-s^2d_T(i,j)^2\ge 0$（$\forall i<j$），仅叶-叶约束就有 $n(n-1)/2$ 条。
- 早期 TreeMaker 使用自写 ALM：用违反量 $c_m=\max(0,-g_m)$ 构造增广拉格朗日目标，并维护乘子 $\lambda_m$ 与罚参数 $\rho$；它比纯罚函数稳定，但存在罚参数敏感、中间解不可行、非光滑、子问题非凸、约束多时慢等问题。
- TreeMaker 4.0 换用 André Tits 的 FSQP / CFSQP（可行 SQP），速度约提升两个数量级；TreeMaker 5 因 CPU 性能提升与开源、可维护性考虑，又回到自写 ALM。这是工程取舍，不是 ALM 在理论上优于 FSQP。
- 优化输出叶节点位置 $p_i$、尺度 $s$ 与 active constraints；active constraints 对应**相切/用满**关系，满足等号的树路径称为 active path，也就是后续折痕骨架的 axial path。
- 完整展开图仍需由 active paths 出发：构造 axial crease lines、填入 crease molecules、计算层序（facet ordering）并赋以 mountain / valley / unfolded 山谷值，再检查局部平坦可折条件。
- 所以 TreeMaker 中的优化可以总结为：**用非线性约束优化求最大尺度的 tree embedding；用 active constraints 抽取 axial paths；再通过几何构造、层序计算和分子填充补全 crease pattern。**

## 3. 参考文献

[1] Robert J. Lang. *Mathematical Methods in Origami Design*. Bridges 2009: Mathematics, Music, Art, Architecture, Culture, 2009.

[3] Erik D. Demaine and Robert J. Lang. *Facet Ordering and Crease Assignment in Uniaxial Bases*. In Robert J. Lang, editor, *Origami4*, pages 259–272. A K Peters, 2009.
