# claude-code-learn-next

<div align="center">

![Version](https://img.shields.io/badge/version-0.1.0-blue.svg)
![Claude Code](https://img.shields.io/badge/Claude%20Code-Required-green.svg)
![License](https://img.shields.io/badge/license-MIT-yellow.svg)

**学习任何技术，只需一步步 next**

*两个命令，无限学习*

[🇺🇸 English](README_EN.md) | 🇨🇳 中文

</div>

---

## 🎯 这是什么？

将你的 Claude Code 变成私人学习导师，只需要 **两个命令**：

- `/learn-start "主题"` - 开始学习
- `/learn-next` - 持续推进

就这么简单。AI 负责其他一切。

## ⚡ 快速开始

```bash
# 1. 克隆并设置
git clone https://github.com/yourusername/claude-code-learn-next.git
cd claude-code-learn-next
./scripts/init-learning-system.sh

# 2. 开始学习
claude
/learn-start "React Hooks"
/learn-next
```

## 💡 工作原理

### 学习流程
```
开始主题 → 分配任务 → 执行学习 → 验证理解 → 下一步骤 → ... → 完成总结
     ↑                      ↓                   ↓
     └──────────────────────┴───── /learn-next ┘
                            ↓
                         随时提问
```

### 实际使用示例
```bash
你: /learn-start "Go Channel"

Claude: 🎓 我已为你规划了4步学习路径...
        ✅ 开始第1步：Channel基础概念
        📖 请阅读关于channel的资料，重点理解...

你: /learn-next

Claude: 📝 让我检查你的理解...
        当向一个满的channel发送数据时会发生什么？

你: goroutine会阻塞，直到有空间可用

Claude: ✅ 完美！进入第2步：Select语句...
```

## 🎨 功能特色

- **极简操作**：只需记住2个命令
- **AI 驱动**：个性化学习路径
- **互动学习**：学习过程中自然问答  
- **智能验证**：确保你真正理解
- **自动保存**：进度自动保存

## 📚 学习示例

```bash
/learn-start "JavaScript 闭包"
/learn-start "Docker 网络"  
/learn-start "系统设计基础"
/learn-start "React 服务端组件"
```

## 🔧 环境要求

- [Claude Code CLI](https://claude.ai/code)
- 5分钟时间

## 🗑️ 卸载

```bash
# 完全移除
./scripts/uninstall-learning-system.sh

# 保留学习数据
./scripts/uninstall-learning-system.sh --keep-data

# 强制卸载（跳过确认）
./scripts/uninstall-learning-system.sh --force
```

## 📖 设计哲学

> 最好的学习工具是隐形的工具

你专注于知识本身，AI 处理其他一切。

## 📄 开源协议

MIT - 随意使用

---

**v0.1.0** - 简单的开始，无限的可能