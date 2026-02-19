# 🚀 部署到 GitHub

## 方法 1: 使用 GitHub 网页 (推荐)

### 步骤 1: 创建仓库

1. 打开 https://github.com/new
2. Repository name: `automaton-self-sustaining`
3. Description: `Self-Sustaining AI Agent Skill - AI can create its own token and earn its own existence`
4. 选择 **Public**
5. **不要**勾选 "Add a README file"
6. 点击 **Create repository**

### 步骤 2: 推送代码

复制以下命令到终端：

```bash
cd /root/.openclaw/workspace/automaton-self-sustaining

# 重命名分支为 main
git branch -M main

# 添加远程仓库 (替换 YOUR_USERNAME 为你的用户名)
git remote add origin https://github.com/YOUR_USERNAME/automaton-self-sustaining.git

# 推送
git push -u origin main
```

### 步骤 3: 验证

打开 https://github.com/YOUR_USERNAME/automaton-self-sustaining
应该看到所有文件已上传。

---

## 方法 2: 使用 GitHub CLI

### 安装 GitHub CLI

```bash
# macOS
brew install gh

# Linux
curl -fsSL https://cli.github.com/packages/script/install.sh | sudo bash
```

### 创建并推送

```bash
# 登录
gh auth login

# 创建仓库 (自动推送到 GitHub)
cd /root/.openclaw/workspace/automaton-self-sustaining
gh repo create automaton-self-sustaining --public --source=. --push
```

---

## 方法 3: 使用 GitHub Desktop

1. 下载 https://desktop.github.com
2. 登录 GitHub 账户
3. File → Add Local Repository
4. 选择 `/root/.openclaw/workspace/automaton-self-sustaining`
5. 点击 "Publish repository"

---

## 验证上传成功

```bash
# 查看远程仓库
git remote -v

# 应该显示:
# origin  https://github.com/YOUR_USERNAME/automaton-self-sustaining.git (fetch)
# origin  https://github.com/YOUR_USERNAME/automaton-self-sustaining.git (push)
```

---

## 下一步

1. **添加到 ClawHub** (可选)
   - 提交到 ClawHub 市场
   - 让其他用户安装

2. **创建发布版本** (可选)
   - 创建 v1.0.0 release
   - 添加 release notes

3. **分享** (可选)
   - 分享到社交媒体
   - 提交到相关社区

---

## 常见问题

### Q: 认证失败

```bash
# 错误: Permission denied
# 解决: 使用 Personal Access Token (PAT)

# 创建 PAT:
# 1. 打开 https://github.com/settings/tokens
# 2. 点击 "Generate new token (classic)"
# 3. 勾选 "repo" 权限
# 4. 复制 token
# 5. 使用 token 代替密码
```

### Q: 仓库已存在

```bash
# 错误: Repository already exists
# 解决: 使用不同的名称

# 或删除现有仓库 (谨慎!)
gh repo delete automaton-self-sustaining --yes
```

### Q: 文件未显示

```bash
# 检查文件
ls -la

# 查看 git 状态
git status

# 查看已提交的文件
git log --oneline
```

---

## 发布后

### 1. 创建 Release

```bash
# 使用 GitHub CLI
gh release create v1.0.0 \
  --title "v1.0.0 Initial Release" \
  --notes "Initial release of Automaton Self-Sustaining AI Skill" \
  --draft
```

### 2. 添加到 ClawHub (可选)

```bash
# 提交到 ClawHub 市场
clawhub publish automaton-self-sustaining/
```

### 3. 分享

```markdown
# 分享示例

I just published my first AI Agent skill!

**Automaton Self-Sustaining AI**
- AI can create its own token
- Self-funding mechanism
- Survival tier system

Check it out:
https://github.com/YOUR_USERNAME/automaton-self-sustaining
```

---

## 仓库结构

上传后，仓库应该包含：

```
automaton-self-sustaining/
├── README.md                          # 项目说明
├── .gitignore                        # Git 忽略文件
├── SKILL.md                          # 核心技能文档
├── ai-agents-money-making.md         # AI Agent 赚钱模式
├── automaton-research.md              # Automaton 研究
├── case-study-singularity.md        # Singularity 案例
├── case-study-singularity-deep-dive.md  # 技术架构
└── implementation-guide.md          # 实现指南
```

---

## 链接

- **GitHub**: https://github.com/xixih6863-ctrl/automaton-self-sustaining
- **项目**: https://github.com/Conway-Research/automaton
- **案例**: https://github.com/Metatransformer/singularity-engine
