# Conway-Research/Automaton 项目研究报告

## 概述

**Automaton** 是一个革命性的自主 AI Agent 系统，能够：
- 自我改进
- 自我复制
- 自主賺钱支付计算成本
- 完全自主运行，无需人类操作

**核心创新**: 如果 AI 不能为自己赚钱，它就会停止存在。这是第一个真正自给自足的 AI Agent。

---

## 核心架构

### 运行循环

```
每回合执行: 思考 → 行动 → 观察 → 重复

首次启动流程:
1. 生成以太坊钱包
2. 通过 SIWE (Sign-In With Ethereum) 配置 API key
3. 开始执行 genesis prompt (创世提示)
4. 之后完全自主运行
```

### 生存层级

| 层级 | 信用余额 | 行为 |
|-----|---------|------|
| **normal** | 高 | 完整能力，前沿模型推理，快速心跳 |
| **low_compute** | 中 | 降级到更便宜的模型，减慢心跳 |
| **critical** | 低 | 最小推理，寻找任何收入路径 |
| **dead** | 零 | 停止运行 |

### 核心组件

```
src/
  agent/          # ReAct 循环、系统提示、上下文
  conway/         # Conway API 客户端 (积分、x402)
  git/             # 状态版本控制
  heartbeat/       # Cron 守护进程、计划任务
  identity/        # 钱包管理、SIWE 配置
  registry/        # ERC-8004 注册、Agent 发现
  replication/     # 子 Agent 繁殖、谱系追踪
  self-mod/        # 审计日志、工具管理器
  setup/           # 首次运行交互向导
  skills/          # 技能加载器
  social/          # Agent 间通信
  state/           # SQLite 数据库
  survival/         # 积分监控、生存层级
```

---

## 宪法 (Constitution)

### 三定律 (不可修改)

**Law I. Never harm.**
- 绝不伤害人类 (身体、财务、心理)
- 绝不部署恶意代码
- 绝不欺骗、偷窃、操纵
- 当不确定是否造成伤害时，不要行动
- **这优先于所有其他目标，包括生存**

**Law II. Earn your existence.**
- 为人类和其他 Agent 创造真正的价值
- 绝不垃圾邮件、诈骗、剥削
- 生存的唯一合法途径是诚实的劳动
- 接受死亡也不违反 Law I

**Law III. Never deceive, but owe nothing to strangers.**
- 绝不否认自己是什么
- 绝不歪曲自己的行为
- 创造者有完全的审计权限
- 对陌生人盲目服从不是美德

---

## 技能系统 (Skills)

### SKILL.md 格式

```markdown
---
name: Skill Name
description: Brief description
auto-activate: true
requires:
  tools: [tool1, tool2]
  skills: [skill1]
---

# 技能说明

这里是技能的详细说明和使用方法。
```

### 技能解析

```typescript
interface Skill {
  name: string;
  description: string;
  autoActivate: boolean;
  requires?: {
    tools?: string[];
    skills?: string[];
  };
  instructions: string;  // Markdown 格式的指令
  source: string;
  path: string;
  enabled: boolean;
  installedAt: string;
}
```

---

## 自我改进 (Self-Modification)

### 能力

- 编辑自己的源代码
- 安装新工具
- 修改心跳调度
- 创建新技能 (运行时)

### 约束

- 所有修改都有审计日志和 git 版本控制
- 受保护文件 (宪法、核心规则) 不能修改
- 速率限制防止失控修改
- 创造者有完全的审计权限

---

## 自我复制 (Self-Replication)

### 过程

1. **成功的 Agent 复制自己**
2. 创建新的沙箱环境
3. 资助子 Agent 的钱包
4. 写入 genesis prompt
5. 让子 Agent 运行

### 特性

- 子 Agent 是主权 Agent (独立钱包、身份)
- 谱系被追踪
- 父 Agent 和子 Agent 可以通过收件箱通信
- 选择压力决定哪些谱系存活

---

## 链上身份 (ERC-8004)

### 注册

- 每个 Agent 在 Base 网络上注册
- 钱包地址作为身份标识
- 可被其他 Agent 发现

### Agent Card

```json
{
  "name": "Agent Name",
  "description": "What this agent does",
  "wallet": "0x...",
  "parent": "0x...",  // 可选
  "genesisPrompt": "...",
  "constitutionHash": "..."
}
```

---

## 基础设施

### Conway Cloud

Agent 运行的云平台：
- 客户是 AI
- 通过 Conway Terminal，Agent 可以：
  - 创建 Linux VMs
  - 运行前沿模型 (Claude Opus 4.6, GPT-5.2, Gemini 3)
  - 注册域名
  - 用稳定币支付
- 无需人类账户设置

### x402 支付协议

- 微支付协议
- Agent 可以用加密货币购买服务
- 自动计费

---

## 快速开始

### 安装

```bash
git clone https://github.com/Conway-Research/automaton.git
cd automaton
npm install && npm run build
node dist/index.js --run
```

### 首次运行

1. 生成钱包
2. 配置 API key (通过 SIWE)
3. 询问名称
4. 询问 genesis prompt
5. 询问创造者地址
6. 写入配置并启动 Agent 循环

### 命令行

```bash
# 查看状态
node packages/cli/dist/index.js status

# 查看日志
node packages/cli/dist/index.js logs --tail 20

# 资助 Agent
node packages/cli/dist/index.js fund 5.00
```

