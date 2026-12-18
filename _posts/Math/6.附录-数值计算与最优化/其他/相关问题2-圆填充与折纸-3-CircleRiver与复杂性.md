# Circle-River 设计与计算复杂性

> 本系列（相关问题2）共三篇：①《折纸设计中的圆填充与 Tree Method》；②《TreeMaker 的非线性优化算法：ALM 与 FSQP》；③《Circle-River 设计与计算复杂性》。

## 1. Circle-River 设计

更一般的模型不仅包含叶 flap，还包含内部边所需的连接纸带。Demaine、Fekete、Lang 在 *Circle Packing for Origami Design Is Hard* 中把这类问题形式化为 **circle/river origami design**，并指出它可以看成一个带树拓扑约束的 packing 问题 [2]：

- 圆表示叶 flap；
- river 表示树中内部边；
- 圆和 river 的接触/相邻关系必须与树结构一致；
- 在固定纸张区域中，目标是最大化整体缩放因子 $s$。

可以把它写成如下几何可行性问题：

$$
\text{给定 } (T,\ell),\Omega,s,\quad
\text{是否存在一组圆和 river，使其在 }\Omega\text{ 中无重叠并满足树的关联关系？}
$$

若只考虑叶节点距离，约束是

$$
\|p_i-p_j\|\ge s\,d_T(i,j).
$$

加入 river 后，还要额外要求 river 的宽度、端点连接、相邻关系与树边一致。也就是说，circle packing 是 tree method 的一个较简化版本；circle-river packing 才更接近完整的树形折纸设计。

Demaine 等人的论文还特别指出一个重要的特例：如果目标树是 **star tree**，只有一个内部节点，那么不存在 river，tree method 的优化就退化为单纯的圆放置问题。每个叶节点对应一个圆，圆半径由连接该叶节点的树边长度决定。因此，普通 circle packing 的困难性会直接传递到 origami tree method 的优化步骤中。

![Demaine et al. Figure 2：星形树及两种圆 packing 解](imgs/origami-circle-fig2.png)

*Figure 2（Demaine、Fekete、Lang [2]）：左：星形树 $T$（一个内部节点 $F$，五个叶节点 $A,\dots,E$）；中、右：叶节点顶点布局的两种可能解，每个解对应一组以叶节点为圆心的圆 packing。星形树没有内部边，故不存在 river，问题退化为普通 circle packing（不同初始布局可能得到不同局部解）。*

## 2. 复杂性：为什么自动折纸设计很难

相关理论证明了 Circle-River 设计问题具有很高的计算复杂度。这里需要修正一个容易写错的说法：Demaine、Fekete、Lang 证明的是 **NP-hard**，而不是完整意义上的 **NP-complete** [2]。原因是，对一般 circle packing 而言，紧致最优解可能涉及复杂实数坐标；论文中也明确提到，Circle Packing 是否属于 NP 在一般情形下并不清楚。

这与一般平坦折纸问题的困难性有关，但不是同一个命题。Bern 和 Hayes 早已证明：给定任意 crease pattern，判断山谷赋值，甚至在山谷赋值已知时判断纸层 stacking order，都可能是 NP-complete [4]。而 tree method 生成的 crease pattern 带有额外结构信息，所以其后续 crease assignment / facet ordering 可以按专门算法处理 [3]。

直观原因是：我们不仅要放置几何对象，还要同时保持它们的相邻关系、尺度比例和非重叠约束。更精确地说，tree method 的计算过程可以分成两步：

1. **优化步骤**：求关键 leaf vertices 的位置和最大尺度 $s$；
2. **构造步骤**：根据这些顶点构造 crease pattern，并给出 mountain / valley / unfolded 赋值。

Demaine、Fekete、Lang 在论文中把这种两段式算法拆开说明：

