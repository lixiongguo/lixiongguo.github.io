---
layout: post
title: "FastHGP — 子空间方法加速的局部单射调和映射：附录"
category: Parameterization
categories: ["Parameterization", "Parameterization-GeometricOptimization"]
mathjax: true
---

本文是《[FastHGP — 子空间方法加速的局部单射调和映射](扭曲有界-全局调和参数化2-FastHGP.md)》的附录，收录与主文配套的 Nocedal–Wright 课后习题（18.7）与 Boyd《Convex Optimization》课后习题（5.27）。文中式号、定理编号与符号均沿用主文；每题先给出中文背景与符号说明，再抄录原题，最后说明其与主文内容的关系。

## 附录：相关课后习题（Boyd）

以下习题取自 Boyd 与 Vandenberghe《Convex Optimization》第 5 章，对应等式约束最小二乘的 KKT 条件与对偶。主文 §4 把调和约束写成 $A_{\text{lin}}z=c_{\text{lin}}$，将求解归结为带线性等式约束的二次极小化 (4)，其 KKT 系统 (5) 正是本题原型；本题给出的 KKT 条件与解的表达方式支撑主文 Theorem 6–8 中 $K$ 的可逆性以及选择性求逆的代数结构。

### 习题 5.27

> **背景**：这是第 5 章 KKT 条件与对偶的练习。带线性等式约束的最小二乘是等式约束二次规划的最简原型：目标 $\lVert Ax-b\rVert_2^2$ 严格凸（$\operatorname{rank}A=n$），约束 $Gx=h$ 满行秩（$\operatorname{rank}G=p$），因此原问题与对偶问题均有唯一最优解。题目要求写出 KKT 条件，并由 KKT 系统推导 $x^\star$ 与 $\nu^\star$ 的表达式——通常先由定常条件解出 $x$ 关于 $\nu$ 的表达式，再代入等式约束求出 $\nu^\star$（Schur 补消元）。
>
> **符号**：$A\in\mathbb{R}^{m\times n}$ 为 $m\times n$ 数据矩阵且 $\operatorname{rank}A=n$（列满秩）；$b\in\mathbb{R}^m$ 为观测向量；$x\in\mathbb{R}^n$ 为决策变量；$G\in\mathbb{R}^{p\times n}$ 为等式约束矩阵且 $\operatorname{rank}G=p$（行满秩）；$h\in\mathbb{R}^p$ 为约束右端；$\lVert\cdot\rVert_2$ 为欧氏范数；目标 $f_0(x)=\lVert Ax-b\rVert_2^2$，约束 $Gx=h$；$\nu\in\mathbb{R}^p$ 为约束 $Gx=h$ 对应的 Lagrange 乘子；$x^\star$、$\nu^\star$ 分别为原问题与对偶问题的最优解。

**等式约束的最小二乘问题。** 考虑等式约束的最小二乘问题

$$
\begin{array}{ll}
\text{minimize} & \lVert Ax-b\rVert_2^2\\
\text{subject to} & Gx=h
\end{array}
$$

其中 $A\in\mathbb{R}^{m\times n}$，$\operatorname{rank} A=n$，$G\in\mathbb{R}^{p\times n}$，$\operatorname{rank} G=p$。

给出 KKT 条件，推导原问题最优解 $x^\star$ 以及对偶问题最优解 $\nu^\star$ 的表达式。

**与主文的关系**：主文 §4 的线性约束二次极小化 (4) 为 $\min_z\lVert Dz\rVert^2\ \text{s.t.}\ A_{\text{lin}}z=c_{\text{lin}}$，其 KKT 条件 (5) 为

$$
\begin{pmatrix}2D^tD & A_{\text{lin}}^t\\ A_{\text{lin}} & 0\end{pmatrix}
\begin{pmatrix}z\\ \lambda\end{pmatrix}
=\begin{pmatrix}0\\ c_{\text{lin}}\end{pmatrix},
$$

这正是本题 KKT 系统在“目标矩阵 $2D^tD$ + 等式约束 $A_{\text{lin}}z=c_{\text{lin}}$”下的块结构；本题中 $A^TA$ 正定、$G$ 行满秩对应主文 $A_{\text{lin}}$ 满秩（Prop 11）与 $K$ 可逆（Theorem 6）的可解性设定。本题按 KKT 条件消元求 $x^\star$、$\nu^\star$ 的过程，也对应主文把 $K$ 分解后求解 (5) 的做法：主文只关心 $K^{-1}$ 中 $V_{cb}$ 对应的行（选择性求逆，§5.1），并在优化结束后用同一分解回代得到全网格映射 $z^\star$，而 Lagrange 乘子 $\lambda$ 与本题的 $\nu^\star$ 一样只出现在 KKT 系统中、不进入最终映射的数值。

## 附录：相关课后习题（Nocedal–Wright）

