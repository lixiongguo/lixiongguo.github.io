# 模板与写法清单

## 1. 对应表

文件：`_posts/<分类路径>/<教材名>-课后习题对应.md`

```markdown
---
layout: post
title: "<教材名>：课后习题 ↔ 解读文章对应表"
category: Parameterization
categories: ["Parameterization", "Parameterization-Appendix"]
mathjax: true
---

## 按解读文章反查习题

> 文章 → 对应习题速查表；同一题可对应多篇文章。题号对应的题目原文与主题见配套文件 [<配套习题文件标题>](<配套习题文件名>.md)。

| 解读文章 | 对应习题 |
|:---|:---|
| [文章标题](<文章文件名>.md) | 2.3, 2.12, 7.1, 7.5 |
```

要求：只保留反查表；文件名含空格时用 `%20`；题号升序；不要把习题原文复制进该文件。

## 2. 推导/证明类习题模板

```markdown
### 习题 A.1 <标题>

> **背景**：说明来源节号（如 §2.1）、为什么需要这个结论、证明思路概述。若含独立公式，公式与续段一并加 `>`：
>
> $$
> ...
> $$
>
> **符号**：逐个解释本题出现的符号（定义域/维数、指标范围、适当维数的单位阵、常数、投影/逆/转置等），并指出沿用附录开头约定的符号。

**题目**：证明

$$
...
$$

**证明**：第一步……

$$
...
$$

**分项名**：……

$\square$
```

## 3. 教材习题附录模板

```markdown
### 习题 2.3

> **背景**：该题在教材第几章、练习什么基本技能、与主文哪个概念相呼应。
>
> **符号**：解释题面中全部变量、矩阵维数、梯度/Hessian 记号与术语。

<英文原题照录>

**与主文的关系**：对应主文的式 (n)、Algorithm 1 或具体节号，说明用途。
```

在尚未拆分的同一篇文章内，标题用 `**与本文的关系**`。

**块引用规则**：题目的 **背景** 与 **符号** 两段都用 `>` 弱化显示；块内空行写 `>`；若段内出现独立 `$$` 公式，公式每一行和后续段落都要加 `> `（如 `> $$`）。

## 4. 独立附录文章与互链

独立文章 front matter：

```markdown
---
layout: post
title: "<主标题>：附录"
category: Parameterization
categories: ["Parameterization", "Parameterization-GeometricOptimization"]
mathjax: true
---

本文是《[<主标题>]({% post_url <分类路径>/<主文文件名无扩展名> %})》的附录，收录附录 A–D。文中式号 (1)–(16)、Algorithm 编号与节号 §x.y 均沿用主文编号；为便于独立阅读，每道题先给出背景，再说明题目中出现的符号，最后给出题目与证明。

## 附录 A：...
```

主文末尾指引：

```markdown
## 附录

附录 A–D（……）已单独成文，见《[<主标题>：附录]({% post_url <分类路径>/<附录文件名无扩展名> %})》。

---

**论文**：作者. [*标题*](DOI 链接). 期刊信息.
```

注意：独立文中把“与本文的关系”改为“与主文的关系”，正文里指代主文的“本文”也要改。

## 5. 符号说明检查清单

- 向量/矩阵的维数：如 $x\in\mathbb{R}^{dn}$、$H\in\mathbb{R}^{dn\times dn}$、$T_j\in\mathbb{R}^{d\times d}$。
- 指标范围：$\sum_j$ 遍历什么、$\sum_k$ 的 $k$ 取哪些值、$i=1,\dots,n/2$。
- 特殊记号：$\otimes$、$\mathrm{vec}$、$\lVert\cdot\rVert_F$、$\lVert\cdot\rVert_*$、$SO(d)$、$T^{-T}$、$\nabla$ 与 $\nabla^2$。
- 常数与辅助量：$c_0,c_1,c_2,c,\alpha,\theta,\theta_{\mathrm{acc}},\rho,m$ 各自含义及是否依赖迭代步。
- 重载符号：如矩阵维数 $p$ 与搜索步 $p_n$ 不同；$d$ 为空间维数还是常数项时明确区分。
- 术语：poorly scaled、ill-conditioned、KKT、partial separable、compactifying transformation 等给出中文解释。
