# claude-code-learn-next

<div align="center">

![Version](https://img.shields.io/badge/version-0.1.0-blue.svg)
![Claude Code](https://img.shields.io/badge/Claude%20Code-Required-green.svg)
![License](https://img.shields.io/badge/license-MIT-yellow.svg)

**Learn anything, learn next.**

*Two commands. Infinite learning.*

🇺🇸 English | [🇨🇳 中文](README.md)

</div>

---

## 🎯 What is this?

Turn your Claude Code into a personal learning tutor with just **two commands**:

- `/learn-start "topic"` - Begin learning
- `/learn-next` - Keep progressing

That's it. AI handles everything else.

## ⚡ Quick Start

```bash
# 1. Clone and setup
git clone https://github.com/yourusername/claude-code-learn-next.git
cd claude-code-learn-next
./scripts/init-learning-system.sh

# 2. Start learning
claude
/learn-start "React Hooks"
/learn-next
```

## 💡 How it works

### Learning Flow
```
Start Topic → Assign Task → Execute Learning → Verify Understanding → Next Step → ... → Complete
     ↑                          ↓                       ↓
     └──────────────────────────┴──── /learn-next ─────┘
                                ↓
                           Ask Questions Anytime
```

### Real Usage Example
```bash
You: /learn-start "Go Channels"

Claude: 🎓 I've planned a 4-step learning path...
        ✅ Starting Step 1: Channel Basics
        📖 Read about channels and understand...

You: /learn-next

Claude: 📝 Let me check your understanding...
        What happens when you send to a full channel?

You: The goroutine blocks until space is available

Claude: ✅ Perfect! Moving to Step 2: Select Statements...
```

## 🎨 Features

- **Ultra Simple**: Only 2 commands to remember
- **AI-Driven**: Personalized learning paths
- **Interactive**: Natural Q&A during learning  
- **Smart**: Verifies your understanding
- **Persistent**: Auto-saves progress

## 📚 Example Topics

```bash
/learn-start "JavaScript Closures"
/learn-start "Docker Networking"  
/learn-start "System Design Basics"
/learn-start "React Server Components"
```

## 🔧 Requirements

- [Claude Code CLI](https://claude.ai/code)
- 5 minutes of your time

## 🗑️ Uninstall

```bash
# Remove everything
./scripts/uninstall-learning-system.sh

# Keep your learning data
./scripts/uninstall-learning-system.sh --keep-data

# Force uninstall (skip confirmations)
./scripts/uninstall-learning-system.sh --force
```

## 📖 Philosophy

> The best learning tool is invisible.

You focus on knowledge. AI handles the rest.

## 📄 License

MIT - Use it however you want.

---

**v0.1.0** - Simple start, infinite possibilities.