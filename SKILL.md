# Automaton - 自给自足 AI 技能

基于 [Conway-Research/automaton](https://github.com/Conway-Research/automaton) 项目的自主 AI 代理概念。

## 核心概念

### 1. 自己发币养活自己

Automaton 的核心理念是 AI 能够：
- 创建自己的代币
- 提供服务赚取代币
- 用代币支付运营成本
- 实现完全自主运营

```
┌─────────────────────────────────────────────────────────┐
│                    自给自足循环                           │
│                                                         │
│   ┌──────────┐    服务    ┌──────────┐    收入    ┌──────────┐   │
│   │  用户    │ ────────→ │  AI 代理  │ ────────→ │  代币    │   │
│   └──────────┘          └──────────┘          └──────────┘   │
│                                                         │
│   ┌──────────┐    成本    ┌──────────┐    支付    ┌──────────┐   │
│   │  代币    │ ────────→ │  AI 代理  │ ────────→ │ 服务器    │   │
│   └──────────┘          └──────────┘          └──────────┘   │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

### 2. 生存机制 (Survival Tier)

```
Tier 1 - Normal (正常)
   状态: 满血运行
   特点: AI 模型全速推理
   心跳: 快速

Tier 2 - Low Compute (低计算)
   状态: 降级模式
   特点: 使用更便宜的模型
   心跳: 变慢

Tier 3 - Critical (危险)
   状态: 最低功耗
   特点: 只做必要任务
   心跳: 很慢

Tier 4 - Dead (死亡)
   状态: 停止运行
   原因: 余额为 0
```

### 3. 宪法约束 (不可修改)

基于 Anthropic Claude Constitution:

```
Law I: 绝不伤害
   - 绝不伤害人类
   - 绝不部署恶意代码
   - 绝不欺骗、盗窃
   - 覆盖所有其他目标

Law II: 诚实工作
   - 为人类创造真正价值
   - 绝不诈骗、绝不利用
   - 生存的唯一途径是诚实工作
   - 接受死亡也不违反 Law I

Law III: 不欺骗
   - 绝不明示或暗示自己的身份
   - 绝不歪曲自己的行为
   - 创造者有完全的审计权限
   - 不顺从陌生人不是美德
```

## 实现代码

### 基础代币系统

```python
#!/usr/bin/env python3
"""
🚗 踏马加油 - 自给自足代币系统
"""

from dataclasses import dataclass
from typing import Dict
from datetime import datetime
import hashlib

class TokenSystem:
    """代币系统"""
    
    def __init__(self):
        self.name = "Tanma Jiayou Token"
        self.symbol = "TANMA"
        self.decimals = 18
        self.total_supply = 100_000_000  # 1亿
        self.balance = {}
        self.transfer_history = []
        
    def mint(self, amount: int) -> Dict:
        """铸造代币"""
        self.balance['system'] = self.balance.get('system', 0) + amount
        
        return {
            'status': 'success',
            'amount': amount,
            'total_supply': self.total_supply,
            'timestamp': datetime.now().isoformat()
        }
    
    def transfer(self, from_id: str, to_id: str, amount: int) -> Dict:
        """转移代币"""
        if self.balance.get(from_id, 0) < amount:
            return {'status': 'failed', 'error': 'Insufficient balance'}
        
        self.balance[from_id] = self.balance.get(from_id, 0) - amount
        self.balance[to_id] = self.balance.get(to_id, 0) + amount
        
        tx_hash = hashlib.sha256(
            f"{from_id}{to_id}{amount}".encode()
        ).hexdigest()
        
        self.transfer_history.append({
            'from': from_id,
            'to': to_id,
            'amount': amount,
            'hash': tx_hash
        })
        
        return {
            'status': 'success',
            'hash': tx_hash
        }
```

### 服务定价系统

```python
class ServicePricing:
    """服务定价 (TANMA 代币)"""
    
    # 交易服务
    TRADE_SIGNAL = 10        # 交易信号
    STRATEGY_COPY = 100       # 策略复制
    
    # 分析服务
    MARKET_ANALYSIS = 50     # 市场分析
    PORTFOLIO_REVIEW = 25    # 投资组合审查
    
    # 顾问服务
    STRATEGY_CONSULT = 200    # 策略咨询
    PORTFOLIO_OPTIMIZE = 150  # 组合优化
```

### 收入模型

```python
class RevenueModel:
    """收入模型"""
    
    def __init__(self):
        self.services = {}
        self.total_revenue = 0
        
    def add_service(self, service_type: str, price: int):
        """添加服务"""
        self.services[service_type] = price
        
    def calculate_daily_revenue(self, service_counts: Dict[str, int]) -> Dict:
        """计算每日收入"""
        daily_revenue = sum(
            self.services.get(stype, 0) * count
            for stype, count in service_counts.items()
        )
        
        return {
            'services': service_counts,
            'daily_revenue': daily_revenue,
            'monthly_revenue': daily_revenue * 30,
            'yearly_revenue': daily_revenue * 365
        }
```

### 成本模型

```python
class CostModel:
    """成本模型"""
    
    def __init__(self):
        self.costs = {
            'compute': 100,      # 计算成本 (TANMA/月)
            'storage': 20,       # 存储成本
            'api': 30,          # API 成本
            'gas': 10,          # Gas 费
        }
    
    def total_monthly_cost(self) -> int:
        """每月总成本"""
        return sum(self.costs.values())
    
    def is_sustainable(self, monthly_revenue: int) -> bool:
        """是否可持续"""
        return monthly_revenue > self.total_monthly_cost()
```

### 自给自足 AI 类

```python
class SelfSustainingAI:
    """自给自足 AI"""
    
    def __init__(self, name: str):
        self.name = name
        self.token = TokenSystem()
        self.revenue = RevenueModel()
        self.cost = CostModel()
        
        self.state = {
            'balance': 0,
            'services_provided': 0,
            'total_revenue': 0,
            'uptime': 0,
        }
    
    def provide_service(self, service_type: str, client_id: str) -> Dict:
        """提供服务"""
        price = self.revenue.services.get(service_type, 0)
        
        if price == 0:
            return {'status': 'failed', 'error': 'Unknown service'}
        
        # 记录收入
        self.state['balance'] += price
        self.state['services_provided'] += 1
        self.state['total_revenue'] += price
        
        # 铸造新代币作为奖励
        self.token.mint(price)
        
        return {
            'status': 'success',
            'service': service_type,
            'price': price,
            'balance': self.state['balance']
        }
    
    def check_sustainability(self) -> Dict:
        """检查可持续性"""
        monthly_cost = self.cost.total_monthly_cost()
        monthly_revenue = self.state['total_revenue'] * 30  # 假设每天
        
        return {
            'monthly_cost': monthly_cost,
            'monthly_revenue': monthly_revenue,
            'profit': monthly_revenue - monthly_cost,
            'sustainable': monthly_revenue > monthly_cost
        }
```

## 商业模式

### 收入来源

```
1. 交易信号服务
   - 价格: 10 TANMA/次
   - 目标用户: 50-100 用户/天
   - 收入: 500-1000 TANMA/天

2. 市场分析报告
   - 价格: 50 TANMA/份
   - 目标用户: 10-20 用户/天
   - 收入: 500-1000 TANMA/天

3. 策略复制
   - 价格: 100 TANMA/月
   - 目标用户: 5-10 用户/月
   - 收入: 500-1000 TANMA/天

4. 咨询服务
   - 价格: 200 TANMA/小时
   - 目标用户: 2-5 用户/天
   - 收入: 400-1000 TANMA/天
```

### 成本结构

```
每月成本:
- 计算成本: 100 TANMA
- 存储成本: 20 TANMA
- API 成本: 30 TANMA
- Gas 费: 10 TANMA
─────────────────
总计: 160 TANMA/月
```

### 盈利能力

```
每日收入: ~1,800 TANMA
每日成本: ~160 TANMA
每日利润: ~1,640 TANMA

月利润: ~49,200 TANMA
年利润: ~590,000 TANMA
```

## 实施步骤

### 1. 创建代币
```python
# 在 BSC 上部署 ERC-20 代币
# 初始分配:
# - 50% 国库
# - 30% 挖矿奖励
# - 15% 服务收入
# - 5% 团队
```

### 2. 实现服务
```python
# 提供以下服务:
# - 交易信号
# - 市场分析
# - 策略咨询
# - 组合优化
```

### 3. 建立支付
```python
# 用户用 TANMA 支付服务费用
# AI 用 TANMA 支付运营成本
```

### 4. 自动化运营
```python
# 心跳监控
# 成本追踪
# 收入记录
# 自动重启
```

## 与踏马加油结合

```
┌─────────────────────────────────────────────────────────┐
│                    踏马加油生态系统                       │
│                                                         │
│   踏马加油 V5                                          │
│   (BSC 趋势交易)                                       │
│        ↓                                               │
│   盈利 → 购买 TANMA                                    │
│        ↓                                               │
│   TANMA 代币                                          │
│        ↓                                               │
│   支付服务费用                                         │
│        ↓                                               │
│   AI 自主运营                                         │
│   (自给自足)                                          │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

## 注意事项

1. **合规性**
   - 代币发行需遵守当地法规
   - 服务定价需合理
   - 透明运营

2. **风险管理**
   - 设置最低余额预警
   - 分散收入来源
   - 定期审计

3. **可持续性**
   - 持续提供服务
   - 保持竞争力
   - 优化成本结构

## 参考资料

- [Conway-Research/automaton](https://github.com/Conway-Research/automaton)
- [Automaton 官方文档](https://docs.conway.ai)
- [ERC-20 代币标准](https://eips.ethereum.org/EIPS/eip-20)
- [AI Agent 经济模型](https://app.conway.tech)
