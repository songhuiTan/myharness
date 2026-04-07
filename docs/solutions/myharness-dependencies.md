# MyHarness v2 依赖安装指南

> 适用于新设备或新项目首次配置

---

## 前置条件

| 依赖 | 版本要求 | 检查命令 |
|------|---------|---------|
| Claude Code | ≥ 2.0 | `claude --version` |
| Bun | ≥ 1.0 | `bun --version` |
| Node.js | ≥ 18 | `node --version` |
| Git | ≥ 2.0 | `git --version` |

### 安装前置条件

```bash
# Bun（gstack 运行时依赖）
curl -fsSL https://bun.sh/install | bash

# Node.js（Bun 自带，也可单独安装）
# macOS:
brew install node

# Claude Code
npm install -g @anthropic-ai/claude-code
```

---

## 1. gstack（核心 Skill 框架）

gstack 提供 36+ 个内置 Skill，是 MyHarness 工作流的基础。

### 安装

```bash
# 克隆到 Claude Code skills 目录
git clone https://github.com/garrytan/gstack.git ~/.claude/skills/gstack

# 安装依赖
cd ~/.claude/skills/gstack && bun install
```

### 验证

```bash
~/.claude/skills/gstack/bin/gstack-update-check
# 期望输出: 版本号（如 0.15.14.0）或 UPGRADE_AVAILABLE
```

### 初始配置（可选但推荐）

```bash
# 启用遥测（匿名模式，帮助改进 gstack）
~/.claude/skills/gstack/bin/gstack-config set telemetry anonymous

# 启用主动建议（自动推荐合适的 skill）
~/.claude/skills/gstack/bin/gstack-config set proactive true
```

### 更新

```bash
cd ~/.claude/skills/gstack && git pull && bun install
# 或在 Claude Code 中运行 /gstack-upgrade
```

### gstack 内置 Skill 清单（MyHarness 使用的）

| Skill | 触发场景 | 用途 |
|-------|---------|------|
| `/office-hours` | 新功能需求、产品方向 | YC 风格 Office Hours，澄清需求和定位 |
| `/investigate` | bug、报错、"为什么不行" | 系统化根因分析 |
| `/autoplan` | 需要完整规划 | 一键跑完 CEO/设计/工程三轮审查 |
| `/plan-ceo-review` | 战略级变更 | CEO 视角的计划审查 |
| `/plan-design-review` | UI/UX 相关变更 | 设计师视角的计划审查 |
| `/plan-eng-review` | 架构、技术方案 | 工程经理视角的计划审查 |
| `/review` | 代码审查 | PR 级别的 diff 审查 |
| `/qa` | 功能测试 | 系统化 QA 测试 + 自动修 bug |
| `/ship` | 发布、创建 PR | 完整的发布工作流 |
| `/land-and-deploy` | 合并部署 | 合并 PR + CI + 部署验证 |
| `/canary` | 上线后监控 | 金丝雀发布监控 |
| `/cso` | 安全审查 | CSO 级别的安全审计 |
| `/retro` | 周回顾 | 工程团队回顾分析 |
| `/learn` | 查看学习记录 | 查看和管理 gstack 学到的知识 |

---

## 2. CE Plugin（Compound Engineering）

CE Plugin 提供 41 个 Skill，核心是 `/ce:work`（执行开发）和 `/ce:compound`（知识沉淀）。

### 安装

```bash
# 克隆仓库到 Claude Code skills 目录
git clone https://github.com/EveryInc/compound-engineering-plugin.git ~/.claude/skills/compound-engineering

# 安装依赖
cd ~/.claude/skills/compound-engineering && bun install
```

### 创建 Skill 符号链接（关键步骤）

CE Plugin 是一个多插件仓库，实际的 skills 埋在 `plugins/compound-engineering/skills/` 下。
Claude Code 只扫描 `~/.claude/skills/<name>/SKILL.md` 一级目录，所以需要创建符号链接：

```bash
cd ~/.claude/skills
for skill_dir in compound-engineering/plugins/compound-engineering/skills/ce-*/; do
  skill_name=$(basename "$skill_dir")
  if [ ! -e "$skill_name" ]; then
    ln -s "$PWD/$skill_dir" "$skill_name"
    echo "linked: $skill_name"
  fi
done
```

### 验证

