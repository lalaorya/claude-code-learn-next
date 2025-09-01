#!/bin/bash

# claude-code-learn-next 卸载脚本
# 安全地移除学习系统和相关数据

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 默认路径
DEFAULT_LEARNING_PATH="$HOME/learning-sessions"
CLAUDE_CONFIG_DIR="$HOME/.claude"

# 显示帮助信息
show_help() {
    cat << EOF
Usage: $0 [OPTIONS]

claude-code-learn-next 卸载脚本

OPTIONS:
    --keep-data         保留学习数据，只移除命令和配置
    --force            跳过所有确认提示
    -h, --help         显示此帮助信息

EXAMPLES:
    # 完全卸载（会提示确认）
    $0

    # 保留学习数据
    $0 --keep-data

    # 强制卸载，不提示确认
    $0 --force

EOF
}

# 解析命令行参数
KEEP_DATA=false
FORCE_MODE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --keep-data)
            KEEP_DATA=true
            shift
            ;;
        --force)
            FORCE_MODE=true
            shift
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            echo -e "${RED}未知参数: $1${NC}"
            show_help
            exit 1
            ;;
    esac
done

echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║    claude-code-learn-next 卸载程序        ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
echo ""

# 检查安装状态
echo -e "${YELLOW}→ 检查安装状态...${NC}"

COMMANDS_EXIST=false
CONFIG_EXISTS=false
DATA_EXISTS=false

# 检查命令文件
if [ -d "$CLAUDE_CONFIG_DIR/commands" ] && [ -f "$CLAUDE_CONFIG_DIR/commands/learn-start.md" ]; then
    COMMANDS_EXIST=true
    echo -e "  ✓ 找到学习命令"
fi

# 检查配置文件
if [ -f "$CLAUDE_CONFIG_DIR/config/learning-system.json" ]; then
    CONFIG_EXISTS=true
    echo -e "  ✓ 找到配置文件"
fi

# 检查学习数据
LEARNING_PATHS=()

# 检查默认路径
if [ -d "$DEFAULT_LEARNING_PATH" ]; then
    LEARNING_PATHS+=("$DEFAULT_LEARNING_PATH")
fi

# 检查环境变量路径
if [ -n "$LEARNING_SESSIONS_PATH" ] && [ -d "$LEARNING_SESSIONS_PATH" ]; then
    LEARNING_PATHS+=("$LEARNING_SESSIONS_PATH")
fi

