---
layout: post
title: "强化学习：AlphaGo 系列与 AlphaZero"
date: 2024-04-02
categories: [ReinforcementLearning]
---

> 前置：[强化学习：AlphaGo]({% post_url 2.Machine Learning/3.强化学习与控制/2022-03-01-强化学习：AlphaGo %})。本文是原「综合」一章拆出的独立笔记，梳理 AlphaGo 各版本演进、AlphaGo Zero 与 AlphaZero 的改动、核心技术遗产与局限。

## AlphaGo 各版本演进

| 版本 | 时间 | 里程碑 | 技术特点 |
|:-----|:-----|:--------|:---------|
| **AlphaGo Fan** | 2015.10 | 以 5:0 战胜欧洲冠军樊麾二段 | 首次公开亮相 |
| **AlphaGo Lee** | 2016.03 | **4:1 战胜李世石九段** | 震撼世界；使用了上述完整 pipeline |
| **AlphaGo Master** | 2017初 | 网上 60:0 横扫中日韩顶尖棋手 | 单机器 4 TPU；引入更多 RL 迭代 |
| **AlphaGo Zero** | 2017.10 | **从零自学，100:0 碾压 AlphaGo Lee** | 无需人类棋谱；统一网络；残差架构 |
| **AlphaZero** | 2018 | **通用框架：围棋/国际象棋/日本将棋均超越人类** | 终极形态 |

## AlphaGo Lee 的硬件配置

| 组件 | 规格 | 数量 |
|:-----|:-----|:-----|
| **CPU** | Intel Xeon | 1208 cores |
| **GPU (策略/价值网络推理)** | NVIDIA Tesla K40 | 176 台 |
| **TPU (自我对弈训练)** | Google custom ASIC | 未公开（推测数十台） |
| **分布式计算集群** | — | 约 1920 个 CPU/GPU 线程并行 MCTS |
| **功耗** | — | 约 1 MW |

## AlphaGo Zero 的革命性改进

AlphaGo Zero 相比原版 AlphaGo 做了**根本性的简化**：

```
AlphaGo (Lee):                         AlphaGo Zero:
────────────────────                  ────────────────────
1. 人类棋谱 SL 训练                     ❌ 完全不需要
2. 策略网络 + 价值网络 分离             ✅ 合并为单一 f_θ 网络
3. 策略网络 + 快速 rollout 并行         ❌ 去掉 rollout，只用价值头
4. 手工设计的特征平面                   ✅ 仅用黑白两色棋子 + 历史 7 步 + 轮次
5. 普通 CNN                            ✅ ResNet (20/40 blocks)
6. UCB/PUCT 选择                        ✅ 改进的 UCB (加入虚拟损失/dirtual loss)
```

**Zero 的训练过程**：

$$\text{Day 1: 随机 → Day 3: 超越 Fan → Day 21: 超越 Lee → Day 40: 超越 Master}$$

**零人类知识输入**，仅靠：
1. 围棋规则（合法落子判断）
2. 自我对弈
3. 一个神经网络

## AlphaZero 通用化

AlphaGo Zero 的思想被推广到其他完美信息博弈：

| 游戏 | AlphaZero 训练时长 | ELO 提升 | 备注 |
|:-----|:---------------------|----------|:-----|
| **围棋 (19×19)** | ~40 天 | 超越 AlphaGo Zero | |
| **国际象棋** | ~4 小时 | **超越 Stockfish 8**（引擎版） | Stockfish 用 αβ 搜索 + 手工评估函数 |
| **日本将棋 (Shogi)** | ~2 小时 | **超越 Elmo** | 同上 |
| **一般化** | 统一算法 | 三项全能 | 同一套代码、同一个网络架构 |

## 核心技术遗产

AlphaGo 系列留下的深远影响：

### 1. MCTS + Deep Learning 范式

$$\pi(a|s) = N(s,a)^{1/\tau} \quad (\tau: \text{温度参数})$$

