#!/bin/bash
# 代理群系统设置脚本

set -e

echo "🤖 Agent Swarm 系统设置"
echo "======================"
echo ""

# 检查依赖
echo "🔍 检查依赖..."

if ! command -v node &> /dev/null; then
    echo "❌ Node.js 未安装"
    echo "💡 请先安装 Node.js: https://nodejs.org/"
    exit 1
fi

if ! command -v git &> /dev/null; then
    echo "❌ Git 未安装"
    echo "💡 请先安装 Git"
    exit 1
fi

if ! command -v tmux &> /dev/null; then
    echo "⚠️  tmux 未安装（推荐安装）"
    echo "💡 Ubuntu/Debian: sudo apt install tmux"
fi

if ! command -v gh &> /dev/null; then
    echo "⚠️  GitHub CLI 未安装（可选）"
    echo "💡 访问: https://cli.github.com/"
fi

if ! command -v claude &> /dev/null; then
    echo "⚠️  Claude Code CLI 未安装"
    echo "💡 请先安装 Claude Code CLI"
fi

echo "✅ 依赖检查完成"
echo ""

# 配置飞书 Webhook
echo "📱 配置飞书通知"
echo "----------------"
echo ""
echo "请输入你的飞书机器人 Webhook URL（留空跳过）："
read -p "Webhook URL: " WEBHOOK_URL

if [ -n "$WEBHOOK_URL" ]; then
    # 更新配置文件
    node -e "
const fs = require('fs');
const config = JSON.parse(fs.readFileSync('.clawdbot/config.json', 'utf8'));
config.notifications.feishu.webhook = '$WEBHOOK_URL';
fs.writeFileSync('.clawdbot/config.json', JSON.stringify(config, null, 2));
    "
    echo "✅ 飞书 webhook 已配置"
else
    echo "⚠️  跳过飞书配置（稍后可在 .clawdbot/config.json 中配置）"
fi

echo ""

# 安装 npm 依赖
echo "📦 安装项目依赖..."
npm install --quiet

echo ""
echo "✅ 设置完成！"
echo ""
echo "📚 下一步："
echo "1. 查看 README.md 了解系统架构"
echo "2. 查看 QUICKSTART.md 快速开始"
echo "3. 启动第一个任务："
echo "   ./.clawdbot/spawn-agent.sh add-power-function '添加幂运算功能' claude-code"
echo ""
echo "🎉 准备就绪，开始使用代理群系统吧！"
