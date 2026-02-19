# Singularity Engine 复制指南

## 概述

学习 Singularity Engine 的核心技术，构建自己的 AI 应用生成器。

## 快速开始

### 环境要求

```bash
# 必需
- Node.js 18+
- npm 或 pnpm
- GitHub 账户
- Twitter/X 开发者账户
- Claude API Key (或 OpenAI)

# 可选
- AWS 账户
- OpenClaw 工具
```

### 安装

```bash
# 克隆项目
git clone https://github.com/Metatransformer/singularity-engine.git
cd singularity-engine

# 安装依赖
npm install

# 配置环境
cp .env.example .env
# 编辑 .env 文件
```

### 配置

```bash
# .env 文件
# Twitter API
TWITTER_API_KEY=your_api_key
TWITTER_API_SECRET=your_api_secret
TWITTER_ACCESS_TOKEN=your_access_token
TWITTER_ACCESS_SECRET=your_access_secret

# AI API
ANTHROPIC_API_KEY=your_claude_key
# 或
OPENAI_API_KEY=your_openai_key

# GitHub
GITHUB_TOKEN=your_github_token
GITHUB_USERNAME=your_username

# AWS (可选)
AWS_ACCESS_KEY_ID=your_aws_key
AWS_SECRET_ACCESS_KEY=your_aws_secret
AWS_REGION=us-east-1
```

## 核心组件

### 1. Twitter 监听器

```javascript
// poller/poll-and-reply.mjs

import { execSync } from "child_process";

const POLL_INTERVAL = 45 * 1000;  // 45秒
const API_URL = process.env.DB_API_URL;

async function poll() {
  try {
    // 获取待处理请求
    const response = await fetch(`${API_URL}/builds?status=pending`);
    const builds = await response.json();
    
    if (builds.length === 0) {
      console.log(".");
      return;
    }
    
    console.log(`\n📬 ${builds.length} 个待处理请求`);
    
    for (const build of builds) {
      await processBuild(build);
    }
  } catch (error) {
    console.error("轮询错误:", error.message);
  }
}

async function processBuild(build) {
  try {
    // 1. 生成代码
    console.log(`  🔨 生成: ${build.request}`);
    const code = await generateCode(build.request);
    
    // 2. 部署
    console.log(`  🚀 部署: ${build.appId}`);
    const url = await deploy(build.appId, code);
    
    // 3. 保存结果
    await updateBuild(build.appId, { 
      status: "built",
      url: url 
    });
    
    // 4. 发送回复
    console.log(`  🐦 回复: ${build.username}`);
    await replyTweet(build.tweetId, url);
    
  } catch (error) {
    console.error(`  ❌ 失败: ${error.message}`);
    await updateBuild(build.appId, { 
      status: "failed",
      error: error.message 
    });
  }
}

// 启动轮询
setInterval(poll, POLL_INTERVAL);
console.log("🚀 监听器启动...");
```

### 2. AI 代码生成器

```python
#!/usr/bin/env python3
"""
代码生成器
"""

import anthropic

class CodeGenerator:
    def __init__(self, api_key=None):
        self.client = anthropic.Anthropic(api_key=api_key)
    
    SYSTEM_PROMPT = """You are Singularity Engine. You turn tweet requests into working web apps.

Requirements:
- Single HTML file with embedded CSS/JS
- No external dependencies
- Modern, clean design
- Responsive layout
- Dark mode
- Smooth animations
- Accessible markup

Output only the HTML code, no explanations."""

    def generate(self, request: str) -> str:
        """根据请求生成代码"""
        response = self.client.messages.create(
            model="claude-sonnet-4-20250514",
            max_tokens=8192,
            system=self.SYSTEM_PROMPT,
            messages=[
                {
                    "role": "user",
                    "content": f"Build: {request}"
                }
            ]
        )
        
        # 提取 HTML 代码
        code = response.content[0].text
        
        # 清理代码
        code = self.clean_code(code)
        
        return code
    
    def clean_code(self, code: str) -> str:
        """清理生成的代码"""
        # 移除 markdown 代码块
        if code.startswith("```"):
            lines = code.split("\n")
            code = "\n".join(
                line for line in lines
                if not line.strip().startswith("```")
            )
        
        return code.strip()

# 使用示例
generator = CodeGenerator()
html_code = generator.generate("build me a todo app")
print(html_code)
```

### 3. 部署系统

```python
#!/usr/bin/env python3
"""
GitHub Pages 部署器
"""

