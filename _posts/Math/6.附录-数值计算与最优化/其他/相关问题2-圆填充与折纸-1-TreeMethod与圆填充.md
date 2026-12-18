# 折纸设计中的圆填充与 Tree Method

> 本系列（相关问题2）共三篇：①《折纸设计中的圆填充与 Tree Method》；②《TreeMaker 的非线性优化算法：ALM 与 FSQP》；③《Circle-River 设计与计算复杂性》。

这篇笔记讨论的是 Robert J. Lang 在 **TreeMaker / tree method** 中使用的圆填充思想，主要参考 Lang 在 Bridges 2009 的报告 *Mathematical Methods in Origami Design* [1]。它不是单纯把若干圆塞进正方形，而是把目标模型的 **树结构** 转换成纸面上的距离约束：叶节点对应要折出的 flap（肢体、角、触须等），内部边对应连接 flap 的纸带区域（river）。

下面先整理图中给出的约束与 tree method，再说明如何从圆填充走向 crease pattern。

Lang 在这篇报告中强调：circle-river packing 不是唯一的数学折纸设计路线，但它是最早能系统处理任意复杂树状结构的一类方法之一。Lang 在美国、Toshiyuki Meguro 在日本几乎同期发展出相近思想，后来又与 Erik Demaine 等人的计算几何研究相互促进，使这些经验性设计规则逐渐变成可分析的算法框架 [2]。

## 1. 从图中提取出的约束

图中的英文条件可整理为：

1. 圆和 river 应尽可能大，但必须保持彼此的相对尺度；
2. 圆与圆、圆与 river、river 与 river 的内部不能重叠；
3. 圆不一定完全位于正方形纸张内部，但圆心必须在纸张内部；
4. 圆与 river 的相邻关系必须与目标树图中相应边的关联关系一致。

用数学记号表示，设纸张区域为正方形

$$
\Omega=[0,1]^2,
$$

目标树为

$$
T=(V,E),\qquad \ell:E\to \mathbb{R}_{>0},
$$

其中 $\ell(e)$ 是树边长度。对任意两个叶节点 $i,j$，树上路径距离为

$$
d_T(i,j)=\sum_{e\in P(i,j)}\ell(e).
$$

若叶节点在纸面上的点为 $p_i,p_j\in\Omega$，则 Lang 的 tree method 给出核心距离约束：

$$
\|p_i-p_j\|\ge s\,d_T(i,j),
$$

其中 $s$ 是整体缩放因子。设计目标通常是最大化 $s$：

$$
\max_{p_i\in\Omega,\ s>0}\ s
\quad
\text{s.t.}\quad
\|p_i-p_j\|\ge s\,d_T(i,j),\quad \forall i\ne j.
$$

当两个 flap 可以简化为以 $p_i,p_j$ 为圆心、半径分别为 $r_i,r_j$ 的圆时，上式退化为普通圆不相交约束：

$$
\|p_i-p_j\|\ge s(r_i+r_j).
$$

