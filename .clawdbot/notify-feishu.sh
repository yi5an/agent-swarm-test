#!/bin/bash
# 飞书通知脚本
# 用法: ./notify-feishu.sh <notification-type> <task-id> [pr-number]

set -e

NOTIFICATION_TYPE=$1
TASK_ID=$2
PR_NUMBER=$3

# 从配置文件读取飞书 webhook
WEBHOOK_URL=$(node -e "
const fs = require('fs');
const config = JSON.parse(fs.readFileSync('.clawdbot/config.json', 'utf8'));
console.log(config.notifications.feishu.webhook || '');
")

if [ -z "$WEBHOOK_URL" ]; then
    echo "⚠️  飞书 webhook 未配置，跳过通知"
    echo "💡 请在 .clawdbot/config.json 中配置 notifications.feishu.webhook"
    exit 0
fi

# 构建消息内容
case "$NOTIFICATION_TYPE" in
    pr_ready)
        TITLE="🎉 PR 已准备好审查"
        CONTENT="任务: $TASK_ID\nPR 编号: #$PR_NUMBER\n状态: 等待审查\n\n请查看并决定是否合并。"
        COLOR="green"
        ;;

    ci_failed)
        TITLE="❌ CI 检查失败"
        CONTENT="任务: $TASK_ID\nPR 编号: #$PR_NUMBER\n状态: CI 失败\n\n请检查构建日志并修复问题。"
        COLOR="red"
        ;;

    agent_failed)
        TITLE="⚠️ 代理任务失败"
        CONTENT="任务: $TASK_ID\n状态: 失败\n\n代理在多次重试后仍然失败，需要人工介入。"
        COLOR="orange"
        ;;

    task_completed)
        TITLE="✅ 任务已完成"
        CONTENT="任务: $TASK_ID\n状态: 完成\n\n所有检查已通过，代码已合并。"
        COLOR="green"
        ;;

    *)
        echo "❌ 未知的通知类型: $NOTIFICATION_TYPE"
        exit 1
        ;;
esac

# 发送飞书消息
MESSAGE=$(cat <<EOF
{
  "msg_type": "interactive",
  "card": {
    "config": {
      "wide_screen_mode": true
    },
    "header": {
      "title": {
        "tag": "plain_text",
        "content": "$TITLE"
      },
      "template": "$COLOR"
    },
    "elements": [
      {
        "tag": "div",
        "text": {
          "tag": "plain_text",
          "content": "$CONTENT"
        }
      },
      {
        "tag": "div",
        "text": {
          "tag": "lark_md",
          "content": "**时间:** $(date '+%Y-%m-%d %H:%M:%S')"
        }
      }
    ]
  }
}
EOF
)

echo "📤 发送飞书通知: $NOTIFICATION_TYPE"

RESPONSE=$(curl -s -X POST "$WEBHOOK_URL" \
    -H "Content-Type: application/json" \
    -d "$MESSAGE")

if echo "$RESPONSE" | grep -q '"StatusCode":0'; then
    echo "✅ 飞书通知发送成功"
else
    echo "❌ 飞书通知发送失败"
    echo "响应: $RESPONSE"
fi
