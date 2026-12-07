---
layout: post
title: "敏感性分析应用：Sensitive Couture 布料设计"
category: Parameterization
categories: ["Parameterization", "Parameterization-Appendix"]
mathjax: true
---

> 应用实例笔记，理论部分见 [敏感性分析与影子价格](2019-07-15-敏感性分析.md)。
> 文献：Umetani, Kaufman, Igarashi, Grinspun, *Sensitive Couture for Interactive Garment Modeling and Editing*, SIGGRAPH Asia 2011。（PDF 文件名 "Sensitive Contour" 系 Couture 之误。）

## 它要解决什么

服装设计要在**二维版片**（纸样）与**三维悬垂**之间来回迭代：画版片 → 做衣服 → 看效果 → 改版片。每次迭代都要重做一次非线性布料模拟，太慢。

这篇的做法：把**敏感性分析**（参数扰动的一阶响应）当引擎，让 2D 编辑实时带动 3D 形状，再在空闲时间用真模拟校正。工具名 "Sensitive Couture" 就来自这里——敏感性 + 定制。

## 核心方程

2D 版片与 3D 形态由**静力平衡**联系：

$$
R(X,\boldsymbol x)=\boldsymbol F(X,\boldsymbol x)-\boldsymbol Q(X,\boldsymbol x)=\boldsymbol 0,
\qquad X\in\mathbb R^{2n},\ \boldsymbol x\in\mathbb R^{3n},
$$

$X$ 是未变形（2D）构型，$\boldsymbol x$ 是变形后（3D）构型，$\boldsymbol F,\boldsymbol Q$ 是外力与内力。对 $(X,\boldsymbol x)$ 一阶展开：

$$
\nabla_X R\,\Delta X+\nabla_{\boldsymbol x}R\,\Delta\boldsymbol x=\boldsymbol 0
\quad\Longrightarrow\quad
\boxed{\Delta\boldsymbol x=-(\nabla_{\boldsymbol x}R)^{-1}\nabla_X R\,\Delta X=S\,\Delta X}
$$

$S\in\mathbb R^{3n\times 2n}$ 是**设计敏感矩阵**；$\nabla_{\boldsymbol x}R$ 就是非线性静力问题的**刚度矩阵** $K$。一次分解，之后每次编辑只需回代。

## 与笔记的对应

| 笔记（敏感性分析） | 本文 |
|--|--|
| 参数 $u,v$（约束右端） | 参数 $X$（2D 版片） |
| 状态 $x^*$ | 状态 $\boldsymbol x$（3D 形态） |
| KKT 系统 | 静力平衡 $R=0$ |
| 值敏感性 $p^*(u,v)$ | 解敏感性 $\boldsymbol x(X)$ |
| 对偶变量 $\lambda^*$ | 敏感矩阵 $S=\partial\boldsymbol x/\partial X$ |
| $\partial p^*/\partial u_i=-\lambda_i^*$ | $\Delta\boldsymbol x=S\,\Delta X$ |

两者是同一件事的两面：都是对平衡方程做**隐函数求导**。笔记 §3.2 的灵敏度方程组是它的 KKT 版本（多了乘子），本文是没有约束的版本（只剩 $K$）。

## $\lambda$ 就是伴随变量

这条最值得记住。求一个标量 $f_0(\boldsymbol x(X))$ 对参数的导数，有两条路：

- **直接法**：对每个参数解 $K\,\partial\boldsymbol x/\partial X_j=-\partial R/\partial X_j$，得整个 $S$（$m$ 次回代）。本文要整个 $S$，因为后面的插值模型要用它。
- **伴随法**：解一次 $K^\top\boldsymbol w=\nabla_{\boldsymbol x}f_0$，然后 $\dfrac{df_0}{dX}=-\boldsymbol w^\top\nabla_XR$。

而 KKT 的定常条件 $\nabla_{\boldsymbol x}f_0+J^\top\lambda=\boldsymbol 0$ 说明 $\boldsymbol w=-\lambda$。也就是说：

$$
\text{对偶变量}\ \lambda\ =\ \text{伴随变量}\ \boldsymbol w,
\qquad
\frac{\partial p^*}{\partial u_i}=-\lambda_i^*
\ \text{就是一次伴随回代}
$$

这解释了笔记 §10 的"对偶变量几乎免费"：它只是拿已经分解好的矩阵再做一次回代。也说明选直接法还是伴随法只看一件事——**要整个解场还是要一个标量**。

## 影子价格 = 缝合力

布料的缝合、接触、不可伸长都是约束，其 Lagrange 乘子就是**维持约束的力**。于是笔记里的互补松弛在这里有了实体：

- $\lambda>0$（约束积极）⟺ 该处**受拉、绷紧**，扰动一单位要付出 $\lambda$ 的代价；
- $\lambda=0$（约束不积极）⟺ 该处**松弛、可滑移**，微调无影响。

"哪里被拉扯"这个裁缝直觉，就是逐约束读一遍互补松弛。

## 为什么线性化不够：凸与非凸的分界

笔记 §5.3 说：$p^*(b)$ 分段线性，$\lambda^*$ 只在最优基不变的区间内有效，跨区间就跳变。本文 §4 有一节叫 **"Linear sensitivity is insufficient"**：屈曲、褶皱、静摩擦让 2D→3D 强非线性，单点线性化在大编辑下失真。

对策是**多点采样**：把若干个设计点上的 $(\boldsymbol x_m,S_m)$ 缓存起来，用广义移动最小二乘（GMLS）拼一个局部模型

$$
\boldsymbol x(d)=\sum_m \boldsymbol x_mN_m(d)+\sum_m\sum_j S_j^mN_j^m(d),
$$

其中既用零阶数据（形状）也用一阶数据（敏感矩阵）。图 5 的对比正是三级阶梯：无敏感性 → 滞后抖动；线性敏感性 → 平滑但形状失真；GMLS → 接近真解。

这是两者最本质的差别：

| | 凸（笔记） | 非凸（本文） |
|--|--|--|
| 一阶信息效力 | **全局**：$p^*(u)\ge p^*-\lambda^\top u$ 对任意扰动成立 | **局部**：只在当前平衡分支附近成立 |
| 失效机制 | 最优基切换 | 平衡分支切换 / 屈曲 |
| 补救 | 重新求解、加割平面 | 重采样 + GMLS、重做静力模拟 |

一句话：**凸性决定一阶信息是全局不等式还是局部线性化**。

## 成本

$S$ 的每一列就是一次线性回代，不需要重做非线性模拟——这正是笔记 §10.2 "灵敏度方程组可利用已有矩阵分解直接回代"的工业实例。本文还把弯曲模型换成 Hessian 为常数的等距弯曲模型（IBM），使分解可以长期复用，把"回代很便宜"推到极致。

## 小结

- 敏感性分析不只是解释最优值的后处理，它可以直接当**交互式求解器**用；
- 对偶变量 $\lambda$ 的另一个身份是**伴随变量**，值敏感性与解敏感性由同一个 $K$ 的两种回代给出；
- 影子价格在力学里就是**约束力**，互补松弛就是"紧绷/松弛"；
- 一阶信息只有在凸问题里才有全局效力，非凸时必须靠重采样把局部模型拼成全局近似。