这一范式已被广泛复制于：
- **扑克**：Pluribus/Libratus (Texas Hold'em)
- **星际争霸**：AlphaStar
- **卡牌游戏**：DouZero (斗地主)
- **数学证明**：Lean Copilot

### 2. 自我对弈 (Self-Play) 作为数据引擎

> **无需人类标注数据**——智能体自己生成的经验就是最好的训练材料。

这一思想催生了：
- **OpenAI Five**（Dota 2）：180 年自我对弈等效经验
- **MuZero**：甚至不需要已知规则，从像素中学出模型再自我对弈
- **EfficientZero**：在 Atari 上仅需 100k 环境交互就超越人类

### 3. 价值引导搜索 (Value-Guided Search)

将**长期规划**（MCTS 搜索）与**直觉评估**（神经网络估值）结合，解决了传统规划方法中的**评估函数瓶颈**：

| 时代 | 评估方式 | 局限 |
|:-----|:---------|:-----|
| 传统 AI (Deep Blue) | **人工设计的评估函数**（材料分 + 位置加成） | 无法覆盖复杂局面 |
| 纯 MCTS (pre-2015) | **Rollout 结果** | 噪声大、方差高 |
| **AlphaGo 系列** | **神经网络估值** | 低偏差、端到端可微 |

### 4. 探索-利用的最优平衡

PUCT 公式中的 $C_{puct}$ 参数体现了深刻的数学洞察：

$$U(s,a) = Q(s,a) \underbrace{+ C \cdot P(a|s) \cdot \frac{\sqrt{n_s}}{1+n_{sa}}}_{\text{探索项：先验概率越高、探索越少，则越倾向于尝试}}$$

- $Q$ 代表**利用 (exploitation)**：历史经验表明这个动作好不好
- 第二项代表**探索 (exploration)**：策略网络认为这个动作有多大潜力
- 两者的平衡由 $C$ 控制，且随 $n_{sa}$ 增长自动衰减（置信度越高，越信任 $Q$）

## 局限性与开放问题

| 问题 | 说明 |
|:-----|:-----|
| **计算成本极高** | AlphaGo Lee 每步约需数千万次 MCTS 迭代，单机无法复现 |
| **不可解释性** | 神经网络的下法往往超出人类理解（如 vs 李世石 "God Move 37"） |
| **泛化到不完美信息博弈困难** | 隐藏信息（如对手手牌）使得 MCTS 的确定性假设失效 |
| **对环境依赖强** | 自我对弈要求环境可高速仿真；现实世界的机器人控制无法如此高效地 self-play |
| **Sample efficiency** | 即使是 AlphaZero 也需要海量自我对弈才能收敛 |

## 延伸阅读路线

```
入门:
├── Silver, D. et al. "Mastering the game of Go..." Nature 2016  ← AlphaGo 原始论文 ⭐⭐⭐
│
进阶:
├── Silver, D. et al. "Mastering the game of Go without human knowledge" Nature 2017  ← AlphaGo Zero ⭐⭐⭐
├── Silver, D. et al. "A general reinforcement learning algorithm that masters chess, shogi, and Go" Science 2018  ← AlphaZero ⭐⭐⭐
│
前沿:
├── Schrittwieser, J. et al. "Mastering Atari, Go, Chess and Shogi by Planning with a Learned Model" 2020  ← MuZero ⭐⭐⭐
├── Ye, H. et al. "Mastering Atari Games with Sample-Efficient MCTS" ICLR 2022  ← EfficientZero
│
理论基础:
├── Kocsis, Szepesvári "Bandit based Monte-Carlo Planning" ECML 2006  ← UCT 原论文
├── Browne et al. "A Survey of Monte Carlo Tree Methods" IEEE TCIAIG 2012  ← MCTS 综述
└── Sutton, Barto "Reinforcement Learning: An Introduction" Ch. 2  ← MDP 基础
```
