# Agent Swarm Test - 代理群测试项目

这是一个测试 OpenClaw 代理群工作流程的项目。

## 🎯 项目目标

测试和验证基于 OpenClaw 的代理群系统，实现：
- 自动化代码生成和测试
- 自动化代码审查
- 自动化 CI/CD 流程
- 飞书通知集成

## 🏗️ 项目结构

```
agent-swarm-test/
├── src/                    # 源代码
│   ├── index.js           # 主入口
│   └── calculator.js      # 计算器模块
├── test/                   # 测试文件（待创建）
├── .clawdbot/             # 代理群系统配置
│   ├── config.json        # 系统配置
│   ├── active-tasks.json  # 活动任务注册表
│   ├── spawn-agent.sh     # 代理启动脚本
│   ├── check-agents.sh    # 监控脚本
│   ├── update-task.js     # 任务管理工具
│   ├── notify-feishu.sh   # 飞书通知脚本
│   └── tasks/             # 任务描述文件
├── worktrees/             # 工作树目录（自动创建）
└── README.md              # 本文件
```

## 🚀 快速开始

### 1. 配置飞书 Webhook

编辑 `.clawdbot/config.json`，添加你的飞书机器人 webhook：

```json
{
  "notifications": {
    "feishu": {
      "webhook": "https://open.feishu.cn/open-apis/bot/v2/hook/YOUR_WEBHOOK_HERE"
    }
  }
}
```

### 2. 启动代理任务

```bash
# 添加幂运算功能
./.clawdbot/spawn-agent.sh add-power-function "添加幂运算功能到计算器模块" claude-code
```

### 3. 监控代理状态

```bash
# 手动检查
./.clawdbot/check-agents.sh

# 或设置定时任务（每 10 分钟）
crontab -e
# 添加以下行：
# */10 * * * * cd /home/yi5an/agent-swarm-test && ./.clawdbot/check-agents.sh >> .clawdbot/monitor.log 2>&1
```

### 4. 查看任务状态

```bash
node .clawdbot/update-task.js list
```

### 5. 连接到代理会话

```bash
# 查看所有 tmux 会话
tmux ls

# 连接到特定会话
tmux attach -t agent-add-power-function
```

## 📋 可用任务

### 任务 1: 添加幂运算功能
- **ID**: add-power-function
- **描述**: 为计算器添加 power(base, exponent) 函数
- **详情**: 见 `.clawdbot/tasks/add-power-function.md`

## 🔧 工作流程

### 1. 任务创建
```bash
./.clawdbot/spawn-agent.sh <task-id> "<description>" claude-code
```

### 2. 代理工作
- 创建独立的工作树（worktree）
- 在 tmux 会话中运行
- 自动编写代码和测试
- 创建 Pull Request

### 3. 自动监控
- 定期检查 tmux 会话状态
- 检查 PR 是否创建
- 检查 CI 是否通过
- 发送飞书通知

### 4. 人工审查
- 收到飞书通知后审查 PR
- 查看代码变更和测试结果
- 决定是否合并

### 5. 合并和清理
- 合并 PR
- 自动清理工作树和任务记录

## 📊 当前功能

### 计算器模块
- ✅ 加法 (add)
- ✅ 减法 (subtract)
- ✅ 乘法 (multiply)
- ✅ 除法 (divide)
- ⏳ 幂运算 (power) - 待添加

## 🛠️ 开发

### 安装依赖
```bash
npm install
```

### 运行测试
```bash
npm test
```

### 代码检查
```bash
npm run lint
```

## 📝 注意事项

1. **代理访问权限**: 确保已配置 Claude Code 或 Codex 的访问权限
2. **Git 配置**: 确保 git 已配置用户名和邮箱
3. **GitHub CLI**: 需要安装并认证 `gh` CLI 工具
4. **飞书 Webhook**: 需要创建飞书机器人并获取 webhook URL

## 🔗 相关资源

- [OpenClaw 文档](https://docs.openclaw.ai)
- [代理群系统完整教程](https://x.com/elvissun/article/2025920521871716562)

## 📄 许可证

MIT
