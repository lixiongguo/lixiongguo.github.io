---
layout: post
title: "SMPL 人体参数化模型"
categories: [TechSharing]
mathjax: true
---

> Loper et al., *SMPL: A Skinned Multi-Person Linear Model*, SIGGRAPH Asia 2015.

**一句话**：用一组低维参数（体型 + 姿态）描述任意人体的**可微网格**，是整个单图人体重建领域的公共底座。

![smpl+D](/imgs/smpl+D.png)

## 在表达什么

一张**固定拓扑**三角网（约 6890 顶点）+ 骨架，用低维参数控制「长什么样」和「摆什么姿势」：

| 参数 | 含义 | 典型维度 |
| :--- | :--- | :--- |
| $\beta$ | 体型（身高、胖瘦等） | $\mathbb{R}^{10}$（常用） |
| $\theta$ | 姿态（各关节相对旋转） | $\mathbb{R}^{3K}$，$K$ 关节（含根） |
| （可选）平移 / 相机 | 把人放到世界 / 图像里 | — |

输出是 posed 顶点 $M(\beta,\theta)$，可直接当 mesh 用，也可驱动服装、算关节。

## 生成公式（直觉）

1. **体型混合形状**：在休息姿态模板 $\bar T$ 上，用 $\beta$ 的 PCA 形变加出体型：

$$
T(\beta)=\bar T + B_S(\beta).
$$

2. **姿态相关形变（pose blend shapes）**：关节转动会引起皮肉拧动；用 $\theta$ 再加一项 $B_P(\theta)$，减轻「糖果纸」伪影（相对纯 LBS）。

3. **关节位置**：由体型决定，$J(\beta)$。

4. **蒙皮（LBS）**：把 $T(\beta)+B_P(\theta)$ 上的顶点按蒙皮权重 $W$ 绑到骨骼变换上，得到最终顶点：

$$
M(\beta,\theta)=\mathrm{LBS}\bigl(T(\beta)+B_P(\theta),\;J(\beta),\;\theta,\;W\bigr).
$$

整条链路对 $\beta,\theta$ **可微**，所以后面既能「优化拟合」，也能「网络回归 + 反传」。

## 为何成为标准

- 比「只回归关节点」多了**表面**，方便渲染、着装、物理；  
- 比每人扫一个 mesh 更紧凑，且姿态可编辑；  
- 局限：裸体贴身、无衣无发；手脸细节弱 → 后续 **SMPL-X**（脸/手）、**STAR** 等；着装要另加位移层或独立衣物 mesh。

## 往下读

SMPL 只是「底座」，真正要解决的是**怎么从图像里估出 $\beta,\theta$**，两条路线见：

- [SMPLify：单图优化拟合](SMPLify单图拟合.md) —— 显式能量 + 迭代优化
- [HMR：端到端回归](HMR端到端回归.md) —— 网络一次前向

> **一句话记住**：SMPL 把「人」压缩成几十个数字，且这几十个数字到顶点是全可微的 —— 可微才是它能被优化和被网络学习的原因。