![折纸与Circle Packing](https://lgximgs.oss-cn-beijing.aliyuncs.com/images/image-20260116191240682.png)

**图 1：折纸设计中的圆与 river 填充。**  
圆表示叶 flap 对纸张长度的需求，river 表示内部树边对应的连接区域。注意：圆可以越过纸张边界，但圆心必须落在纸张内；真正重要的是圆心之间的距离约束和相邻关系。

## 2. Tree method：目标形状先抽象成树

原文中“树状构型对应圆”的说法需要稍微修正：在 Lang 的 tree method 中，目标模型先被抽象成一个 **加权树**。树的叶节点对应最终模型中伸出的 flap，内部节点对应分叉点，边长对应目标骨架中需要的长度。

Lang 在 Bridges 2009 中的例子是蝎子。设计者先在照片上覆盖一张 “stick figure”：每一根 stick 表示一个附肢或身体段，最后折出来的 base 要为这些 stick 提供相应的纸 flap。用图论语言说，这个 stick figure 就是一个 **edge-weighted tree graph**：边表示 flap 或连接段，边权表示所需长度。

这一点很重要：TreeMaker 不是直接生成某个具体三维外形，而是生成一个 **base**，即一组数量、长度和连接关系都正确的 flap。它基本保证：

- flap 的数量正确；
- 每个 flap 的长度足够；
- flap 之间的连接关系与目标树一致。

但它不直接保证 flap 的宽度、截面形状、层序美观度或最终三维造型。这些还需要后续的 narrowing、sink folds、wet folding 和 shaping。

因此，更准确的对应关系是：

- **叶节点 / flap**：通常对应一个圆，圆半径表示该 flap 所需纸长；
- **内部边**：通常对应一条 river，river 的宽度与该边长度相关；
- **内部节点**：对应多个 flap / river 的汇合处，后续会形成多边形区域或顶点分子（vertex molecule）。

### 2.1 树条件的几何来源：Theorem 1

论文 §3.1 “Tree Conditions” 给出了 tree method 距离约束的严格表述。记单位正方形内的折痕图为 $S$，折叠后的 base 为 $B$，目标树图为 $T$：

- **变换算子（transformation operator）** $F$：把平面折痕图映到三维 base，$F(P)\to Q$，其中 $P$ 是单位正方形内的点，$Q$ 是 base 三维表示中的对应点。按折纸约定（不拉伸、不自交），$F$ 是一一映射。
- **投影算子（projection operator）** $G$：把 base 上的点 $Q$ 投影到树图，$G(Q)\to R$。它显然不是一一映射：所有 $x,y$ 坐标相同的点都投到树图上的同一点。
- 因此当 $F$ 已知时，$S$ 经 base 到树图的变换可写成 $T=G(F(S))$。单轴 base（uniaxial base）的设计正是这个问题的**反问题**：给定 $T$，寻找变换 $F$ 与折痕图 $S$，使它们把 $S$ 变换并投影为 $T$。$T$ 对 $S$ 施加的约束正是求解的关键。

**定义（path）**：单位正方形内两点 $(P_1,P_2)$ 之间的直线段称为路径 $L(P_1,P_2)$。

**Theorem 1**：对折痕图上任意两点 $P_1,P_2$，路径 $L(P_1,P_2)$ 的长度至少等于变换后路径 $G(F(L))$ 在嵌入树（embedded tree）上的长度。

**证明**：路径 $L$ 在 $S$ 中由共线线段 $l_i$ 组成（每穿过一个 facet 对应一段），总长为 $\sum_i l_i$。经 $F$ 变换到 base 后得到分段线性折线 $F(L)$，长度仍为 $\sum_i l_i$，因为 $F$ 在每个 facet 内保持距离。作投影 $G(F(L))$ 时，每段长度按 $\cos\alpha_i$ 缩短，其中 $\alpha_i$ 是变换后线段与 $xy$ 平面的夹角，所以投影长度为 $\sum_i l_i\cos\alpha_i$。所有乘子都不超过 $1$，故投影长度不大于原路径长度。$\square$

（原论文 Figure 3 直观展示了这一点：左图是单位正方形内穿过 facet 边界的路径，右图是变换后的分段线性路径。）

这解释了 §1 中距离约束的来源：折痕图上任意两点的纸面直线距离，不能小于它们在树上投影的路径长度；反过来作为设计约束，若尺度因子为 $s$，就得到

$$
\|p_i-p_j\|\ge s\,d_T(i,j).
$$

Theorem 1 是“给定 $S$ 得到 $T$”时的长度不等式；tree method 把不等式反过来，当作 $S$ 必须满足的条件。

## 3. 从圆填充到 crease pattern

圆填充本身还不是完整展开图。它只决定了 flap 的位置和纸张资源的分配。要得到 crease pattern，Lang 的方法通常还需要：

1. 根据活跃距离约束确定哪些圆/river 相切；
2. 构造 skeleton / axial crease；
3. 在每个未确定区域中填入 crease molecules；
4. 检查局部平坦可折条件，例如 Kawasaki 条件和 Maekawa 条件。

常见的局部平坦可折条件为：

$$
\alpha_1-\alpha_2+\alpha_3-\alpha_4+\cdots-\alpha_{2n}=0,
$$

即 Kawasaki 定理：一个单顶点平坦可折，当且仅当交替角和相等，等价于奇数编号角之和与偶数编号角之和都为 $\pi$。

Maekawa 定理则要求山折数 $M$ 与谷折数 $V$ 满足：

$$
|M-V|=2.
$$



**图 3：由 tree packing 推导出的 crease pattern 示例。**  
圆/river packing 给出全局长度分配；crease pattern 的具体线条还要通过分子填充、角平分线、垂直平分线以及局部可折条件来构造。

通过求解上述距离约束与填充问题，可以半自动生成折叠给定树状目标所需的展开图。Robert Lang 的 TreeMaker 正是基于这一思想：先求一组满足距离条件的叶节点位置，再生成相应的 uniaxial base crease pattern。

Lang 在报告中还说明，TreeMaker 生成 crease pattern 时会区分几类结构性折痕：

- **axial creases**：位于折叠后模型的轴线方向，通常由 active paths 导出；
- **hinge creases**：位于 flap 与 flap 的连接处；
- **ridge creases**：控制 flap 的宽度和区域边界。

这些折痕给出结构角色之后，还需要计算纸层的 **stacking order**。TreeMaker 会在 facet 图上编码层序，并据此判断每条折痕是 mountain fold、valley fold，还是保持平坦 [3]。也就是说，圆填充优化只解决 “纸张资源放在哪里”；完整展开图还需要 **几何构造 + 层序判断 + 山谷赋值**。

## 4. 小结

按 Robert Lang 的数学折纸方法，本篇（圆填充与 tree method）可概括为：

1. 将目标模型抽象成带边长的树 $T=(V,E,\ell)$；这个树来自设计者给出的 stick figure，边权表示目标 flap 或连接段长度；
2. TreeMaker 的优化目标是生成 flap 数量、长度与连接关系都正确的 base，而不是直接生成最终三维造型；
3. 把叶 flap 映射为纸面上的点或圆，用
   $$
   \|p_i-p_j\|\ge s\,d_T(i,j)
   $$
   保证任意两个 flap 的纸面距离足够；
4. 加入 river 后，要求连接区域的宽度与拓扑关联匹配目标树；
5. 由 distance packing 得到的 $p_i,s$ 只解决“纸张资源放在哪里”；完整 crease pattern 还需要确定 active constraints / 相切关系、构造 skeleton 与 axial creases、填入 crease molecules、计算层序（facet ordering）并赋以 valley / mountain 山谷值；
6. 最后由 Kawasaki（交替角和相等）与 Maekawa（$|M-V|=2$）等条件检查局部平坦可折性。

因此，圆填充在折纸设计中不是孤立的 packing 问题，而是 Lang tree method 中用于分配纸张资源、保证 flap 长度、并生成 uniaxial base 的核心几何步骤。TreeMaker 如何用非线性优化求解这一 packing、以及其计算复杂性，见系列后两篇。

## 5. 参考文献

[1] Robert J. Lang. *Mathematical Methods in Origami Design*. Bridges 2009: Mathematics, Music, Art, Architecture, Culture, 2009.

[2] Erik D. Demaine, Sándor P. Fekete, and Robert J. Lang. *Circle Packing for Origami Design Is Hard*. In *Origami$^5$: Proceedings of the 5th International Conference on Origami in Science, Mathematics and Education (OSME 2010)*, Singapore, July 13–17, 2010, pages 609–626. A K Peters. Also available as arXiv:1008.1224.

[3] Erik D. Demaine and Robert J. Lang. *Facet Ordering and Crease Assignment in Uniaxial Bases*. In Robert J. Lang, editor, *Origami4*, pages 259–272. A K Peters, 2009.
