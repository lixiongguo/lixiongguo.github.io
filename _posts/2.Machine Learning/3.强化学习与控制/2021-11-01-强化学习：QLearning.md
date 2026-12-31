---
layout: post
title: "强化学习：时间差分估计"
date: 2023-12-01
categories: [ReinforcementLearning]
---

<style>
.post-content {
  line-height: 1.9;
}
.post-content p {
  margin: 0 0 1.15em;
}
.post-content h2 {
  margin: 2.4em 0 0.9em;
  padding-bottom: 0.35em;
  border-bottom: 1px solid #e5e7eb;
  font-size: 1.5em;
  line-height: 1.4;
}
.post-content h3 {
  margin: 1.9em 0 0.75em;
  font-size: 1.2em;
  line-height: 1.5;
}
.post-content ul,
.post-content ol {
  margin: 0 0 1.2em;
  padding-left: 1.6em;
}
.post-content li {
  margin: 0.35em 0;
}
.post-content mjx-container[display="true"] {
  margin: 1.2em 0 !important;
  overflow-x: auto;
  overflow-y: hidden;
}
.post-content pre {
  margin: 1.4em 0;
  padding: 1em 1.2em;
  line-height: 1.65;
}
.post-content table {
  margin: 1.4em 0;
  font-size: 0.92em;
  line-height: 1.7;
}
@media (max-width: 640px) {
  .post-content h2 { font-size: 1.35em; }
  .post-content h3 { font-size: 1.12em; }
}
</style>

蒙特卡洛（Monte Carlo）和时间差分（Temporal-Difference，TD）是强化学习中估计价值函数的两种基本思路。本文先从蒙特卡洛方法出发，看看如何把“跑完整个回合再求平均”改造成增量更新；随后介绍 TD 估计与 SARSA，最后重点展开 Q-learning 的更新直觉、算法流程和使用时的注意事项。

## 蒙特卡洛方法

蒙特卡洛方法是一类通过大量随机采样，再利用概率统计从采样结果中估计目标量的方法。例如，向正方形内随机撒豆子，统计落在内切圆中的比例，就可以估算圆的面积。强化学习借用了这一思想：**不依赖环境模型，直接从实际交互得到的回报中估计价值**。