import os
import base64
from github import Github

class GitHubDeployer:
    def __init__(self, token: str, username: str):
        self.github = Github(token)
        self.username = username
        self.repo_prefix = "singularity-builds-"
    
    def deploy(self, app_id: str, html: str) -> str:
        """部署到 GitHub Pages"""
        repo_name = f"{self.repo_prefix}{app_id}"
        
        try:
            # 创建或获取仓库
            repo = self.github.get_user().create_repo(
                name=repo_name,
                description=f"Singularity Engine build: {app_id}",
                auto_init=True
            )
            
            # 创建索引文件
            repo.create_file(
                path="index.html",
                message=f"Build {app_id}",
                content=html
            )
            
            # 启用 Pages
            repo.edit(name=repo_name, has_pages=True)
            
            # 返回 URL
            return f"https://{self.username}.github.io/{repo_name}/"
            
        except Exception as e:
            # 仓库可能已存在
            if "already exists" in str(e):
                return self.update_existing(app_id, html)
            raise
    
    def update_existing(self, app_id: str, html: str) -> str:
        """更新现有部署"""
        repo_name = f"{self.repo_prefix}{app_id}"
        repo = self.github.get_repo(f"{self.username}/{repo_name}")
        
        # 获取现有文件 SHA
        contents = repo.get_contents("index.html")
        
        # 更新文件
        repo.update_file(
            path="index.html",
            message=f"Rebuild {app_id}",
            content=html,
            sha=contents.sha
        )
        
        return f"https://{self.username}.github.io/{repo_name}/"

# 使用示例
deployer = GitHubDeployer(
    token=os.environ["GITHUB_TOKEN"],
    username="your_username"
)

url = deployer.deploy("app-123", "<html>...</html>")
print(f"部署完成: {url}")
```

### 4. 数据库

```python
#!/usr/bin/env python3
"""
简单的 JSON 数据库 (可替换为 DynamoDB)
"""

import json
import os
from datetime import datetime
from uuid import uuid4

class SimpleDB:
    def __init__(self, db_path="builds.json"):
        self.db_path = db_path
        self._load()
    
    def _load(self):
        """加载数据库"""
        if os.path.exists(self.db_path):
            with open(self.db_path) as f:
                self.builds = json.load(f)
        else:
            self.builds = []
    
    def _save(self):
        """保存数据库"""
        with open(self.db_path, "w") as f:
            json.dump(self.builds, f, indent=2)
    
    def create_build(self, request: str, tweet_id: str, username: str) -> dict:
        """创建新构建"""
        build = {
            "appId": str(uuid4())[:8],
            "request": request,
            "tweetId": tweet_id,
            "username": username,
            "status": "pending",
            "url": None,
            "error": None,
            "createdAt": datetime.now().isoformat(),
            "updatedAt": datetime.now().isoformat()
        }
        
        self.builds.append(build)
        self._save()
        
        return build
    
    def get_pending(self) -> list:
        """获取待处理构建"""
        return [b for b in self.builds if b["status"] == "pending"]
    
    def update_build(self, app_id: str, updates: dict):
        """更新构建"""
        for build in self.builds:
            if build["appId"] == app_id:
                build.update(updates)
                build["updatedAt"] = datetime.now().isoformat()
                self._save()
                return build
        return None

# 使用示例
db = SimpleDB()

# 创建新构建
build = db.create_build(
    request="build me a calculator",
    tweet_id="1234567890",
    username="user123"
)
print(f"创建: {build['appId']}")

# 获取待处理
pending = db.get_pending()
print(f"待处理: {len(pending)} 个")
```

### 5. Twitter 回复器

```python
#!/usr/bin/env python3
"""
Twitter API 客户端
"""

import os
import base64
import time
import requests

