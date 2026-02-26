#!/usr/bin/env node
/**
 * 任务注册表管理工具
 * 用于添加、更新、删除任务
 */

const fs = require('fs');
const path = require('path');

const TASKS_FILE = path.join(__dirname, 'active-tasks.json');

function loadTasks() {
  try {
    const data = fs.readFileSync(TASKS_FILE, 'utf8');
    return JSON.parse(data);
  } catch (error) {
    return { tasks: [], lastUpdated: null, settings: {} };
  }
}

function saveTasks(data) {
  data.lastUpdated = new Date().toISOString();
  fs.writeFileSync(TASKS_FILE, JSON.stringify(data, null, 2));
}

function addTask(taskId, tmuxSession, agent, description, branch, worktree) {
  const data = loadTasks();
  const task = {
    id: taskId,
    tmuxSession: tmuxSession,
    agent: agent,
    description: description,
    repo: process.cwd(),
    worktree: worktree,
    branch: branch,
    startedAt: new Date().toISOString(),
    status: 'running',
    notifyOnComplete: true,
    attempts: 1
  };

  // 检查是否已存在
  const existingIndex = data.tasks.findIndex(t => t.id === taskId);
  if (existingIndex >= 0) {
    // 更新现有任务
    data.tasks[existingIndex] = { ...data.tasks[existingIndex], ...task };
  } else {
    // 添加新任务
    data.tasks.push(task);
  }

  saveTasks(data);
  console.log(`✅ 任务已添加/更新: ${taskId}`);
}

function updateTask(taskId, updates) {
  const data = loadTasks();
  const taskIndex = data.tasks.findIndex(t => t.id === taskId);

  if (taskIndex < 0) {
    console.error(`❌ 任务不存在: ${taskId}`);
    process.exit(1);
  }

  data.tasks[taskIndex] = { ...data.tasks[taskIndex], ...updates };
  saveTasks(data);
  console.log(`✅ 任务已更新: ${taskId}`);
}

function removeTask(taskId) {
  const data = loadTasks();
  const initialLength = data.tasks.length;
  data.tasks = data.tasks.filter(t => t.id !== taskId);

  if (data.tasks.length === initialLength) {
    console.error(`❌ 任务不存在: ${taskId}`);
    process.exit(1);
  }

  saveTasks(data);
  console.log(`✅ 任务已删除: ${taskId}`);
}

function listTasks() {
  const data = loadTasks();
  console.log('\n📋 活动任务列表:');
  console.log('='.repeat(80));

  if (data.tasks.length === 0) {
    console.log('暂无活动任务');
  } else {
    data.tasks.forEach((task, index) => {
      console.log(`\n${index + 1}. ${task.id}`);
      console.log(`   状态: ${task.status}`);
      console.log(`   代理: ${task.agent}`);
      console.log(`   描述: ${task.description}`);
      console.log(`   分支: ${task.branch}`);
      console.log(`   开始: ${task.startedAt}`);
      if (task.pr) {
        console.log(`   PR: #${task.pr}`);
      }
    });
  }

  console.log('\n' + '='.repeat(80));
}

// 主逻辑
const [,, command, ...args] = process.argv;

switch (command) {
  case 'add':
    if (args.length < 6) {
      console.error('用法: node update-task.js add <taskId> <tmuxSession> <agent> <description> <branch> <worktree>');
      process.exit(1);
    }
    addTask(args[0], args[1], args[2], args[3], args[4], args[5]);
    break;

  case 'update':
    if (args.length < 2) {
      console.error('用法: node update-task.js update <taskId> <jsonUpdates>');
      process.exit(1);
    }
    const updates = JSON.parse(args[1]);
    updateTask(args[0], updates);
    break;

  case 'remove':
    if (args.length < 1) {
      console.error('用法: node update-task.js remove <taskId>');
      process.exit(1);
    }
    removeTask(args[0]);
    break;

  case 'list':
    listTasks();
    break;

  default:
    console.error('用法: node update-task.js <add|update|remove|list> [args...]');
    process.exit(1);
}