![蒙特卡洛方法示意](https://lgximgs.oss-cn-beijing.aliyuncs.com/images/image-20250227093707927.png)

智能体与环境交互后会得到若干条轨迹。根据大数定律，样本回报的平均值会在采样足够多时趋近其期望；而状态价值本身就被定义为期望回报，所以可以用经验平均来估计。

以策略 $\pi$ 下的状态价值 $V_\pi(s)$ 为例。假设已采集大量完整轨迹，对每条轨迹从后往前计算每一步的回报 $G_t$。这里采用**首次访问（first-visit）**的约定：若状态 $s$ 在这条轨迹中于时刻 $t$ 第一次出现，就执行：

1. 将该状态的访问次数加一：$N(s) \leftarrow N(s) + 1$；
2. 将该状态对应的回报累加到总回报：$S(s) \leftarrow S(s) + G_t$。

其中，$N(s)$ 是状态 $s$ 的累计访问次数，$S(s)$ 是这些访问对应回报的累计和（注意不要与状态集合 $S$ 混淆）。

遍历完所有轨迹后，状态价值的估计为

$$
V(s)=\frac{S(s)}{N(s)}.
$$

当 $N(s)\to\infty$ 时，根据大数定律，$V(s)$ 会收敛到 $V_\pi(s)$。

### 从样本平均到增量更新

原始做法要先保存所有回报，等全部轨迹结束后再求平均，既占存储也不方便在线更新。设已经依次得到样本 $x_1,x_2,\ldots,x_t$，其样本均值为

$$
\mu_t=\frac{1}{t}\sum_{j=1}^{t}x_j.
$$

把最后一项单独拆出，并利用 $\mu_{t-1}=\frac{1}{t-1}\sum_{j=1}^{t-1}x_j$，可得

$$
\begin{aligned}
\mu_t
&=\frac{1}{t}\left(\sum_{j=1}^{t-1}x_j+x_t\right) \\
&=\frac{1}{t}\left((t-1)\mu_{t-1}+x_t\right) \\
&=\mu_{t-1}+\frac{1}{t}\left(x_t-\mu_{t-1}\right).
\end{aligned}
$$

其中，$x_t-\mu_{t-1}$ 是当前样本与旧均值之间的偏差，$\frac{1}{t}$ 决定修正的幅度。于是，新均值不必重算全部历史，只要在旧均值上做一次小修正。

把样本均值换成价值估计，并用学习率 $\alpha$ 代替 $\frac{1}{N(s)}$，就得到增量式蒙特卡洛更新：

$$
V(S_t)\leftarrow V(S_t)+\alpha\left[G_t-V(S_t)\right].
$$

学习率 $\alpha$ 控制每次向目标 $G_t$ 修正多少。由于 $G_t$ 仍然是整条轨迹的真实回报，这种更新通常要等回合结束后才能进行；在充分访问各状态、学习率满足适当条件时，估计收敛。

同理，把状态价值换成动作价值，就得到

$$
Q(S_t,A_t)\leftarrow Q(S_t,A_t)+\alpha\left[G_t-Q(S_t,A_t)\right].
$$

有了动作价值估计 $Q(s,a)$，就可以在当前状态选择 $Q$ 值最大的动作来改进策略。不过，蒙特卡洛方法必须等完整回合结束，对于回合很长、难以终止或需要在线更新的任务并不方便，这正是时间差分方法要解决的问题。

### 算法示意

下面的代码片段展示了首次访问型蒙特卡洛估计。`policy` 表示采样时使用的行为策略，实际训练中通常配合 $\varepsilon$-贪心探索；`visit_counts` 记录的是每个“状态—动作”对被首次访问的次数。

~~~python
# 代码片段 1：首次访问型蒙特卡洛
visit_counts = np.zeros_like(Q_table, dtype=float)

for episode_idx in range(num_episodes):
    episode = generate_episode(policy)  # 按当前行为策略采样一条完整轨迹
    G = 0.0
    visited = set()

    for t in reversed(range(len(episode))):
        state, action, reward = episode[t]
        G = reward + gamma * G  # 从后往前计算回报

        if (state, action) not in visited:
            visited.add((state, action))
            visit_counts[state, action] += 1
            Q_table[state, action] += (
                G - Q_table[state, action]
            ) / visit_counts[state, action]

            # 贪心策略提升
            policy[state] = np.eye(num_actions)[np.argmax(Q_table[state])]
~~~

## 时间差分估计

蒙特卡洛必须完成一个回合才能更新；如果任务需要很多步才结束，更新就会很慢，而且整条轨迹的回报波动较大，估计方差也较高。能否每走一步就更新一次？时间差分（Temporal-Difference，TD）方法给出了肯定的回答。

### 用下一步的估计代替整条轨迹

增量式蒙特卡洛更新为

$$
V(S_t)\leftarrow V(S_t)+\alpha\left[G_t-V(S_t)\right].
$$

其中 $G_t$ 是真实的轨迹回报，只有走到回合结束才能知道。但回报满足递推关系

$$
G_t=R_{t+1}+\gamma G_{t+1}.
$$

如果已经对下一状态价值有一个估计 $V(S_{t+1})$，便可以用 $R_{t+1}+\gamma V(S_{t+1})$ 近似 $G_t$，得到 **TD(0)** 更新：

$$
V(S_t)\leftarrow V(S_t)+\alpha\left[R_{t+1}+\gamma V(S_{t+1})-V(S_t)\right].
$$

其中，$R_{t+1}+\gamma V(S_{t+1})$ 称为 **TD 目标（TD target）**，它与当前估计 $V(S_t)$ 之差称为 **TD 误差（TD error）**：

$$
\delta_t=R_{t+1}+\gamma V(S_{t+1})-V(S_t).
$$

这样，每执行一步并观察到 $R_{t+1}$ 和 $S_{t+1}$，就能立刻更新。与蒙特卡洛相比，TD 估计用当前的估计值来更新另一个估计值，这称为**自举（bootstrapping）**：它通常能以更低的方差、更快地利用在线数据，但目标本身也带着估计误差，因此每一步的目标并不是真实回报的无偏估计。对非终止状态的下一个状态继续自举，对终止状态则不再加上未来价值。

### 从 SARSA 到 Q-learning

把上面的 $V$ 换成动作价值 $Q$，就需要决定更新时使用哪个“下一动作”。有两种经典选择。

第一种是使用行为策略实际执行的下一动作 $A_{t+1}$：

$$
Q(S_t,A_t)\leftarrow Q(S_t,A_t)+\alpha\left[R_{t+1}+\gamma Q(S_{t+1},A_{t+1})-Q(S_t,A_t)\right].
$$

更新依赖五元组 $(S_t,A_t,R_{t+1},S_{t+1},A_{t+1})$，因此称为 **SARSA**。它学习的是当前行为策略对应的动作价值，属于**同策略（on-policy）**方法。

第二种不关心下一步实际采取什么动作，而是直接使用下一状态所有动作中最大的 $Q$ 值：

$$
Q(S_t,A_t)\leftarrow Q(S_t,A_t)+\alpha\left[R_{t+1}+\gamma\max_{a'}Q(S_{t+1},a')-Q(S_t,A_t)\right].
$$

这就是 **Q-learning**。它只需要四元组 $(S_t,A_t,R_{t+1},S_{t+1})$，不需要事先知道 $A_{t+1}$。由于目标中的 $\max$ 对应贪心目标策略，而行为策略仍可以带探索，所以 Q-learning 属于**异策略（off-policy）**方法。

## Q-learning

Q-learning 是表格型强化学习中最经典的无模型控制算法之一，由 Watkins 在 1989 年提出。它不要求知道环境的转移概率，而是通过不断试错，把“在状态 $s$ 采取动作 $a$ 有多好”的估计逐步写入 Q 表。

### 从最优动作价值出发

对于有限马尔可夫决策过程，最优动作价值函数 $Q^*(s,a)$ 满足贝尔曼最优方程：

$$
Q^*(s,a)=\mathbb{E}\left[R_{t+1}+\gamma\max_{a'}Q^*(S_{t+1},a')\mid S_t=s,A_t=a\right].
$$

这个式子说明：$Q^*(s,a)$ 等于一步奖励，加上下一状态所能达到的最大最优动作价值的折扣。Q-learning 用当前的 Q 表来近似右边：奖励 $R_{t+1}$ 已经观测到，下一状态的价值则用当前估计的最大 $Q$ 值代替。随着状态—动作对不断被访问，这个自举目标会把 Q 值一步步推向 $Q^*$。

### 更新公式

Q-learning 的核心更新式为

$$
Q(S_t,A_t)\leftarrow Q(S_t,A_t)+\alpha\left[\underbrace{R_{t+1}+\gamma\max_{a'}Q(S_{t+1},a')}_{\text{TD 目标}}-Q(S_t,A_t)\right].
$$

可以分三步理解一次更新：

1. **计算 TD 目标**：$R_{t+1}+\gamma\max_{a^{\prime}}Q(S_{t+1},a^{\prime})$；
2. **计算 TD 误差**：用 TD 目标减去当前的 $Q(S_t,A_t)$；
3. **沿 TD 误差方向修正**：按学习率 $\alpha$ 把当前 Q 值向目标移动一小步。

若 $S_{t+1}$ 是终止状态，就没有后续回报，TD 目标退化为当前奖励 $R_{t+1}$。另外，目标中的 $\max$ 使用的是**当前估计**，并不是精确的 $Q^*$，因此每次更新都带有一点“自举”的近似；当 $Q$ 值存在噪声时，取最大还可能带来一定的乐观偏差。Q-learning 并不要求目标一步到位，而是依靠反复采样让估计逐渐稳定。

### 为什么是异策略

Q-learning 的目标策略是贪心的：

$$
\pi_{\text{target}}(s)=\arg\max_a Q(s,a).
$$

但采样时的行为策略通常带 $\varepsilon$-贪心探索，二者不必相同。更新 Q 值时只用了 $(S_t,A_t,R_{t+1},S_{t+1})$，不需要下一步实际选择的动作；无论数据由哪个行为策略产生，更新都在向当前 Q 表所对应的贪心目标靠近。这就是“异策略”的含义，也解释了为什么 Q-learning 可以使用其他策略产生的数据，甚至在离线数据上反复更新。

需要强调两点：

- **异策略不等于不需要探索。** 在表格型 Q-learning 中，每个状态—动作对都需要被充分访问，才能保证它的 Q 值被正确估计。如果某个动作从未尝试过，它对应的 Q 值就得不到可靠更新。行为策略仍要保留足够的探索，$\varepsilon$ 不宜过早衰减到 0。
- **异策略也不等于必须离线学习。** 最常见的做法仍是在线交互：一边用 $\varepsilon$-贪心策略采样，一边立刻更新 Q 表；只是在更新时学习的是贪心目标策略，而不是行为策略本身。

### ε-贪心探索

策略提升每次选择当前价值最大的动作，但训练初期 Q 表并不可靠，如果只选择当前最大值，某些动作可能因为初始值较低或尚未被尝试，就永远没有机会被选中。因此需要在“利用已知好动作”和“尝试未知动作”之间折中。

最常用的方法是 **$\varepsilon$-贪心（epsilon-greedy）策略**：

- 以 $\varepsilon$ 的概率从所有可选动作中均匀随机选择一个动作；
- 以 $1-\varepsilon$ 的概率选择当前 Q 值最大的动作 $\arg\max_a Q(s,a)$。

训练初期通常让 $\varepsilon$ 接近 1，鼓励更多探索；随着 Q 值逐渐可靠，再让它衰减到较小的 $\varepsilon_{\min}$，把更多机会用于利用。代码里可以写成 `epsilon = max(epsilon_min, epsilon * epsilon_decay)`，一般放在每个回合结束后执行。衰减过快会使智能体过早锁定局部较优的策略，探索不足时甚至可能永远学不到真正的最优解。

### 算法流程

以最常见的表格型在线 Q-learning 为例，训练过程如下：

1. 初始化 Q 表（例如全部置为 0），并设置学习率 $\alpha$、折扣因子 $\gamma$ 和探索率 $\varepsilon$。
2. 在每个回合开始时观察初始状态 $S_0$。
3. 重复以下步骤，直到本回合结束：
   1. 用 $\varepsilon$-贪心策略根据当前 Q 表选择动作 $A_t$；
   2. 执行动作，观察奖励 $R_{t+1}$ 和下一状态 $S_{t+1}$；
   3. 用上面的更新公式修正 $Q(S_t,A_t)$；
   4. 令 $S_t\leftarrow S_{t+1}$。
4. 每个回合结束后适当衰减 $\varepsilon$；训练结束后，输出贪心策略 $\pi(s)=\arg\max_a Q(s,a)$。

下面的代码片段对应上述流程，使用 Gymnasium 的环境接口：

~~~python
# 代码片段 2：表格型 Q-learning（Gymnasium 接口）
def take_action(state):
    """epsilon-greedy 策略"""
    if random.uniform(0, 1) < epsilon:
        return env.action_space.sample()
    return int(np.argmax(Q_table[state]))


for episode in range(num_episodes):
    state, _ = env.reset()
    terminated = False
    truncated = False

    while not (terminated or truncated):
        action = take_action(state)
        next_state, reward, terminated, truncated, _ = env.step(action)

        # 只有真正到达终止状态才不再自举；因时间限制截断时仍可自举
        if terminated:
            td_target = reward
        else:
            td_target = reward + gamma * np.max(Q_table[next_state])

        td_error = td_target - Q_table[state, action]
        Q_table[state, action] += alpha * td_error
        state = next_state

    # 按回合衰减探索率
    epsilon = max(epsilon_min, epsilon * epsilon_decay)

# 训练完成后，用贪心策略行动
policy = np.argmax(Q_table, axis=1)
~~~

### 与 SARSA 的区别

Q-learning 与 SARSA 的更新只差一个“下一动作怎么来”，却会导致不同的行为倾向。下面的表格做了简单对比：

| 对比项 | SARSA | Q-learning |
| --- | --- | --- |
| 策略类型 | 同策略（on-policy） | 异策略（off-policy） |
| 更新使用的信息 | 实际执行的下一动作 $A_{t+1}$ | 下一状态的最大 Q 值 |
| 学习目标 | 当前行为策略的价值 | 贪心目标策略的最优价值 |
| 风险倾向 | 把探索带来的风险计入估计，通常更保守 | 直接朝最优目标学习，通常更激进 |

用一个经典例子——**悬崖行走（Cliff Walking）**——可以直观理解这种差别。智能体在网格中从起点走到终点，掉进悬崖会得到很大惩罚。Q-learning 在更新时直接看下一状态的最大 Q 值，相当于假设之后都会选择最优动作，因此学到的路径会尽量短，可能贴着悬崖边缘。SARSA 在更新时使用行为策略实际选择的下一动作；当 $\varepsilon$-贪心探索可能把智能体带入悬崖时，这种风险会被计入 Q 值，因此学到的路径通常离悬崖更远。

所以，说 Q-learning“更激进”并非贬义：如果环境可以安全试错、或者我们只想学习最优策略，这种特性正是想要的；如果在线试错的代价很高，更保守的 SARSA 可能更合适。

### 收敛条件与适用边界

表格型 Q-learning 能学到最优动作价值，但并不是“只要更新就会自动收敛”。通常需要满足这些条件：

- **环境是有限的马尔可夫决策过程**，状态和动作数量有限，Q 表能够为每个状态—动作对保存一个值。
- **每个状态—动作对都被反复访问**。这要求行为策略保持足够的探索；如果某些动作从未被尝试，就不能指望 Q-learning 推断出它们的价值。
- **学习率满足适当的衰减条件**，例如随机逼近中常见的 $\sum_t\alpha_t=\infty$ 且 $\sum_t\alpha_t^2<\infty$。实际训练中也常用常数学习率，以便在非平稳或持续性任务中追踪变化，但这时不能直接套用严格收敛结论。

此外，Q-learning 的目标包含 $\max$ 与自举，当用函数逼近（例如神经网络）替代 Q 表时，训练稳定性和收敛性都需要额外分析。深度 Q 网络（DQN）正是针对这类问题引入经验回放和目标网络等技术；不过其基础更新思想，仍然来自这里的 Q-learning。

## 小结

- **蒙特卡洛**用完整回合的真实回报 $G_t$ 作目标，无偏但需要等回合结束，方差通常较大。
- **时间差分**用一步奖励加下一状态估计作目标，可以每一步在线更新，以一定偏差换取更低方差和更快学习。
- **SARSA** 与 **Q-learning** 都是 TD 控制方法。前者用实际执行的下一动作更新，属于同策略方法；后者用下一状态的最大 Q 值更新，属于异策略方法。
- Q-learning 的目标是学习最优动作价值 $Q^*$，再据此输出贪心策略。充分探索、合理设置学习率与探索率，是它稳定学习的关键。