class TwitterBot:
    def __init__(self):
        self.api_key = os.environ["TWITTER_API_KEY"]
        self.api_secret = os.environ["TWITTER_API_SECRET"]
        self.access_token = os.environ["TWITTER_ACCESS_TOKEN"]
        self.access_secret = os.environ["TWITTER_ACCESS_SECRET"]
        
        self.bearer_token = self._get_bearer_token()
        self.base_url = "https://api.twitter.com/2"
    
    def _get_bearer_token(self):
        """获取 Bearer Token"""
        credentials = f"{self.api_key}:{self.api_secret}"
        encoded = base64.b64encode(credentials.encode()).decode()
        
        response = requests.post(
            "https://api.twitter.com/oauth2/token",
            headers={
                "Authorization": f"Basic {encoded}",
                "Content-Type": "application/x-www-form-urlencoded;charset=UTF-8"
            },
            data="grant_type=client_credentials"
        )
        
        return response.json()["access_token"]
    
    def reply(self, tweet_id: str, url: str):
        """回复推文"""
        # 获取原始推文信息
        tweet = self._get_tweet(tweet_id)
        username = tweet["includes"]["users"][0]["username"]
        
        # 构建回复
        reply_text = f"@{username} Done! ✨\n\n{url}\n\nbuilt by @YourBot"
        
        # 发送回复
        response = requests.post(
            f"{self.base_url}/tweets",
            headers={
                "Authorization": f"Bearer {self.bearer_token}",
                "Content-Type": "application/json"
            },
            json={
                "reply": {"in_reply_to_tweet_id": tweet_id},
                "text": reply_text
            }
        )
        
        if response.status_code == 201:
            print(f"✅ 回复成功: {tweet_id}")
            return response.json()
        else:
            print(f"❌ 回复失败: {response.text}")
            return None
    
    def _get_tweet(self, tweet_id: str) -> dict:
        """获取推文信息"""
        response = requests.get(
            f"{self.base_url}/tweets/{tweet_id}",
            params={
                "tweet.fields": "author_id",
                "expansions": "author_id",
                "user.fields": "username"
            },
            headers={"Authorization": f"Bearer {self.bearer_token}"}
        )
        
        return response.json()

# 使用示例
bot = TwitterBot()
bot.reply(
    tweet_id="1234567890",
    url="https://username.github.io/singularity-builds-abc123/"
)
```

## 主程序

```python
#!/usr/bin/env python3
"""
Singularity Engine 主程序
"""

import os
import asyncio
from generator import CodeGenerator
from deployer import GitHubDeployer
from database import SimpleDB
from twitter import TwitterBot

class SingularityEngine:
    def __init__(self):
        self.generator = CodeGenerator(os.environ.get("ANTHROPIC_API_KEY"))
        self.deployer = GitHubDeployer(
            os.environ["GITHUB_TOKEN"],
            os.environ["GITHUB_USERNAME"]
        )
        self.db = SimpleDB()
        self.twitter = TwitterBot()
    
    async def process_queue(self):
        """处理构建队列"""
        print("📋 检查队列...")
        
        pending = self.db.get_pending()
        
        if not pending:
            print("  无待处理构建")
            return
        
        print(f"  发现 {len(pending)} 个待处理构建")
        
        for build in pending:
            try:
                print(f"\n🔨 处理: {build['appId']}")
                print(f"  请求: {build['request']}")
                
                # 1. 生成代码
                print("  🤖 AI 生成中...")
                code = self.generator.generate(build['request'])
                print("  ✅ 代码生成完成")
                
                # 2. 部署
                print("  🚀 部署中...")
                url = self.deployer.deploy(build['appId'], code)
                print(f"  ✅ 部署完成: {url}")
                
                # 3. 更新状态
                self.db.update_build(build['appId'], {
                    "status": "built",
                    "url": url
                })
                
                # 4. 发送回复
                print("  🐦 回复中...")
                self.twitter.reply(build['tweetId'], url)
                print("  ✅ 回复完成")
                
            except Exception as e:
                print(f"  ❌ 失败: {e}")
                self.db.update_build(build['appId'], {
                    "status": "failed",
                    "error": str(e)
                })
    
    async def run(self):
        """运行主循环"""
        print("🚀 Singularity Engine 启动!")
        print("=" * 50)
        
        while True:
            await self.process_queue()
            print("\n⏳ 等待 60 秒...")
            await asyncio.sleep(60)

if __name__ == "__main__":
    engine = SingularityEngine()
    asyncio.run(engine.run())
```

## 运行

```bash
# 安装依赖
pip install requests anthropic pygithub

# 运行
python main.py
```

## 成本

| 组件 | 免费方案 | 付费方案 |
|------|---------|---------|
| AI API | Claude ($0.01/请求) | Claude Pro |
| GitHub | 免费 | 免费 |
| 数据库 | JSON 文件 | DynamoDB ($0) |
| Twitter | 免费 API | $100/月 |

**总计**: ~$1-10/月

## 下一步

1. **添加数据库持久化** - 使用 DynamoDB
2. **添加错误处理** - 重试机制
3. **添加监控** - 日志和告警
4. **添加测试** - 单元测试和集成测试
