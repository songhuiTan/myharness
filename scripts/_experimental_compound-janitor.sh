#!/usr/bin/env bash
# MyHarness — Compound Janitor 脚本
# 扫描今日 git 变更，生成 compound 候选列表
# 用法：./compound-janitor.sh [--auto]

set -e

AUTO_MODE="${1:-}"
TODAY=$(date +%Y-%m-%d)
REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null || echo ".")

echo "=== Compound Janitor — $TODAY ==="
echo ""

# 1. 今日 commits
echo "## 今日 Commits"
echo ""
git log --since="today" --oneline --stat 2>/dev/null || echo "（无 git 仓库或无今日提交）"
echo ""

# 2. 分析变更统计
echo "## 变更统计"
echo ""
STATS=$(git diff --shortstat HEAD@{today}..HEAD 2>/dev/null || echo "0 files changed")
echo "  $STATS"
echo ""

# 3. 按文件类型分类
echo "## 变更分类"
echo ""

# 统计变更文件数和行数
CHANGED_FILES=$(git diff --name-only HEAD@{today}..HEAD 2>/dev/null || true)
if [ -z "$CHANGED_FILES" ]; then
    echo "  今日无代码变更。"
    echo ""
    echo "=== 无需 Compound ==="
    exit 0
fi

TOTAL_FILES=$(echo "$CHANGED_FILES" | wc -l | tr -d ' ')
TOTAL_LINES=$(git diff --stat HEAD@{today}..HEAD 2>/dev/null | tail -1 | grep -o '[0-9]* insertion' | grep -o '[0-9]*' || echo "0")

# 按类型评分
HIGH_VALUE=0
MEDIUM_VALUE=0
LOW_VALUE=0

echo "  评分中..."
echo ""

for file in $CHANGED_FILES; do
    # 获取文件变更行数
    LINES=$(git diff HEAD@{today}..HEAD -- "$file" 2>/dev/null | grep '^[+-]' | grep -v '^[+-][+-][+-]' | wc -l | tr -d ' ')

    SCORE="⭐"
    CATEGORY="低价值"

    # 高价值信号
    if echo "$file" | grep -qE '\.(ts|tsx|js|jsx|py|go|rs|java)$'; then
        if [ "$LINES" -gt 50 ]; then
            SCORE="⭐⭐⭐"
            CATEGORY="高价值"
            ((HIGH_VALUE++))
        elif [ "$LINES" -gt 20 ]; then
            SCORE="⭐⭐"
            CATEGORY="中等"
            ((MEDIUM_VALUE++))
        else
            ((LOW_VALUE++))
        fi
    elif echo "$file" | grep -qE '\.(css|scss|md|json|yaml|yml)$'; then
        ((LOW_VALUE++))
        SCORE="⭐"
        CATEGORY="低价值"
    elif echo "$file" | grep -qE '\.(test|spec)\.'; then
        ((LOW_VALUE++))
        SCORE="⭐"
        CATEGORY="测试变更"
    else
        ((LOW_VALUE++))
    fi

    echo "  $SCORE [$CATEGORY] $file (+$LINES 行)"
done

echo ""
echo "## 评分汇总"
echo "  ⭐⭐⭐ 高价值（推荐 compound）：$HIGH_VALUE"
echo "  ⭐⭐   中等（视情况）：$MEDIUM_VALUE"
echo "  ⭐     低价值（跳过）：$LOW_VALUE"
echo ""

# 4. 检查现有知识库
echo "## 知识库状态"
SOLUTIONS_DIR="$REPO_ROOT/docs/solutions"
if [ -d "$SOLUTIONS_DIR" ]; then
    TOTAL_DOCS=$(find "$SOLUTIONS_DIR" -name "*.md" ! -name "critical-patterns.md" | wc -l | tr -d ' ')
    CRITICAL=$(test -f "$SOLUTIONS_DIR/patterns/critical-patterns.md" && grep -c "^## " "$SOLUTIONS_DIR/patterns/critical-patterns.md" || echo "0")
    echo "  总文档数：$TOTAL_DOCS"
    echo "  关键模式数：$CRITICAL"
else
    echo "  知识库尚未初始化。运行 /harness-init 先初始化。"
fi

echo ""

# 5. 建议
if [ "$HIGH_VALUE" -gt 0 ]; then
    echo "=== 建议 ==="
    echo ""
    echo "发现 $HIGH_VALUE 个高价值变更，建议执行 compound。"
    echo ""
    if [ "$AUTO_MODE" = "--auto" ]; then
        echo "自动模式：在 Claude Code 中执行 /compound-janitor"
    else
        echo "请在 Claude Code 中执行："
        echo "  /compound-janitor"
    fi
else
    echo "=== 今日无需 Compound ==="
    echo ""
    echo "所有变更均为低价值，跳过知识沉淀。"
fi
