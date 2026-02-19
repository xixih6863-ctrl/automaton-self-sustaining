#!/bin/bash
# 🚀 GitHub 部署脚本

echo "========================================"
echo "  Automaton Self-Sustaining AI 部署"
echo "========================================"
echo ""

# 检查是否在正确的目录
if [ ! -f "DEPLOY.md" ]; then
    echo "❌ 请在 automaton-self-sustaining 目录下运行"
    exit 1
fi

echo "📦 准备部署..."
echo ""

# 1. 添加所有文件
echo "1️⃣ 添加文件..."
git add -A
echo "   ✅ 完成"

# 2. 创建提交
echo ""
echo "2️⃣ 创建提交..."
read -p "输入提交信息 (直接回车使用默认值): " COMMIT_MSG

if [ -z "$COMMIT_MSG" ]; then
    COMMIT_MSG="feat: Add Automaton Self-Sustaining AI skill

- Core concepts: self-funding AI agents
- Survival tier system
- Constitution constraints
- Case studies and implementation guides"
fi

git commit -m "$COMMIT_MSG"
echo "   ✅ 完成"

# 3. 推送到 GitHub
echo ""
echo "3️⃣ 推送到 GitHub..."
echo ""
echo "请在浏览器中创建仓库:"
echo ""
echo "1. 打开 https://github.com/new"
echo "2. Repository name: automaton-self-sustaining"
echo "3. Description: Self-Sustaining AI Agent Skill"
echo "4. 不要勾选 'Add a README'"
echo "5. 点击 Create repository"
echo ""
read -p "创建完成后回车继续..."

# 获取仓库名称
read -p "输入你的 GitHub 用户名: " USERNAME

if [ -z "$USERNAME" ]; then
    echo "❌ 用户名不能为空"
    exit 1
fi

# 设置远程 URL
git remote set-url origin "https://github.com/${USERNAME}/automaton-self-sustaining.git"

# 推送
echo ""
echo "🚀 推送中..."
git push -u origin main

echo ""
if [ $? -eq 0 ]; then
    echo "========================================"
    echo "  ✅ 部署成功!"
    echo "========================================"
    echo ""
    echo "📌 你的仓库:"
    echo "   https://github.com/${USERNAME}/automaton-self-sustaining"
    echo ""
    echo "💡 下一步:"
    echo "   - 在 GitHub 上创建 Release"
    echo "   - 分享到社交媒体"
    echo "   - 提交到 ClawHub (可选)"
else
    echo "❌ 推送失败，请检查错误"
fi