以下习题取自 Nocedal 与 Wright《Numerical Optimization》（第 2 版）第 18 章，对应等式约束 SQP 中的约化 Hessian（reduced-Hessian）方法。主文把调和映射限制在由线性约束 $A_{\text{hgp}}z=0$ 诱导的低维子空间 $\mathcal{N}(A_{\text{hgp}})$ 中，并用约化基与低维 Jacobian 完成优化；本题正是“只在约束零空间处理 Hessian、把法向分量交给线性化约束”的数值优化原型。

### 习题 18.7

> **背景**：这是第 18 章 SQP 部分的编程练习，要求实现由 (18.18)、(18.19a)、(18.21)、(18.23) 给出的 reduced-Hessian 方法。对等式约束问题，SQP 步方程的 KKT 系统中，步 $p_k$ 在约束法空间上的分量由线性化约束等式直接决定，而拉格朗日 Hessian $\nabla^2_{xx}L_k$ 只影响零空间分量：令 $p_k=Y_kp_Y+Z_kp_Z$（式 (18.18)），就得到法向方程 (18.19a) 与切向方程 (18.19b)。进一步可只对投影 Hessian $Z_k^T\nabla^2_{xx}L_kZ_k$ 做拟牛顿近似 $M_k$（BFGS/SR1），并用最小二乘乘子 $\hat\lambda_{k+1}$（式 (18.21)）估计乘子、丢掉交叉项 $Z_k^T\nabla^2_{xx}L_kY_k$，得到约化步方程 (18.23)。题目要求实现该算法并用它求解习题 18.3 中带 3 个等式约束的 5 变量问题（式 (18.66)–(18.69)，起点 $x_0=(-1.71,1.59,1.82,-0.763,-0.763)^T$，解 $x^*=(-1.8,1.7,1.9,-0.8,-0.8)^T$）。
>
> **符号**：$x_k\in\mathbb{R}^n$ 为第 $k$ 步迭代点（习题 18.3 中 $n=5$）；$f(x)$ 为目标函数，$c(x)\in\mathbb{R}^m$ 为等式约束向量（习题 18.3 中 $m=3$，对应式 (18.67)–(18.69)）；$A_k=\nabla c(x_k)^T$ 为约束 Jacobian，行满秩；$L(x,\lambda)=f(x)-\lambda^Tc(x)$ 为拉格朗日函数，$\nabla^2_{xx}L_k$ 为其关于 $x$ 的 Hessian；$Y_k\in\mathbb{R}^{n\times m}$、$Z_k\in\mathbb{R}^{n\times(n-m)}$ 的列分别张成 $\mathcal{R}(A_k^T)$ 与 $\mathcal{N}(A_k)$（原书常取 $Y_k=A_k^T$、$Z_k$ 列正交）；$p_k=Y_kp_Y+Z_kp_Z$ 为步分解，$p_Y\in\mathbb{R}^m$、$p_Z\in\mathbb{R}^{n-m}$ 为法向与切向分量；$M_k$ 为约化 Hessian $Z_k^T\nabla^2_{xx}L_kZ_k$ 的拟牛顿近似；$\hat\lambda_{k+1}$ 为式 (18.21) 定义的最小二乘乘子；$\nabla f_k=\nabla f(x_k)$；式 (18.19a) 为 $(A_kY_k)p_Y=-c_k$，式 (18.23) 为 $(Z_k^T\nabla^2_{xx}L_kZ_k)p_Z=-Z_k^T\nabla f_k$，式 (18.25)–(18.26) 给出 $M_k$ 的 BFGS/SR1 校正向量 $(s_k,y_k)$。

Write a program that implements the reduced-Hessian method given by (18.18), (18.19a), (18.21), (18.23). Use your program to solve the problem given in Exercise 18.3.

**与主文的关系**：主文与本题同属于“只在等式约束诱导的低维子空间里做优化”的方法：主文把 HGP 调和系统 $A_{\text{hgp}}z=0$ 的解限制在约化子空间 $\mathcal{N}(A_{\text{hgp}})$（维数 $2(|\partial V|+|C|+n-1)$，与网格密度无关），以 $c_{\text{int}}$ 为低维参数；这与 reduced-Hessian 方法仅在约束零空间 $\mathcal{N}(A_k)$ 中维护/求解约化 Hessian $Z_k^T\nabla^2_{xx}L_kZ_k$、而把法向分量交给线性化约束 (18.19a) 的做法同构。主文 §4 的 KKT 系统 (5) 与本题的步方程 (18.18)、(18.19a)、(18.23) 都通过分解变量/步来绕开全空间 Hessian；差别在于 reduced-Hessian SQP 用拟牛顿矩阵 $M_k$ 近似约化 Hessian（并求最小二乘乘子 $\hat\lambda_{k+1}$），而主文的 Projected Newton 在约化子空间内使用解析二阶信息（$\tilde J^TQ_i\tilde J$ 装配的 Hessian）。本题可作为理解“用约束零空间基底把大问题降维”的数值优化对照练习。

---

**论文**：Eden Fedida Hefetz, Edward Chien, Ofir Weber. *A Subspace Method for Fast Locally Injective Harmonic Mapping*. Computer Graphics Forum (Eurographics), 38(2), 2019.