```bash
# 检查符号链接
ls -la ~/.claude/skills/ce-work/SKILL.md
ls -la ~/.claude/skills/ce-plan/SKILL.md
ls -la ~/.claude/skills/ce-review/SKILL.md
ls -la ~/.claude/skills/ce-compound/SKILL.md

# 在 Claude Code 中测试
# 输入 /ce:work 应该能看到 skill 提示
```

### 更新

```bash
cd ~/.claude/skills/compound-engineering && git pull && bun install
# 符号链接不需要重建
```

### CE Skill 清单（MyHarness 使用的）

| Skill | 触发场景 | 用途 |
|-------|---------|------|
| `/ce:brainstorm` | 需求不清晰、探索方案 | 协作式需求探索和方案讨论 |
| `/ce:plan` | 需要制定计划 | 创建结构化多步执行计划 |
| `/ce:work` | 开始写代码 | 执行开发任务，保持质量 |
| `/ce:review` | 代码审查 | 多角色分层代码审查 |
| `/ce:compound` | 解决了复杂问题 | 沉淀知识到项目记忆 |
| `/ce:ideate` | 想改进项目 | 生成和评估改进想法 |

---

## 3. MyHarness 项目配置

### 初始化新项目

```bash
# 在目标项目中运行
/path/to/myharness/scripts/harness-init.sh /path/to/target-project
```

这个脚本会：
- 创建 `.claude/skills/`、`.claude/commands/`、`.claude/agents/` 目录
- 复制核心 Skills（sprint、hotfix、harness-init）
- 复制核心 Commands（sprint、hotfix、sprint-status、harness-init）
- 复制核心 Agents（sprint-planner、quality-gate）
- 复制 `.claude/settings.json`（包含 Hooks 配置）
- 复制 `CLAUDE.md`（工作流引擎规则）
- 创建 `docs/progress/` 进度文件
- 创建 `docs/solutions/patterns/` 知识目录
- 验证安装完整性

### 手动初始化

如果不想用脚本，最小化配置只需要 2 个文件：

```bash
# 1. CLAUDE.md（工作流规则）
cp /path/to/myharness/CLAUDE.md /target-project/CLAUDE.md

# 2. .claude/settings.json（Hooks 配置）
mkdir -p /target-project/.claude
cp /path/to/myharness/.claude/settings.json /target-project/.claude/settings.json
```

---

## 完整安装验证清单

```bash
echo "=== 1. 前置条件 ==="
echo "Claude Code: $(claude --version 2>/dev/null || echo 'MISSING')"
echo "Bun: $(bun --version 2>/dev/null || echo 'MISSING')"
echo "Node: $(node --version 2>/dev/null || echo 'MISSING')"
echo "Git: $(git --version 2>/dev/null || echo 'MISSING')"

echo ""
echo "=== 2. gstack ==="
test -d ~/.claude/skills/gstack && echo "gstack: INSTALLED" || echo "gstack: MISSING"
~/.claude/skills/gstack/bin/gstack-update-check 2>/dev/null || true

echo ""
echo "=== 3. CE Plugin ==="
test -d ~/.claude/skills/compound-engineering && echo "CE repo: INSTALLED" || echo "CE repo: MISSING"

echo ""
echo "=== 4. CE Skill 符号链接 ==="
for s in ce-work ce-plan ce-review ce-compound ce-brainstorm ce-ideate; do
  test -f ~/.claude/skills/$s/SKILL.md && echo "  $s: OK" || echo "  $s: MISSING"
done

echo ""
echo "=== 5. 项目配置 ==="
PROJECT_DIR=$(pwd)
test -f "$PROJECT_DIR/CLAUDE.md" && echo "CLAUDE.md: OK" || echo "CLAUDE.md: MISSING"
test -f "$PROJECT_DIR/.claude/settings.json" && echo "settings.json: OK" || echo "settings.json: MISSING"
test -f "$PROJECT_DIR/docs/progress/current-sprint.md" && echo "current-sprint.md: OK" || echo "current-sprint.md: MISSING"
test -f "$PROJECT_DIR/docs/progress/session-bridge.md" && echo "session-bridge.md: OK" || echo "session-bridge.md: MISSING"
```

所有项显示 OK 即安装完成。

---

## 参考链接

- gstack: https://github.com/garrytan/gstack
- CE Plugin: https://github.com/EveryInc/compound-engineering-plugin
- Claude Code: https://docs.anthropic.com/en/docs/claude-code
- Bun: https://bun.sh