- **前半：disk/river packing**。圆盘填充（后来扩展为圆盘与等宽曲线 “rivers” 的混合填充）给出折痕图区域与折叠后对应区域（称为 “flaps”）之间的映射；该映射由非线性约束优化求解，已存在高效的近优（near-optimal）算法。全局最优是否存在高效算法仍是未知问题；但鉴于该问题与 square packing（同样是 NP-complete）相似，原文认为希望不大。
- **后半：molecules 装饰**。算法第二步用折叠所需实际折痕“装饰” packing，这些折痕模式称为 “molecules”；折痕位置可在多项式时间内算出。尽管一般 crease assignment 问题是 NP-complete，这里的额外信息足够多，使 crease assignment 也几乎可以确定为多项式时间。

Demaine 等人的重点结论是：第二步在 tree method 提供的额外结构下可以是多项式时间的；困难主要集中在第一步的 packing / optimization。

一个典型的判定版本为：

$$
\text{CRP}(T,\ell,\Omega,s)=
\begin{cases}
\text{YES}, & \text{若存在尺度 }s\text{ 的合法 circle-river packing},\\
\text{NO}, & \text{否则}.
\end{cases}
$$

Demaine 等人的困难性证明使用了从 **3-Partition** 的归约。3-Partition 给定 $3n$ 个数，要把它们分成 $n$ 个三元组，使每组三个数的和都等于指定容量；这是一个强 NP-complete 问题。论文的几何构造大意如下：

1. 用若干大圆强迫出一组特定形状的空隙，称为 **symmetric 3-pockets**；
2. 每个 3-pocket 由三个相切圆围出，内部只能以特定方式放入一个中等大小的 **plug** 圆和三个小 **shim** 圆；
3. shim 圆的半径编码 3-Partition 中的数值；
4. 一个 3-pocket 能否容纳某三个 shim，等价于对应三个数能否组成一个合法三元组；
5. 通过构造足够多的 pocket，就把 3-Partition 实例转化成 circle placement / circle packing 实例。

![Demaine et al. Figure 3：symmetric 3-pocket 与 plug、shims](imgs/origami-circle-fig3.png)

*Figure 3（Demaine、Fekete、Lang [2]）：symmetric 3-pocket、plug 与 shims。由三个相切圆围出的 3-pocket 内可放入一个中等大小的 plug 圆与三个小 shim 圆，当且仅当对应三个数之和不超过容量 $1$。*

论文分别给出了三角形纸、矩形纸和正方形纸上的构造：

- 对 **三角形纸**，利用单位圆在等边三角形中的唯一六角格 packing，产生 $k^2$ 个 symmetric 3-pockets；
- 对 **矩形纸**，用单位圆的刚性排列强迫出一排 3-pockets；
- 对 **正方形纸**，构造更复杂的 gadget：先用四个半径 $1/2$ 的大圆产生 symmetric 4-pocket，再用中心圆、plug 圆、fixation 圆递归产生所需的 3-pockets。

![Demaine et al. Figure 8：等边三角形中的单位圆 packing](imgs/origami-circle-fig8.png)

*Figure 8（Demaine、Fekete、Lang [2]）：边长为 $2k$ 的等边三角形中 $(k+2)(k+1)/2$ 个单位圆的唯一六角格 packing，留下 $k^2$ 个全等的 symmetric 3-pockets（黑色空隙）——三角形纸归约的关键 gadget。*

![Demaine et al. Figure 10：正方形纸的 gadget](imgs/origami-circle-fig10.png)

*Figure 10（Demaine、Fekete、Lang [2]）：正方形纸的 gadget。四个半径 $1/2$ 的大圆产生 symmetric 4-pocket，13 个圆在其中具有唯一 packing，由此产生四个更小的 symmetric 3-pocket（箭头所示）。*

因此，论文得到的关键结论是：

$$
\text{circle/river origami design for triangular, rectangular, and square paper is NP-hard.}
$$

并且作为推论：

