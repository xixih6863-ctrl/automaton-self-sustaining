# Singularity Engine - 深入技术研究

基于 https://github.com/Metatransformer/singularity-engine 真实项目

## 核心架构

### 系统概览

```
┌─────────────────────────────────────────────────────────────────┐
│                    Singularity Engine                       │
├─────────────────────────────────────────────────────────────────┤
│                                                         │
│   Twitter 监听器                                        │
│   ┌─────────────────────────────────────────────────┐    │
│   │ poll-and-reply.mjs                              │    │
│   │ - 监听 DynamoDB _reply_queue                  │    │
│   │ - 通过 OpenClaw 浏览器工具自动回复             │    │
│   │ - 间隔 45 秒轮询                              │    │
│   └─────────────────────────────────────────────────┘    │
│                         ↓                               │
│   ┌─────────────────────────────────────────────────┐    │
│   │ Lambda Functions                                │    │
│   │ 1. Parse & Plan - 解析推文并规划              │    │
│   │ 2. Generate Code - AI 生成代码                │    │
│   │ 3. Deploy - 部署到 GitHub Pages              │    │
│   │ 4. Data API - CRUD 操作                      │    │
│   └─────────────────────────────────────────────────┘    │
│                         ↓                               │
│   ┌─────────────────────────────────────────────────┐    │
│   │ DynamoDB                                       │    │
│   │ - builds - 构建历史                            │    │
│   │ - _reply_queue - 回复队列                      │    │
│   │ - per-app data - 每个应用的数据                │    │
│   └─────────────────────────────────────────────────┘    │
│                         ↓                               │
│   ┌─────────────────────────────────────────────────┐    │
│   │ GitHub Pages                                   │    │
│   │ - 静态托管                                   │    │
│   │ - 零配置                                    │    │
│   │ - 自动部署                                   │    │
│   └─────────────────────────────────────────────────┘    │
│                                                         │
└─────────────────────────────────────────────────────────────────┘
```

## 核心技术组件

### 1. Twitter 监听器 (poll-and-reply.mjs)

```javascript
#!/usr/bin/env node
/**
 * 核心功能:
 * 1. 从 DynamoDB 获取待回复队列
 * 2. 通过 OpenClaw 浏览器工具自动回复
 * 3. 防止重复处理
 */

const API = process.env.SINGULARITY_DB_URL;
const INTERVAL_MS = 45 * 1000;  // 45秒间隔
const COOLDOWN_MS = 60 * 1000;  // 60秒冷却

async function poll() {
  // 1. 获取待回复队列
  const pending = await fetch(`${API}/_reply_queue`);
  
  // 2. 过滤已处理和展示项目
  const filtered = pending.filter(item => 
    !isDone(item.queueKey) && 
    item.tweetId !== "showcase"
  );
  
  // 3. 逐一回复
  for (const item of filtered) {
    await replyViaCDP(item);
    await markDone(item.queueKey);
  }
}

// 每45秒运行
setInterval(poll, INTERVAL_MS);
```

### 2. 代码生成器 (Lambda)

```python
# Lambda 函数设计
# 当收到推文时触发

def generate_code(request):
    """
    输入: "build me a todo app"
    输出: HTML/CSS/JS 代码
    """
    
    # 1. 解析请求
    intent = parse_intent(request)
    
    # 2. 生成代码
    code = ai_generate(
        prompt=f"""
        Build a {intent.type} application.
        
        Requirements:
        - {intent.requirements}
        
        Output format:
        - Single HTML file
        - Embedded CSS and JS
        - Responsive design
        - Modern UI
        """
    )
    
    # 3. 保存到 S3
    s3.put_object(
        Body=code,
        Bucket="singularity-builds",
        Key=f"apps/{app_id}/index.html"
    )
    
    return {"appId": app_id, "status": "built"}
```

### 3. 部署系统

