#!/usr/bin/env bash
# MyHarness v2 — 项目初始化脚本
# 用法：将 myharness 复制到目标项目并初始化目录结构

set -e

MYHARNESS_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET_DIR="${1:-.}"
SRC_SKILLS="$MYHARNESS_DIR/.claude/skills"
SRC_COMMANDS="$MYHARNESS_DIR/.claude/commands"
SRC_AGENTS="$MYHARNESS_DIR/.claude/agents"
SRC_CLAUDE_MD="$MYHARNESS_DIR/CLAUDE.md"
SRC_SETTINGS="$MYHARNESS_DIR/.claude/settings.json"

echo "=== MyHarness v2 项目初始化 ==="
echo ""

# 1. 创建目标目录结构
echo "创建目录结构..."
mkdir -p "$TARGET_DIR/docs/progress"
mkdir -p "$TARGET_DIR/docs/solutions/patterns"
mkdir -p "$TARGET_DIR/plans"
mkdir -p "$TARGET_DIR/scripts"
mkdir -p "$TARGET_DIR/.claude/skills/_experimental"
mkdir -p "$TARGET_DIR/.claude/commands/_experimental"
mkdir -p "$TARGET_DIR/.claude/agents/_experimental"

# 2. 复制核心 Skills
echo "复制核心 Skills..."
cp -r "$SRC_SKILLS/sprint" "$TARGET_DIR/.claude/skills/" 2>/dev/null
cp -r "$SRC_SKILLS/hotfix" "$TARGET_DIR/.claude/skills/" 2>/dev/null
cp -r "$SRC_SKILLS/harness-init" "$TARGET_DIR/.claude/skills/" 2>/dev/null

# 3. 复制实验性 Skills
echo "复制实验性 Skills..."
cp -r "$SRC_SKILLS/_experimental/"* "$TARGET_DIR/.claude/skills/_experimental/" 2>/dev/null || true

# 4. 复制 Commands
echo "复制 Commands..."
cp "$SRC_COMMANDS/sprint.md" "$TARGET_DIR/.claude/commands/" 2>/dev/null
cp "$SRC_COMMANDS/hotfix.md" "$TARGET_DIR/.claude/commands/" 2>/dev/null
cp "$SRC_COMMANDS/sprint-status.md" "$TARGET_DIR/.claude/commands/" 2>/dev/null
cp "$SRC_COMMANDS/harness-init.md" "$TARGET_DIR/.claude/commands/" 2>/dev/null
cp -r "$SRC_COMMANDS/_experimental/"* "$TARGET_DIR/.claude/commands/_experimental/" 2>/dev/null || true

# 5. 复制 Agents
echo "复制 Agents..."
cp "$SRC_AGENTS/sprint-planner.md" "$TARGET_DIR/.claude/agents/" 2>/dev/null
cp "$SRC_AGENTS/quality-gate.md" "$TARGET_DIR/.claude/agents/" 2>/dev/null
cp -r "$SRC_AGENTS/_experimental/"* "$TARGET_DIR/.claude/agents/_experimental/" 2>/dev/null || true

# 6. 复制 CLAUDE.md（不覆盖已有文件）
if [ -f "$TARGET_DIR/CLAUDE.md" ]; then
    echo "CLAUDE.md 已存在，跳过（不覆盖）。请手动合并。"
else
    echo "复制 CLAUDE.md..."
    cp "$SRC_CLAUDE_MD" "$TARGET_DIR/CLAUDE.md"
fi

# 7. 复制 .claude/settings.json（包含 hooks 配置）
if [ -f "$TARGET_DIR/.claude/settings.json" ]; then
    echo "settings.json 已存在，跳过（不覆盖）。"
else
    echo "复制 settings.json..."
    mkdir -p "$TARGET_DIR/.claude"
    cp "$SRC_SETTINGS" "$TARGET_DIR/.claude/settings.json"
fi

# 8. 创建初始进度文件
echo "创建进度文件..."

if [ ! -f "$TARGET_DIR/docs/progress/current-sprint.md" ]; then
    cat > "$TARGET_DIR/docs/progress/current-sprint.md" << 'SPRINT_EOF'
---
sprint_id: none
status: IDLE
created: placeholder
updated: placeholder
title: ""
type: none
---

IDLE — 无活跃 Sprint
SPRINT_EOF
fi

if [ ! -f "$TARGET_DIR/docs/progress/session-bridge.md" ]; then
    cat > "$TARGET_DIR/docs/progress/session-bridge.md" << 'BRIDGE_EOF'
新项目，尚无交接内容。首次使用时请选择工作流：
- 新功能开发 → /sprint
- Bug 修复 → /hotfix
BRIDGE_EOF
fi

if [ ! -f "$TARGET_DIR/docs/solutions/patterns/critical-patterns.md" ]; then
    cat > "$TARGET_DIR/docs/solutions/patterns/critical-patterns.md" << 'PATTERNS_EOF'
# 关键模式

> 同一类问题出现 3 次以上时，自动记录于此。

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
        echo "  OK $1"
        ((PASS++))
    else
        echo "  MISSING $1"
        ((FAIL++))
    fi
}

check "$TARGET_DIR/CLAUDE.md"
check "$TARGET_DIR/.claude/settings.json"
check "$TARGET_DIR/.claude/skills/sprint/SKILL.md"
check "$TARGET_DIR/.claude/skills/hotfix/SKILL.md"
check "$TARGET_DIR/.claude/skills/harness-init/SKILL.md"
check "$TARGET_DIR/.claude/commands/sprint.md"
check "$TARGET_DIR/.claude/commands/hotfix.md"
check "$TARGET_DIR/docs/progress/current-sprint.md"
check "$TARGET_DIR/docs/progress/session-bridge.md"

echo ""
echo "=== 结果：$PASS 通过, $FAIL 失败 ==="

if [ $FAIL -eq 0 ]; then
    echo ""
    echo "Harness v2 初始化完成！"
    echo ""
    echo "下一步："
    echo "  1. 在 Claude Code 中打开此项目"
    echo "  2. 运行 /sprint 开始第一个 Sprint"
else
    echo ""
    echo "有 $FAIL 个文件缺失，请检查上方输出。"
    exit 1
fi
