#!/usr/bin/env bash
# MyHarness — 项目初始化脚本
# 用法：将 myharness 复制到目标项目并初始化目录结构

set -e

MYHARNESS_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET_DIR="${1:-.}"
SRC_SKILLS="$MYHARNESS_DIR/.claude/skills"
SRC_COMMANDS="$MYHARNESS_DIR/.claude/commands"
SRC_AGENTS="$MYHARNESS_DIR/.claude/agents"
SRC_HOOKS="$MYHARNESS_DIR/.claude/hooks"
SRC_CLAUDE_MD="$MYHARNESS_DIR/CLAUDE.md"
SRC_SETTINGS="$MYHARNESS_DIR/settings.json"

echo "=== MyHarness 项目初始化 ==="
echo ""

# 1. 创建目标目录结构
echo "📁 创建目录结构..."
mkdir -p "$TARGET_DIR/docs/progress"
mkdir -p "$TARGET_DIR/docs/solutions/"{build-errors,test-failures,runtime-errors,performance-issues,database-issues,security-issues,ui-bugs,integration-issues,logic-errors,patterns}
mkdir -p "$TARGET_DIR/plans"
mkdir -p "$TARGET_DIR/scripts"
mkdir -p "$TARGET_DIR/.claude/skills"
mkdir -p "$TARGET_DIR/.claude/commands"
mkdir -p "$TARGET_DIR/.claude/agents"
mkdir -p "$TARGET_DIR/.claude/hooks"

# 2. 复制 Skills
echo "📋 复制 Skills..."
cp -r "$SRC_SKILLS"/* "$TARGET_DIR/.claude/skills/" 2>/dev/null

# 3. 复制 Commands
echo "📋 复制 Commands..."
cp -r "$SRC_COMMANDS"/* "$TARGET_DIR/.claude/commands/" 2>/dev/null

# 4. 复制 Agents
echo "📋 复制 Agents..."
cp -r "$SRC_AGENTS"/* "$TARGET_DIR/.claude/agents/" 2>/dev/null

# 5. 复制 Hooks
echo "📋 复制 Hooks..."
cp -r "$SRC_HOOKS"/* "$TARGET_DIR/.claude/hooks/" 2>/dev/null

# 6. 复制 CLAUDE.md（不覆盖已有文件）
if [ -f "$TARGET_DIR/CLAUDE.md" ]; then
    echo "⚠️  CLAUDE.md 已存在，跳过（不覆盖）。请手动合并。"
else
    echo "📋 复制 CLAUDE.md..."
    cp "$SRC_CLAUDE_MD" "$TARGET_DIR/CLAUDE.md"
fi

# 7. 复制 settings.json（不覆盖已有文件）
if [ -f "$TARGET_DIR/settings.json" ]; then
    echo "⚠️  settings.json 已存在，跳过（不覆盖）。"
else
    echo "📋 复制 settings.json..."
    cp "$SRC_SETTINGS" "$TARGET_DIR/settings.json"
fi

# 8. 创建初始进度文件
echo "📝 创建进度文件..."

if [ ! -f "$TARGET_DIR/docs/progress/current-sprint.md" ]; then
    cat > "$TARGET_DIR/docs/progress/current-sprint.md" << 'SPRINT_EOF'
---
sprint_id: none
status: IDLE
created: $(date +%Y-%m-%d)
updated: $(date +%Y-%m-%d)
title: ""
type: none
---

## 当前阶段

IDLE — 无活跃 Sprint

## 已完成的步骤

（无）

## 关键决策记录

（无）

## 阻塞问题

（无）
SPRINT_EOF
fi

if [ ! -f "$TARGET_DIR/docs/progress/session-bridge.md" ]; then
    cat > "$TARGET_DIR/docs/progress/session-bridge.md" << 'BRIDGE_EOF'
---
last_session: $(date +%Y-%m-%dT%H:%M:%S)
next_phase: none
pending_items: []
---

## 上一班交接

### 说明
这是新项目，尚无交接内容。首次使用时请选择工作流：
- 新功能开发 → /sprint
- Bug 修复 → /hotfix
- 整理知识 → /compound-janitor
BRIDGE_EOF
fi

if [ ! -f "$TARGET_DIR/docs/solutions/patterns/critical-patterns.md" ]; then
    cat > "$TARGET_DIR/docs/solutions/patterns/critical-patterns.md" << 'PATTERNS_EOF'
# 关键模式

> 同一类问题出现 3 次以上时，自动记录于此。
> 最后更新：$(date +%Y-%m-%d)

（暂无关键模式）
PATTERNS_EOF
fi

# 9. 验证安装
echo ""
echo "=== 验证安装 ==="
PASS=0
FAIL=0

check() {
    if [ -e "$1" ]; then
        echo "  ✅ $1"
        ((PASS++))
    else
        echo "  ❌ $1"
        ((FAIL++))
    fi
}

check "$TARGET_DIR/CLAUDE.md"
check "$TARGET_DIR/.claude/skills/sprint/SKILL.md"
check "$TARGET_DIR/.claude/skills/hotfix/SKILL.md"
check "$TARGET_DIR/.claude/skills/compound-janitor/SKILL.md"
check "$TARGET_DIR/.claude/skills/harness-init/SKILL.md"
check "$TARGET_DIR/.claude/commands/sprint.md"
check "$TARGET_DIR/.claude/commands/hotfix.md"
check "$TARGET_DIR/.claude/hooks/hooks.json"
check "$TARGET_DIR/docs/progress/current-sprint.md"
check "$TARGET_DIR/docs/progress/session-bridge.md"
check "$TARGET_DIR/docs/solutions/patterns/critical-patterns.md"

echo ""
echo "=== 结果：$PASS 通过, $FAIL 失败 ==="

if [ $FAIL -eq 0 ]; then
    echo ""
    echo "🎉 Harness 初始化完成！"
    echo ""
    echo "下一步："
    echo "  1. 在 Claude Code 中打开此项目"
    echo "  2. 运行 /harness-init 验证框架安装"
    echo "  3. 运行 /sprint 开始第一个 Sprint"
else
    echo ""
    echo "⚠️  有 $FAIL 个文件缺失，请检查上方输出。"
    exit 1
fi
