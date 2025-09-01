#!/bin/bash

# Claude Code Learning System - 初始化脚本
# 用于设置学习系统的基础环境

set -e  # 遇到错误立即退出

echo "🚀 初始化 Claude Code Learning System..."

# 设置颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 配置变量
LEARNING_DIR="$HOME/learning-sessions"
CLAUDE_DIR=".claude"
CONFIG_FILE="$CLAUDE_DIR/config/learning-system.json"

# 函数：打印成功消息
print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

# 函数：打印警告消息
print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

# 函数：打印错误消息
print_error() {
    echo -e "${RED}✗${NC} $1"
}

# 1. 检查 Claude Code 是否已安装
echo "检查 Claude Code CLI..."
if command -v claude &> /dev/null; then
    print_success "Claude Code CLI 已安装"
    claude --version
else
    print_error "Claude Code CLI 未安装"
    echo "请先安装 Claude Code: npm install -g @anthropic-ai/claude-code"
    exit 1
fi

# 2. 创建学习会话目录
echo ""
echo "创建学习会话目录..."
if [ ! -d "$LEARNING_DIR" ]; then
    mkdir -p "$LEARNING_DIR"
    print_success "创建目录: $LEARNING_DIR"
else
    print_warning "目录已存在: $LEARNING_DIR"
fi

# 3. 初始化当前主题文件
echo ""
echo "初始化会话管理文件..."
CURRENT_TOPIC_FILE="$LEARNING_DIR/current-topic.json"
if [ ! -f "$CURRENT_TOPIC_FILE" ]; then
    cat > "$CURRENT_TOPIC_FILE" << EOF
{
  "active_topic": null,
  "created_at": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "last_activity": null,
  "total_sessions": 0
}
EOF
    print_success "创建文件: current-topic.json"
else
    print_warning "文件已存在: current-topic.json"
fi

# 4. 创建配置目录结构
echo ""
echo "设置 Claude 配置目录..."
mkdir -p "$CLAUDE_DIR/commands"
mkdir -p "$CLAUDE_DIR/prompts"
mkdir -p "$CLAUDE_DIR/config"
print_success "Claude 配置目录已就绪"

# 5. 检查命令文件
echo ""
echo "检查学习命令文件..."
if [ -f "$CLAUDE_DIR/commands/learn-start.md" ] && [ -f "$CLAUDE_DIR/commands/learn-next.md" ]; then
    print_success "学习命令已配置"
else
    print_error "学习命令文件缺失"
    echo "请确保以下文件存在："
    echo "  - .claude/commands/learn-start.md"
    echo "  - .claude/commands/learn-next.md"
fi

# 6. 检查 Subagent Prompt
echo ""
echo "检查 Subagent Prompt..."
if [ -f "$CLAUDE_DIR/prompts/learning-guide-subagent.md" ]; then
    print_success "Learning Guide Subagent 已配置"
else
    print_error "Subagent Prompt 文件缺失"
    echo "请确保文件存在: .claude/prompts/learning-guide-subagent.md"
fi

# 7. 创建示例学习主题（可选）
echo ""
read -p "是否创建示例学习主题？(y/n): " create_example
if [ "$create_example" = "y" ]; then
    EXAMPLE_TOPIC="hello-world-learning"
    EXAMPLE_DIR="$LEARNING_DIR/$EXAMPLE_TOPIC"
    
    mkdir -p "$EXAMPLE_DIR"
    
    # 创建示例 roadmap.md
    cat > "$EXAMPLE_DIR/roadmap.md" << 'EOF'
# Hello World Learning - 示例学习主题

这是一个示例学习主题，用于测试学习系统。

## 学习步骤

1. **理解概念** - 15分钟
2. **实践操作** - 20分钟
3. **总结复习** - 10分钟
EOF
    
    # 创建示例 progress.json
    cat > "$EXAMPLE_DIR/progress.json" << EOF
{
  "topic": "Hello World Learning",
  "status": "pending",
  "current_step": 0,
  "total_steps": 3,
  "created_at": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
}
EOF
    
    print_success "创建示例学习主题: $EXAMPLE_TOPIC"
fi

# 8. 显示系统状态
echo ""
echo "========================================="
echo "📊 系统状态检查"
echo "========================================="

# 统计已有的学习主题
topic_count=$(find "$LEARNING_DIR" -maxdepth 1 -type d | wc -l)
topic_count=$((topic_count - 1))  # 减去父目录本身

echo "学习会话目录: $LEARNING_DIR"
echo "已有学习主题: $topic_count 个"
echo "配置文件位置: $CONFIG_FILE"

# 9. 显示快速开始指南
echo ""
echo "========================================="
echo "🎯 快速开始"
echo "========================================="
echo ""
echo "1. 开始新的学习主题："
echo "   ${GREEN}/learn-start \"你想学习的技术主题\"${NC}"
echo ""
echo "2. 继续学习进度："
echo "   ${GREEN}/learn-next${NC}"
echo ""
echo "3. 查看使用指南："
echo "   ${GREEN}查看 LEARN-COMMANDS-GUIDE.md${NC}"
echo ""
echo "========================================="
print_success "初始化完成！开始你的学习之旅吧 🚀"

# 10. 可选：设置别名
echo ""
read -p "是否设置命令别名？(y/n): " setup_alias
if [ "$setup_alias" = "y" ]; then
    # 检测 shell 类型
    if [ -n "$ZSH_VERSION" ]; then
        SHELL_RC="$HOME/.zshrc"
    elif [ -n "$BASH_VERSION" ]; then
        SHELL_RC="$HOME/.bashrc"
    else
        SHELL_RC="$HOME/.bashrc"
    fi
    
    # 添加别名
    echo "" >> "$SHELL_RC"
    echo "# Claude Code Learning System 别名" >> "$SHELL_RC"
    echo "alias learn-status='cat ~/learning-sessions/current-topic.json | python -m json.tool'" >> "$SHELL_RC"
    echo "alias learn-topics='ls -la ~/learning-sessions/'" >> "$SHELL_RC"
    echo "alias learn-log='find ~/learning-sessions -name \"learning-log.md\" -exec tail -n 20 {} \\;'" >> "$SHELL_RC"
    
    print_success "别名已添加到 $SHELL_RC"
    echo "请运行 'source $SHELL_RC' 或重新打开终端以生效"
fi

echo ""
echo "✨ 一切就绪！使用 /learn-start 开始学习吧！"