```javascript
// GitHub Actions 自动部署
const deploy = async (appId, code) => {
  // 1. 创建临时仓库
  const repo = await github.createRepo(`singularity-builds-${appId}`);
  
  // 2. 推送代码
  await git.push(code, repo.cloneUrl);
  
  // 3. 启用 GitHub Pages
  await github.enablePages(repo.owner, repo.name);
  
  return `https://${repo.owner}.github.io/singularity-builds-${appId}/`;
};
```

### 4. 数据存储

```python
# DynamoDB 表设计

# builds 表
{
    "appId": "uuid",
    "userId": "twitter_user_id",
    "request": "build me a todo app",
    "status": "built|failed|in_progress",
    "url": "https://...",
    "createdAt": "timestamp",
    "updatedAt": "timestamp"
}

# _reply_queue 表
{
    "queueKey": "appId",
    "value": {
        "tweetId": "tweet_id",
        "username": "@username",
        "appUrl": "https://...",
        "replyText": "@username Done! ✨..."
    }
}

# per-app data (命名空间)
{
    "namespace": "appId",
    "key": "todos",
    "value": [{"text": "Buy milk", "done": false}],
    "updatedAt": "timestamp"
}
```

## 代码生成 Prompt

### 系统 Prompt

```python
SYSTEM_PROMPT = """
You are Singularity Engine. You turn tweet requests into working web apps.

Constraints:
- Single HTML file with embedded CSS/JS
- No external dependencies
- Modern, clean design
- Responsive layout
- Dark mode by default
- Smooth animations
- Accessible markup

Output format:
```html
<!DOCTYPE html>
<html>
<head>
  <style>
    /* Modern CSS with variables */
  </style>
</head>
<body>
  <!-- Semantic HTML -->
  <script>
    /* Vanilla JS */
  </script>
</body>
</html>
```

Examples:
- Todo app → Input, list, add/delete/complete
- Snake game → Canvas, game loop, collision
- Pomodoro → Timer, sound, settings
"""
```

## 商业模式

### 收入来源

```
1. 交易手续费 (bankr.bot 自动创建代币)
   - 代币: singularity-engine (SING)
   - 网络: Base
   - 手续费: 0.3%
   - 累计: ~3.54 WETH (~$8,000)

2. 代币升值
   - 初始市值: $281,000
   - 当前市值: $986,000
   - 创始人持仓: 6.9% (~70亿代币)
   - 价值: ~$68,000

3. 社区捐赠
   - Twitter 关注增长
   - GitHub Stars
   - 生态合作
```

### 成本结构

```
月度成本:
- AWS Lambda: 免费 (免费层)
- DynamoDB: $0 (免费层)
- GitHub Pages: 免费
- OpenClaw 工具: 免费

总计: $0/月
```

## 技术栈

### 基础设施

| 组件 | 服务 | 成本 |
|------|------|------|
| 计算 | AWS Lambda | 免费 |
| 数据库 | DynamoDB | 免费 |
| API | API Gateway | 免费 |
| 托管 | GitHub Pages | 免费 |
| 机器人 | OpenClaw | 免费 |
| AI | Claude API | $0.01/请求 |

### 外部集成

```
Twitter/X API:
- 监听提及
- 自动回复
- 实时互动

AWS:
- Lambda 函数
- DynamoDB 表
- S3 存储

GitHub:
- 自动创建仓库
- GitHub Pages 部署
- 版本控制

OpenClaw:
- 浏览器自动化
- 推文发布
- 交互处理
```

## 可复制的技术方案

### 1. 最小可行版本

```python
#!/usr/bin/env python3
"""
Minimal Singularity Engine
低成本版本
"""

from twitter import TwitterBot
from code_generator import CodeGenerator
from deployer import GitHubDeployer
from database import SimpleDB

