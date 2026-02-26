# 🚀 快速启动指南

## 第一步：配置飞书 Webhook

1. 在飞书中创建群组
2. 添加自定义机器人
3. 复制 webhook URL
4. 编辑配置文件：

```bash
nano .clawdbot/config.json
```

找到 `notifications.feishu.webhook`，填入你的 webhook URL。

## 第二步：初始化 Git 仓库

```bash
cd ~/agent-swarm-test
git add .
git commit -m "Initial commit: Agent Swarm test project"
git remote add origin YOUR_GITHUB_REPO_URL
git push -u origin main
```

## 第三步：启动第一个任务

```bash
# 给脚本添加执行权限
chmod +x .clawdbot/*.sh

# 启动代理任务
./.clawdbot/spawn-agent.sh add-power-function "添加幂运算功能到计算器模块" claude-code
```

## 第四步：监控代理

```bash
# 查看代理会话
tmux attach -t agent-add-power-function

# 按 Ctrl+B 然后按 D 退出（不关闭会话）

# 查看任务状态
node .clawdbot/update-task.js list

# 手动检查代理状态
./.clawdbot/check-agents.sh
```

## 第五步：设置自动监控（可选）

```bash
# 添加 crontab 任务（每 10 分钟检查一次）
crontab -e
```

添加以下行：
```
*/10 * * * * cd /home/yi5an/agent-swarm-test && ./.clawdbot/check-agents.sh >> .clawdbot/monitor.log 2>&1
```

## 第六步：等待通知

代理完成后，你会收到飞书通知：
- ✅ PR 已准备好审查
- ✅ CI 检查结果
- ⚠️ 失败通知（如果有）

## 常见问题

### Q: 代理没有启动？
A: 检查是否安装了 Claude Code CLI：
```bash
claude --version
```

### Q: 飞书通知没收到？
A: 检查 webhook URL 是否正确配置，测试 webhook：
```bash
curl -X POST YOUR_WEBHOOK_URL \
  -H "Content-Type: application/json" \
  -d '{"msg_type":"text","content":{"text":"测试消息"}}'
```

### Q: 如何停止代理？
A: 关闭 tmux 会话：
```bash
tmux kill-session -t agent-add-power-function
```

### Q: 如何清理工作树？
A: 删除工作树和分支：
```bash
git worktree remove worktrees/add-power-function
git branch -D feat/add-power-function
```

## 下一步

- 📝 创建更多任务
- 🔧 调整代理配置
- 📊 监控代理性能
- 🎨 自定义工作流程

祝你好运！🎉
