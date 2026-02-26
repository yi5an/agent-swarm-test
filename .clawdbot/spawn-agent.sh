#!/bin/bash
# 代理启动脚本
# 用法: ./spawn-agent.sh <task-id> <description> <agent-type>

set -e

TASK_ID=$1
DESCRIPTION=$2
AGENT_TYPE=${3:-claude-code}
BRANCH_NAME="feat/${TASK_ID}"
WORKTREE_DIR="./worktrees/${TASK_ID}"
TMUX_SESSION="agent-${TASK_ID}"

if [ -z "$TASK_ID" ] || [ -z "$DESCRIPTION" ]; then
    echo "用法: $0 <task-id> <description> [agent-type]"
    echo "示例: $0 add-power-function '添加幂运算功能' claude-code"
    exit 1
fi

echo "🤖 启动代理任务: $TASK_ID"
echo "📝 描述: $DESCRIPTION"
echo "🔧 代理类型: $AGENT_TYPE"

# 1. 创建工作树
echo "📁 创建工作树..."
git worktree add "$WORKTREE_DIR" -b "$BRANCH_NAME" origin/main 2>/dev/null || {
    echo "⚠️  工作树已存在，跳过创建"
}

# 2. 复制配置文件到工作树
cp -r .clawdbot "$WORKTREE_DIR/.clawdbot" 2>/dev/null || true

# 3. 安装依赖
cd "$WORKTREE_DIR"
if [ -f "package.json" ]; then
    echo "📦 安装依赖..."
    npm install --quiet
fi

# 4. 创建任务提示文件
PROMPT_FILE=".clawdbot/task-prompt.txt"
cat > "$PROMPT_FILE" << EOF
任务 ID: $TASK_ID
描述: $DESCRIPTION
代理类型: $AGENT_TYPE
开始时间: $(date -Iseconds)

请实现以下功能:
$DESCRIPTION

要求:
1. 在 src/calculator.js 中添加新功能
2. 在 test/calculator.test.js 中添加对应的测试
3. 确保所有测试通过
4. 更新 README.md 文档
5. 提交代码并创建 PR

完成后:
- 运行 npm test 确保测试通过
- 使用 'gh pr create --fill' 创建 PR
- PR 描述中包含功能说明
EOF

# 5. 启动 tmux 会话
echo "🖥️  启动 tmux 会话: $TMUX_SESSION"
tmux new-session -d -s "$TMUX_SESSION" -c "$(pwd)"

# 6. 在 tmux 中启动代理
case "$AGENT_TYPE" in
    claude-code)
        tmux send-keys -t "$TMUX_SESSION" "claude --model claude-opus-4.5 --dangerously-skip-permissions -p \"$(cat $PROMPT_FILE)\"" Enter
        ;;
    codex)
        tmux send-keys -t "$TMUX_SESSION" "codex --model git-5.3-codex -t \"model:reasoning,offer=high\" --dangerously-bypass-approval-and-sandbox \"$(cat $PROMPT_FILE)\"" Enter
        ;;
    *)
        echo "❌ 未知的代理类型: $AGENT_TYPE"
        exit 1
        ;;
esac

# 7. 更新任务注册表
cd - > /dev/null
node .clawdbot/update-task.js add "$TASK_ID" "$TMUX_SESSION" "$AGENT_TYPE" "$DESCRIPTION" "$BRANCH_NAME" "$WORKTREE_DIR"

echo "✅ 代理已启动！"
echo "📊 查看会话: tmux attach -t $TMUX_SESSION"
echo "📋 查看日志: tail -f $WORKTREE_DIR/.clawdbot/agent.log"
