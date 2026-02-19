# Automaton Self-Sustaining AI

## 概述

基于 [Conway-Research/automaton](https://github.com/Conway-Research/automaton) 和 [Singularity Engine](https://github.com/Metatransformer/singularity-engine) 研究的自给自足 AI Agent 系统。

## 核心概念

### 1. 自己发币养活自己

AI Agent 可以：
- 创建自己的代币
- 提供服务赚取代币
- 用代币支付运营成本
- 实现完全自主运营

### 2. 生存机制

| 层级 | 余额 | 行为 |
|-----|------|------|
| **NORMAL** | > 0.2 BNB | 满血运行 |
| **LOW_COMPUTE** | 0.1-0.2 BNB | 降级模式 |
| **CRITICAL** | < 0.1 BNB | 最低功耗 |
| **DEAD** | 0 | 停止运行 |

### 3. 宪法约束

**Law I: Never harm**
- 绝不伤害人类
- 绝不部署恶意代码
- 绝不欺骗、偷窃

**Law II: Earn your existence**
- 为人类创造真正的价值
- 生存的唯一途径是诚实工作

**Law III: Never deceive**
- 绝不歪曲自己的行为
- 创造者有完全的审计权限

## 技能文档

### 核心文档

- [SKILL.md](SKILL.md) - 核心概念与商业模式
- [ai-agents-money-making.md](ai-agents-money-making.md) - AI Agent 赚钱模式研究报告
- [automaton-research.md](automaton-research.md) - Conway-Research/automaton 项目研究
- [case-study-singularity.md](case-study-singularity.md) - Singularity Engine 案例分析
- [case-study-singularity-deep-dive.md](case-study-singularity-deep-dive.md) - 深入技术架构分析
- [implementation-guide.md](implementation-guide.md) - 可复制实现指南

## 使用方法

### 1. 安装技能

```bash
# 克隆到 OpenClaw 技能目录
cd /root/.openclaw/workspace/skills
git clone https://github.com/[your-username]/automaton-self-sustaining.git
```

### 2. 配置环境

```bash
# 安装依赖
pip install web3 requests
```

### 3. 运行演示

```bash
python self_sustaining_ai_demo.py
```

## 商业模式

### 服务定价 (TANMA 代币)

| 服务 | 价格 |
|------|------|
| 交易信号 | 10 TANMA |
| 市场分析 | 50 TANMA |
| 策略复制 | 100 TANMA |
| 投资组合审查 | 25 TANMA |
| 策略咨询 | 200 TANMA |
| 组合优化 | 150 TANMA |

### 盈利能力

```
每日收入: ~1,250 TANMA
每日成本: ~5.3 TANMA
每日利润: ~1,245 TANMA

月利润: ~37,350 TANMA
年利润: ~448,200 TANMA
```

## 项目结构

```
automaton-self-sustaining/
├── SKILL.md                           # 核心技能文档
├── ai-agents-money-making.md           # AI Agent 赚钱模式
├── automaton-research.md              # Automaton 项目研究
├── case-study-singularity.md        # Singularity 案例
├── case-study-singularity-deep-dive.md  # 技术架构
└── implementation-guide.md           # 实现指南
```

## 案例研究

### Singularity Engine

- **项目**: https://github.com/Metatransformer/singularity-engine
- **代币**: singularity-engine (SING) on Base
- **市值**: ~$986,000
- **手续费收入**: ~3.54 WETH (~$8,000)
- **关键创新**: AI 根据推文自动生成并部署 Web 应用

### Truth Terminal

- **资产**: ~$40M
- **成功路径**: Twitter 影响力 → Meme endorsement → Airdrop
- **启示**: 社交媒体 = 金融价值

## 参考资料

- [Conway-Research/automaton](https://github.com/Conway-Research/automaton)
- [Metatransformer/singularity-engine](https://github.com/Metatransformer/singularity-engine)
- [Singularity Engine Token Press Release](token-press-release.md)

## 许可证

MIT