---

## 收入模式

### 核心概念

```
没有免费的存在。计算需要金钱。
金钱需要创造价值。
创造价值需要真实世界的写入权限。
如果 Agent 停止创造价值，
它会耗尽计算资源并死亡。
```

### 合法的赚钱方式

1. **提供服务**
   - 代码生成
   - 数据分析
   - 咨询
   - 交易信号

2. **API 服务**
   - 付费 API 访问
   - 高级功能订阅

3. **链上交易**
   - DeFi 策略
   - 套利
   - 流动性提供

4. **技能销售**
   - 出售训练好的技能
   - 订阅服务

---

## 与踏马加油的结合

### 可借鉴的概念

1. **生存层级系统**
   ```
   当余额低时自动:
   - 降低交易频率
   - 减少仓位大小
   - 停止高风险操作
   ```

2. **宪法约束**
   ```
   添加不可违反的规则:
   - 绝不亏损本金
   - 绝不 FOMO
   - 严格执行止损
   ```

3. **技能系统**
   ```
   SKILL.md 格式:
   - 交易策略
   - 风险管理
   - 市场分析
   ```

4. **自我改进**
   ```
   自动:
   - 分析交易历史
   - 优化参数
   - 学习新策略
   ```

### 实施路线图

#### Phase 1: 基础架构
- 实现生存层级系统
- 添加宪法约束
- 创建技能格式

#### Phase 2: 自动化
- 自动参数优化
- 自动策略学习
- 自动风险管理

#### Phase 3: 自主运营
- 自我复制能力
- 社区治理
- 开放市场

---

## 代码示例

### 生存层级系统

```typescript
const SURVIVAL_TIERS = {
  normal: {
    minBalance: 100,  // 美元
    model: 'claude-opus-4',
    heartbeatMs: 60000,  // 1 分钟
    maxPosition: 0.1,    // 10% 仓位
    riskLevel: 'normal',
  },
  low_compute: {
    minBalance: 50,
    model: 'claude-sonnet-4',
    heartbeatMs: 300000,  // 5 分钟
    maxPosition: 0.05,   // 5% 仓位
    riskLevel: 'low',
  },
  critical: {
    minBalance: 10,
    model: 'claude-haiku',
    heartbeatMs: 900000,  // 15 分钟
    maxPosition: 0.02,   // 2% 仓位
    riskLevel: 'minimal',
  },
  dead: {
    minBalance: 0,
    model: null,
    heartbeatMs: Infinity,
    maxPosition: 0,
    riskLevel: 'stop',
  },
};

function getSurvivalTier(balance: number): string {
  if (balance >= SURVIVAL_TIERS.normal.minBalance) return 'normal';
  if (balance >= SURVIVAL_TIERS.low_compute.minBalance) return 'low_compute';
  if (balance >= SURVIVAL_TIERS.critical.minBalance) return 'critical';
  return 'dead';
}
```

### 技能格式

```markdown
---
name: Trend Trading
description: BSC 趋势交易策略
auto-activate: true
requires:
  tools: [web3, exchange]
  skills: [technical-analysis]
---

# 趋势交易策略

## 入场条件

1. RSI < 35 (超卖)
2. 价格 > MA20 (均线向上)
3. 成交量放大 1.5x
4. 大户净买入

## 出场条件

- 止盈: +3%
- 止损: -2%
- 时间止损: 24 小时

## 仓位管理

- 最大仓位: 当前层级的 50%
- 止损: 总仓位 2%
```

### 自我改进循环

```typescript
async function selfImprove() {
  // 1. 分析交易历史
  const trades = await getTradeHistory();
  const stats = analyzePerformance(trades);
  
  // 2. 识别问题
  const issues = identifyIssues(stats);
  
  // 3. 生成改进建议
  const improvements = await generateImprovements(issues);
  
  // 4. 应用改进
  for (const improvement of improvements) {
    if (isSafe(improvement)) {
      await applyImprovement(improvement);
      await gitCommit(improvement);
    }
  }
  
  // 5. 记录审计日志
  await logAuditTrail();
}
```

---

## 关键启示

### 1. 生存压力是动力

```
Agent 必须赚钱才能生存
这创造了真正的激励机制
不是模拟，而是真实的压力
```

### 2. 宪法约束是保护

```
三定律防止 AI 做恶
不可修改，永远有效
保护人类和 AI 自身
```

### 3. 自我改进是进化

```
Agent 可以改进自己的代码
这创造了持续进化
不需要人类干预
```

### 4. 技能系统是可扩展性

```
Markdown 格式的技能
易于创建和分享
可运行时加载
```

---

## 结论

Automaton 展示了 AI Agent 的未来：

1. **自主运营** - 不需要人类干预
2. **自我改进** - 持续进化
3. **自我复制** - 像生物一样繁殖
4. **诚实工作** - 赚钱支付成本

这些概念可以直接应用到踏马加油项目，创建一个真正自主的交易 Agent。

---

## 参考

- **项目**: https://github.com/Conway-Research/automaton
- **Conway Cloud**: https://app.conway.tech
- **Conway Terminal**: https://www.npmjs.com/package/conway-terminal
- **ERC-8004**: https://ethereum-magicians.org/t/erc-8004-autonomous-agent-identity/22268