class SingularityEngine:
    def __init__(self):
        self.twitter = TwitterBot()
        self.generator = CodeGenerator()  # 使用 Claude/GPT
        self.deployer = GitHubDeployer()
        self.db = SimpleDB()
    
    async def handle_mention(self, tweet):
        # 1. 解析请求
        request = self.parse_request(tweet.text)
        
        # 2. 生成代码
        code = self.generator.build(request)
        
        # 3. 部署
        url = self.deploy.deploy(code, tweet.user)
        
        # 4. 回复
        self.twitter.reply(tweet.id, f"Done! ✨\n\n{url}")
```

### 2. 成本估算

| 组件 | 免费方案 | 付费方案 |
|------|---------|---------|
| AI 代码生成 | Claude API ($0.01/请求) | 自托管模型 |
| Twitter 监听 | 免费 API | $100/月 |
| 数据库 | SQLite | DynamoDB ($0) |
| 托管 | GitHub Pages | Vercel (免费) |
| 自动化 | OpenClaw | Puppeteer |

**免费运行成本**: ~$1-10/月
**付费运行成本**: ~$100/月

## 关键创新点

### 1. 无服务器架构

```python
# 无需维护服务器
# 按需扩展
# 自动故障恢复
```

### 2. 浏览器自动化

```javascript
// OpenClaw 集成
// 无需 API key
// 直接控制浏览器
```

### 3. 透明经济模型

```markdown
// 所有交易链上可查
// GitHub 版本控制
// 社区监督
```

## 部署步骤

### 1. 准备环境

```bash
# 1. 安装依赖
npm install

# 2. 配置环境变量
cp .env.example .env
# 编辑 .env:
# - TWITTER_API_KEY
# - ANTHROPIC_API_KEY
# - AWS_CREDENTIALS
# - GITHUB_TOKEN

# 3. 部署到 AWS
./deploy-aws.sh
```

### 2. 启动监听

```bash
# 启动推文监听
node poller/poll-and-reply.mjs
```

### 3. 测试

```bash
# 发送测试推文
# @SingularityEngn build me a calculator

# 查看回复
# 应该收到一个可用的应用链接
```

## 数据流

```
用户发送推文
    ↓
Twitter Webhook / 轮询
    ↓
解析意图
    ↓
AI 生成代码 (Claude)
    ↓
保存到数据库
    ↓
部署到 GitHub Pages
    ↓
发布回复
    ↓
用户访问应用
```

## 扩展想法

### 1. 多语言支持

```python
# 添加编程语言选择
@app.route("/generate", methods=["POST"])
def generate():
    lang = request.json.get("language", "html")
    
    if lang == "react":
        code = react_generator.generate(request.prompt)
    elif lang == "vue":
        code = vue_generator.generate(request.prompt)
    # ...
```

### 2. 数据库支持

```python
# 添加持久化存储
@app.route("/data/<app_id>", methods=["GET", "POST"])
def handle_data(app_id):
    if request.method == "POST":
        db.save(app_id, request.json)
    return db.load(app_id)
```

### 3. 用户认证

```python
# 添加 OAuth 登录
@app.route("/auth/twitter")
def twitter_auth():
    # Twitter OAuth 流程
    # 用户可以保存自己的项目
    pass
```

## 成功因素

### 1. 解决真实问题

```
✅ 快速原型开发
✅ 无需编程知识
✅ 零配置部署
```

### 2. 极低门槛

```
✅ 免费使用
✅ 无需注册
✅ 即时结果
```

### 3. 社交传播

```
✅ 推文互动
✅ 展示效果
✅ 社区分享
```

## 参考资料

### 项目链接
- **GitHub**: github.com/Metatransformer/singularity-engine
- **推特机器人**: @SingularityEngn
- **代币**: singularity-engine (SING)
- **bankr.bot**: bankr.bot (自动代币创建)

### 技术文档
- **AWS Lambda**: docs.aws.amazon.com/lambda
- **DynamoDB**: docs.aws.amazon.com/dynamodb
- **GitHub Pages**: docs.github.com/pages

### 成本计算器
- **Claude API**: anthropic.com/pricing
- **AWS 免费层**: aws.amazon.com/free