# 检查可能的其他路径
if [ -f "$CLAUDE_CONFIG_DIR/config/learning-system.json" ]; then
    # 尝试从配置文件读取自定义路径（如果可能）
    if command -v python3 &> /dev/null; then
        CUSTOM_PATH=$(python3 -c "
import json
import os
try:
    with open('$CLAUDE_CONFIG_DIR/config/learning-system.json', 'r') as f:
        config = json.load(f)
    path = config.get('learning_sessions_path', '')
    if path and os.path.exists(os.path.expanduser(path)):
        print(os.path.expanduser(path))
except:
    pass
" 2>/dev/null)
        
        if [ -n "$CUSTOM_PATH" ] && [[ ! " ${LEARNING_PATHS[@]} " =~ " $CUSTOM_PATH " ]]; then
            LEARNING_PATHS+=("$CUSTOM_PATH")
        fi
    fi
fi

if [ ${#LEARNING_PATHS[@]} -gt 0 ]; then
    DATA_EXISTS=true
    echo -e "  ✓ 找到学习数据:"
    for path in "${LEARNING_PATHS[@]}"; do
        echo -e "    • $path"
    done
fi

# 如果没有找到任何安装文件
if [ "$COMMANDS_EXIST" = false ] && [ "$CONFIG_EXISTS" = false ] && [ "$DATA_EXISTS" = false ]; then
    echo -e "${GREEN}✅ 系统未安装或已完全卸载${NC}"
    exit 0
fi

echo ""

# 显示将要删除的内容
echo -e "${YELLOW}将要移除以下内容:${NC}"

if [ "$COMMANDS_EXIST" = true ]; then
    echo -e "  ${RED}✗${NC} 学习命令:"
    echo -e "    • $CLAUDE_CONFIG_DIR/commands/learn-start.md"
    echo -e "    • $CLAUDE_CONFIG_DIR/commands/learn-next.md"
fi

if [ "$CONFIG_EXISTS" = true ]; then
    echo -e "  ${RED}✗${NC} 配置文件:"
    echo -e "    • $CLAUDE_CONFIG_DIR/config/learning-system.json"
    echo -e "    • $CLAUDE_CONFIG_DIR/prompts/learning-guide-subagent.md"
    echo -e "    • $CLAUDE_CONFIG_DIR/templates/"
fi

if [ "$DATA_EXISTS" = true ] && [ "$KEEP_DATA" = false ]; then
    echo -e "  ${RED}✗${NC} 学习数据:"
    for path in "${LEARNING_PATHS[@]}"; do
        echo -e "    • $path"
    done
    echo -e "    ${YELLOW}⚠️  包含所有学习进度和记录${NC}"
elif [ "$DATA_EXISTS" = true ] && [ "$KEEP_DATA" = true ]; then
    echo -e "  ${GREEN}✓${NC} 学习数据: 将保留"
    for path in "${LEARNING_PATHS[@]}"; do
        echo -e "    • $path"
    done
fi

echo ""

# 确认卸载
if [ "$FORCE_MODE" = false ]; then
    if [ "$KEEP_DATA" = false ] && [ "$DATA_EXISTS" = true ]; then
        echo -e "${RED}⚠️  警告: 这将删除所有学习数据，包括进度和记录！${NC}"
        echo -e "${YELLOW}如果只想移除程序但保留数据，请使用 --keep-data 选项${NC}"
        echo ""
    fi
    
    read -p "确定要继续卸载吗？ [y/N]: " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${BLUE}卸载已取消${NC}"
        exit 0
    fi
fi

# 开始卸载
echo -e "${YELLOW}→ 正在卸载...${NC}"

# 移除命令文件
if [ "$COMMANDS_EXIST" = true ]; then
    echo -e "  移除学习命令..."
    rm -f "$CLAUDE_CONFIG_DIR/commands/learn-start.md"
    rm -f "$CLAUDE_CONFIG_DIR/commands/learn-next.md"
    
    # 如果commands目录为空，删除它
    if [ -d "$CLAUDE_CONFIG_DIR/commands" ] && [ -z "$(ls -A $CLAUDE_CONFIG_DIR/commands)" ]; then
        rmdir "$CLAUDE_CONFIG_DIR/commands"
    fi
fi

# 移除配置和模板文件
if [ "$CONFIG_EXISTS" = true ]; then
    echo -e "  移除配置文件..."
    rm -f "$CLAUDE_CONFIG_DIR/config/learning-system.json"
    rm -f "$CLAUDE_CONFIG_DIR/prompts/learning-guide-subagent.md"
    
    # 移除模板文件
    if [ -d "$CLAUDE_CONFIG_DIR/templates" ]; then
        rm -f "$CLAUDE_CONFIG_DIR/templates/programming-language-template.yaml"
        rm -f "$CLAUDE_CONFIG_DIR/templates/framework-template.yaml" 
        rm -f "$CLAUDE_CONFIG_DIR/templates/system-design-template.yaml"
        
        # 如果templates目录为空，删除它
        if [ -z "$(ls -A $CLAUDE_CONFIG_DIR/templates)" ]; then
            rmdir "$CLAUDE_CONFIG_DIR/templates"
        fi
    fi
    
    # 清理空目录
    if [ -d "$CLAUDE_CONFIG_DIR/config" ] && [ -z "$(ls -A $CLAUDE_CONFIG_DIR/config)" ]; then
        rmdir "$CLAUDE_CONFIG_DIR/config"
    fi
    
    if [ -d "$CLAUDE_CONFIG_DIR/prompts" ] && [ -z "$(ls -A $CLAUDE_CONFIG_DIR/prompts)" ]; then
        rmdir "$CLAUDE_CONFIG_DIR/prompts"
    fi
fi

# 移除学习数据（如果不保留）
if [ "$DATA_EXISTS" = true ] && [ "$KEEP_DATA" = false ]; then
    echo -e "  移除学习数据..."
    for path in "${LEARNING_PATHS[@]}"; do
        if [ -d "$path" ]; then
            echo -e "    删除 $path"
            rm -rf "$path"
        fi
    done
fi

# 清理环境变量（从shell配置文件中移除）
echo -e "  清理环境变量..."
SHELL_RC=""
if [ -f "$HOME/.zshrc" ]; then
    SHELL_RC="$HOME/.zshrc"
elif [ -f "$HOME/.bashrc" ]; then
    SHELL_RC="$HOME/.bashrc"
fi

if [ -n "$SHELL_RC" ]; then
    # 创建临时文件，移除相关的环境变量设置
    if grep -q "claude-code-learn-next\|LEARNING_SESSIONS_PATH\|learn-start\|learn-next" "$SHELL_RC"; then
        # 创建备份
        cp "$SHELL_RC" "$SHELL_RC.backup.$(date +%Y%m%d_%H%M%S)"
        
        # 移除相关行
        sed -i.tmp '/# claude-code-learn-next/d' "$SHELL_RC"
        sed -i.tmp '/LEARNING_SESSIONS_PATH/d' "$SHELL_RC"
        sed -i.tmp '/alias.*learn-/d' "$SHELL_RC"
        rm -f "$SHELL_RC.tmp"
        
        echo -e "    已清理 $SHELL_RC (已备份)"
    fi
fi

# 显示卸载结果
echo ""
echo -e "${GREEN}╔════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║            卸载完成！                      ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${BLUE}卸载摘要：${NC}"
if [ "$COMMANDS_EXIST" = true ]; then
    echo -e "  ${GREEN}✓${NC} 学习命令已移除"
fi
if [ "$CONFIG_EXISTS" = true ]; then
    echo -e "  ${GREEN}✓${NC} 配置文件已移除"
fi
if [ "$DATA_EXISTS" = true ]; then
    if [ "$KEEP_DATA" = false ]; then
        echo -e "  ${GREEN}✓${NC} 学习数据已删除"
    else
        echo -e "  ${YELLOW}→${NC} 学习数据已保留"
    fi
fi

echo ""

if [ "$KEEP_DATA" = true ] && [ "$DATA_EXISTS" = true ]; then
    echo -e "${YELLOW}注意：${NC}"
    echo -e "  学习数据已保留在以下位置："
    for path in "${LEARNING_PATHS[@]}"; do
        echo -e "    • $path"
    done
    echo -e "  如需完全清理，请手动删除这些目录"
    echo ""
fi

echo -e "${BLUE}其他提醒：${NC}"
echo -e "  • 重新打开终端以确保环境变量更改生效"
echo -e "  • 如需重新安装，请运行: ./scripts/init-learning-system.sh"

if [ -n "$SHELL_RC" ] && [ -f "$SHELL_RC.backup."* ]; then
    echo -e "  • Shell配置备份保存在: $SHELL_RC.backup.*"
fi

echo ""
echo -e "${GREEN}感谢使用 claude-code-learn-next！${NC}"