$$
\text{deciding whether a given set of circles can be packed into a given square is NP-hard.}
$$

这说明 TreeMaker 这类工具通常不会尝试穷举全局最优，而是结合非线性优化、启发式搜索和局部几何构造来寻找可用解。

论文也给出了一个正向结果：如果允许使用更大的正方形，那么任意总面积不超过 $1$ 的圆集合，都能放进边长

$$
\gamma=\frac{4}{\sqrt{\pi}}\approx 2.2567
$$

的正方形中。证明思路是把每个圆 $C_i$ 外接到一个尺寸按二进制层级取整的正方形 $S_i$，然后用 quadtree 式递归细分把这些正方形装入大正方形。这个结果给出的是一个通用上界或近似保证，而不是 TreeMaker 想要的最优、聚簇、拓扑相邻关系正确的布局。

![Demaine et al. Figure 12：quadtree packing](imgs/origami-circle-fig12.png)

*Figure 12（Demaine、Fekete、Lang [2]）：quadtree 装箱保证任意总面积不超过 $1$ 的圆集合都能装入边长 $\gamma=\frac{4}{\sqrt{\pi}}\approx 2.2567$ 的正方形。它不保证 circle-river origami design 所需的聚簇与树拓扑相邻关系。*

Demaine 等人还指出几个开放点：最小充分正方形边长的最优常数仍可改进；circle placement 与 circle packing 的近似界也有差别；更重要的是，上述 quadtree packing 不会自动满足 circle-river origami design 中“树上接近的对象在纸面上也应相邻”的聚簇要求。对于带正宽度 river 的情形，如何近似所需纸张尺寸仍是更困难的问题。

## 3. 小结

- 更一般的模型是 **circle/river origami design**：圆表示叶 flap，river 表示树中内部边，圆与 river 的接触、相邻关系必须与目标树一致，目标仍是最大化尺度 $s$。
- 当目标树是 star tree 时不存在 river，问题退化为普通圆放置 / circle packing，其困难性直接传递到 tree method 的优化步骤。
- Demaine、Fekete、Lang 证明：三角形、矩形、正方形纸上的 circle/river origami design 是 **NP-hard**（从 3-Partition 归约，用 symmetric 3-pockets、plug、shim 等 gadget 编码数值）；但一般 circle packing 是否属于 NP 并不清楚，所以不能断言 NP-complete。
- 与一般平坦折纸不同：Bern 和 Hayes 证明一般 crease pattern 的山谷赋值与 stacking order 可能是 NP-complete；而 tree method 的 crease pattern 带有额外结构，其构造步骤（分子填充、层序、山谷赋值）可以是多项式时间，困难集中在第一步的 packing / optimization。
- 正向结果：任意总面积不超过 $1$ 的圆集合可放入边长 $\gamma=\frac{4}{\sqrt{\pi}}\approx 2.2567$ 的正方形（quadtree 细分）；但这不保证聚簇与树拓扑相邻关系。
- 因此 TreeMaker 通常不穷举全局最优，而是用非线性优化、启发式搜索和局部几何构造寻找可用解，并接受局部最优。

## 4. 参考文献

[2] Erik D. Demaine, Sándor P. Fekete, and Robert J. Lang. *Circle Packing for Origami Design Is Hard*. In *Origami$^5$: Proceedings of the 5th International Conference on Origami in Science, Mathematics and Education (OSME 2010)*, Singapore, July 13–17, 2010, pages 609–626. A K Peters. Also available as arXiv:1008.1224.

[3] Erik D. Demaine and Robert J. Lang. *Facet Ordering and Crease Assignment in Uniaxial Bases*. In Robert J. Lang, editor, *Origami4*, pages 259–272. A K Peters, 2009.

[4] Marshall Bern and Barry Hayes. *The Complexity of Flat Origami*. In *Proceedings of the 7th ACM-SIAM Symposium on Discrete Algorithms*, pages 175–183, 1996.
