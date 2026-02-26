#!/bin/bash
# 代理监控脚本
# 定期检查所有活动代理的状态

set -e

TASKS_FILE=".clawdbot/active-tasks.json"
CONFIG_FILE=".clawdbot/config.json"

echo "🔍 检查代理状态 [$(date '+%Y-%m-%d %H:%M:%S')]"

# 检查任务文件是否存在
if [ ! -f "$TASKS_FILE" ]; then
    echo "⚠️  任务文件不存在"
    exit 0
fi

# 读取任务列表
TASKS=$(node -e "
const fs = require('fs');
const data = JSON.parse(fs.readFileSync('$TASKS_FILE', 'utf8'));
data.tasks.filter(t => t.status === 'running').forEach(t => console.log(t.id));
")

if [ -z "$TASKS" ]; then
    echo "✅ 没有运行中的任务"
    exit 0
fi

# 检查每个任务
for TASK_ID in $TASKS; do
    echo ""
    echo "📋 检查任务: $TASK_ID"

    # 读取任务信息
    TASK_INFO=$(node -e "
const fs = require('fs');
const data = JSON.parse(fs.readFileSync('$TASKS_FILE', 'utf8'));
const task = data.tasks.find(t => t.id === '$TASK_ID');
if (task) {
    console.log(JSON.stringify(task));
}
    ")

    TMUX_SESSION=$(echo "$TASK_INFO" | node -e "const t=JSON.parse(require('fs').readFileSync(0,'utf8'));console.log(t.tmuxSession)")
    BRANCH=$(echo "$TASK_INFO" | node -e "const t=JSON.parse(require('fs').readFileSync(0,'utf8'));console.log(t.branch)")
    WORKTREE=$(echo "$TASK_INFO" | node -e "const t=JSON.parse(require('fs').readFileSync(0,'utf8'));console.log(t.worktree)")
    ATTEMPTS=$(echo "$TASK_INFO" | node -e "const t=JSON.parse(require('fs').readFileSync(0,'utf8'));console.log(t.attempts || 1)")

    # 1. 检查 tmux 会话是否存活
    if ! tmux has-session -t "$TMUX_SESSION" 2>/dev/null; then
        echo "❌ tmux 会话已结束: $TMUX_SESSION"

        # 检查是否创建了 PR
        PR_NUMBER=$(cd "$WORKTREE" && gh pr list --head "$BRANCH" --json number --jq '.[0].number' 2>/dev/null || echo "")

        if [ -n "$PR_NUMBER" ] && [ "$PR_NUMBER" != "null" ]; then
            echo "✅ 检测到 PR #$PR_NUMBER"

            # 检查 PR 状态
            PR_STATUS=$(cd "$WORKTREE" && gh pr view "$PR_NUMBER" --json state,mergeable,statusCheckRollup --jq '{state, mergeable, checks: .statusCheckRollup}' 2>/dev/null || echo "{}")

            # 更新任务状态
            node .clawdbot/update-task.js update "$TASK_ID" "{\"status\":\"done\",\"pr\":$PR_NUMBER,\"completedAt\":\"$(date -Iseconds)\"}"

            # 发送飞书通知
            .clawdbot/notify-feishu.sh "pr_ready" "$TASK_ID" "$PR_NUMBER"
        else
            echo "⚠️  未检测到 PR，任务可能失败"

            # 检查重试次数
            if [ "$ATTEMPTS" -lt 3 ]; then
                echo "🔄 重启代理 (尝试 $((ATTEMPTS + 1))/3)..."
                node .clawdbot/update-task.js update "$TASK_ID" "{\"attempts\":$((ATTEMPTS + 1))}"

                # 重新启动代理（这里简化处理，实际应该重新执行任务）
                .clawdbot/spawn-agent.sh "$TASK_ID" "重试任务" "claude-code"
            else
                echo "❌ 达到最大重试次数，任务失败"
                node .clawdbot/update-task.js update "$TASK_ID" "{\"status\":\"failed\"}"

                # 发送失败通知
                .clawdbot/notify-feishu.sh "agent_failed" "$TASK_ID" ""
            fi
        fi
        continue
    fi

    # 2. 检查 PR 是否已创建
    PR_NUMBER=$(cd "$WORKTREE" 2>/dev/null && gh pr list --head "$BRANCH" --json number --jq '.[0].number' 2>/dev/null || echo "")

    if [ -n "$PR_NUMBER" ] && [ "$PR_NUMBER" != "null" ]; then
        echo "📝 PR 已创建: #$PR_NUMBER"

        # 检查 CI 状态
        CI_STATUS=$(cd "$WORKTREE" && gh pr checks "$PR_NUMBER" 2>/dev/null || echo "unknown")

        if echo "$CI_STATUS" | grep -q "fail"; then
            echo "❌ CI 失败"
            .clawdbot/notify-feishu.sh "ci_failed" "$TASK_ID" "$PR_NUMBER"
        elif echo "$CI_STATUS" | grep -q "pass"; then
            echo "✅ CI 通过"

            # 检查是否需要人工审查
            # 这里简化处理，实际应该检查代码审查状态
            echo "⏳ 等待人工审查..."
        fi
    else
        echo "⏳ 代理仍在工作中..."
    fi
done

echo ""
echo "✅ 监控检查完成"
