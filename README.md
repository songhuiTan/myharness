# MyHarness

> gstack + Compound Engineering + OpenSpace + oh-my-openagent 并行编排工作流引擎
> 让 Claude Code 自动遵循专业工程流程，支持并行执行，并在使用中持续进化

---

## 一、构建思路：从"说明书"到"引擎"到"自进化"

### 1.1 起点：一份好的参考文档

项目始于一个 Obsidian 笔记——`gstack+CE组合工作流方案-2026-04-06.md`。这份文档做对了一件事：**说清了 gstack 和 CE 各自该做什么**。

```
gstack → "做不做"（产品决策）+ "测得真"（浏览器 QA）
CE     → "怎么做"（深度规划）+ "做得好不好"（多 agent 审查）+ "记住"（知识沉淀）
```

但这份文档是**给人看的说明书**，不是给 Claude Code 执行的引擎。

### 1.2 转折：OpenHarness 带来架构基准

通过研究 OpenHarness (HKUDS) 的源码，我们获得了关键认知——**Agent Harness 的完整架构应该是 10 个子系统**：

```
  感知层            决策层             执行层

  prompts          engine            tools (43+)
  (系统提示词)      (Agent Loop)      (文件/搜索/Web/MCP)

  skills           permissions       tasks
  (按需知识加载)    (安全边界)         (后台任务)

  memory           hooks             coordinator
  (跨session记忆)  (生命周期钩子)     (多Agent协调)

  config           commands          plugins
  (配置)           (命令系统)         (扩展生态)
```

用这 10 个子系统对照发现 5 个核心差距：CLAUDE.md 只有命令列表、没有自定义 Skill、没有 Hooks、没有 Session 桥接、没有自动化脚本。

### 1.3 进化：OpenSpace 带来自进化能力

第一版 MyHarness 完成后，我们研究了 OpenSpace (HKUDS)——一个**自进化 Skill 引擎**。它提出了三个我们之前没有想到的问题：

1. **Skill 应该是活的**——为什么 SKILL.md 写好了就不变了？
2. **每次使用都应该产生反馈**——skill 被选中但没起作用，应该修复
3. **好的工作流模式应该被捕获**——发现了一个可复用的模式？变成新 skill

OpenSpace 的核心创新是三种进化模式：

| 模式 | 含义 | 触发信号 |
|------|------|---------|
| **FIX** | 修复现有 skill | skill 被选中但没起作用 |
| **DERIVED** | 从已有 skill 组合出新的 | 多个 skill 经常连续使用 |
| **CAPTURED** | 捕获全新的可复用模式 | 发现了没有 skill 覆盖的新工作流 |

以及三个进化触发器：
- 触发器 1：执行后分析（每次执行后自动分析技能是否有效）
- 触发器 2：工具退化检测（某工具成功率下降时触发）
- 触发器 3：周期性指标检查（每 5 次执行检查一次整体质量）

### 1.4 三个阶段的设计决策

**阶段一决策（基于 OpenHarness）：**

| 决策 | 思路 |
|------|------|
| CLAUDE.md 是引擎指令 | 编码"在什么条件下做什么"，而非"有什么可以用" |
| 状态机 + 质量关卡 | 7 态单向流转 + 4 个 GATE |
| Session 桥接协议 | current-sprint.md（持久状态）+ session-bridge.md（交接文件） |
| Compound Janitor 筛选 | 按变更量评分，只 compound 高价值 session |
| Skill 编码完整工作流 | 触发条件 → 前置检查 → 决策树 → 完成标志 → 错误恢复 |

**阶段二决策（基于 OpenSpace）：**

| 决策 | 思路 |
|------|------|
| Skill 自进化 | 每次 Sprint COMPOUND 阶段不仅沉淀知识，还分析 skill 效果 |
| 质量指标跟踪 | applied_rate / completion_rate / effective_rate / fallback_rate |
| 谱系追踪 | .lineage.json 记录 skill 的版本演进历史 |
| 安全审查 | regex 规则检查恶意模式，新建/修改 skill 时自动触发 |
| 双层知识体系 | CE compound 管"问题怎么解决"，skill-evolution 管"工作流怎么优化" |

**阶段三决策（基于 oh-my-openagent）：**

| 决策 | 思路 |
|------|------|
| Ultrawork 并行编排 | 需求自动分解为 Wave，多 Agent 并行执行 |
| 熔断器保护 | 连续无进展/超时/调用过多自动取消，防止失控 |
| 任务路由 | 按类别（research/implementation/review 等）选择最优 Agent |
| Spawn 限制 | 最大 3 层嵌套 + 15 子任务/需求，防止资源耗尽 |
| 并行任务跟踪 | parallel-tasks.md 记录所有并行执行状态和结果 |
| 4 种并行模式 | Wave 并行 / 两阶段 / 扇出审查 / 竞争并行 |

---

## 二、架构设计

### 2.1 整体架构

```
用户输入
   │
   ▼
CLAUDE.md（引擎指令，14 条规则）
   │
   ├── 识别工作流类型 → 加载对应 Skill
   │
   │   ┌──────────────────────────────────────────────────┐
   │   │              Sprint Skill                        │
   │   │                                                  │
   │   │  THINK → PLAN → BUILD → REVIEW →                │
   │   │  TEST → SHIP → COMPOUND                          │
   │   │                                                  │
   │   │  COMPOUND 阶段执行双任务：                        │
   │   │  ├── /ce:compound  → 沉淀问题知识到 docs/solutions│
   │   │  └── /skill-evolution → 分析技能效果并进化        │
   │   └──────────────────────────────────────────────────┘
   │
   │   ┌──────────────────────────────────────────────────┐
   │   │           Ultrawork Skill（并行编排）            │
   │   │                                                  │
   │   │  DECOMPOSE → DISPATCH → GATHER →                │
   │   │  INTEGRATE → COMPOUND                             │
   │   │                                                  │
   │   │  可在 Sprint 的 BUILD/REVIEW/TEST 阶段触发       │
   │   │  ├── Wave 并行（多独立功能）                      │
   │   │  ├── 两阶段（研究→实现）                         │
   │   │  ├── 扇出审查（多文件并行 Review）                │
   │   │  └── 竞争并行（多方案选优）                      │
   │   └──────────────────────────────────────────────────┘
   │
   ├── Hooks（生命周期拦截）
   │   ├── PreToolUse → 注入 Sprint 状态
   │   ├── PostToolUse → 记录工具使用日志
   │   └── PostToolUse(Agent) → 记录并行任务调用
   │
   ├── Agents（4 个自定义 Agent）
   │   ├── sprint-planner  → Sprint 只读规划
   │   ├── quality-gate    → 质量关卡检查
   │   ├── task-runner     → 并行子任务执行（隔离 worktree）
   │   └── parallel-planner → 并行任务 DAG 规划
   │
   ├── Progress（状态持久化）
   │   ├── current-sprint.md  → 状态机
   │   ├── session-bridge.md  → 跨 session 交接
   │   ├── skill-metrics.md   → 技能质量跟踪
   │   └── parallel-tasks.md  → 并行任务状态跟踪
   │
   └── Knowledge（三层知识体系）
       ├── docs/solutions/    → CE compound（问题解决方案）
       ├── skill-metrics.md   → skill-evolution（技能效果数据）
       └── .lineage.json      → 谱系追踪（版本演进历史）
```

### 2.2 状态机

```
         ┌──────────────────────────────────────────────────────────────┐
         │                    Sprint 状态机                              │
         │                                                              │
         │  THINKING ──→ PLANNING ──→ BUILDING ──→ REVIEWING ──→       │
         │      │            │            │             │               │
         │      │         GATE 1       GATE 2        GATE 3            │
         │      │       (审查通过)   (P0清零)      (QA通过)            │
         │      │            │            │             │               │
         │      ▼            ▼            ▼             ▼               │
         │  TESTING ──→ SHIPPING ──→ COMPOUNDING ──→ DONE               │
         │                              │                               │
         │                           GATE 4                            │
         │                         (安全审查)                           │
         └──────────────────────────────────────────────────────────────┘

         COMPOUNDING 阶段执行：
         1. /ce:compound       → 沉淀问题知识（docs/solutions/）
         2. /skill-evolution   → 分析技能效果（skill-metrics.md）
         3. /retro             → 团队复盘
```

### 2.3 三层知识体系

```
     第一层：问题知识（CE /ce:compound）
     ┌─────────────────────────────────────────┐
     │  "这个 N+1 查询的根因是 lazy loading，  │
     │   解法是 eager loading"                 │
     │  存储：docs/solutions/                  │
     │  检索：learnings-researcher              │
     └─────────────────────────────────────────┘

     第二层：技能知识（/skill-evolution）
     ┌─────────────────────────────────────────┐
     │  "sprint skill 有效率从 62%→85%，       │
     │   因为增加了超时策略"                    │
     │  存储：skill-metrics.md + .lineage.json │
     │  检索：/skill-evolution                  │
     └─────────────────────────────────────────┘

     第三层：项目知识（CLAUDE.md + Session 桥接）
     ┌─────────────────────────────────────────┐
     │  "这个项目用 tabs，认证用 JWT，          │
     │   上次做到 BUILDING 阶段"               │
     │  存储：CLAUDE.md + current-sprint.md    │
     │  检索：每次 session 自动加载             │
     └─────────────────────────────────────────┘
```

### 2.4 Skill 自进化循环

```
     ┌─────────────────────────────────────────────────┐
     │              Skill 自进化循环                     │
     │                                                 │
     │  Sprint 使用 skill                               │
     │       │                                         │
     │       ▼                                         │
     │  /skill-evolution 分析效果                       │
     │       │                                         │
     │       ├── effective_rate ≥ 80% → 🟢 保持       │
     │       ├── 50-79% → 🟡 FIX（修复指令）           │
     │       ├── 20-49% → 🟠 FIX 或 DERIVED            │
     │       ├── < 20%  → 🔴 CAPTURED（重写）          │
     │       └── 新模式  → ✨ CAPTURED（创建新 skill） │
     │                                                 │
     │  进化后更新：                                     │
     │  ├── SKILL.md（修复/新建）                       │
     │  ├── .lineage.json（谱系记录）                   │
     │  ├── skill-metrics.md（质量数据）                │
     │  └── /safety-check（安全审查）                   │
     └─────────────────────────────────────────────────┘
```

---

## 三、文件结构

```
myharness/                                    （30 个文件，~3100 行）
├── CLAUDE.md                                 # 引擎指令（14 条规则）
├── settings.json                             # 权限和安全配置
├── README.md                                 # 本文件
│
├── .claude/
│   ├── skills/                               # 7 个工作流 Skill
│   │   ├── sprint/SKILL.md                  # Sprint（7 Phase）
│   │   ├── hotfix/SKILL.md                  # Hotfix（6 Phase）
│   │   ├── compound-janitor/SKILL.md        # 知识清理（5 Phase）
│   │   ├── harness-init/SKILL.md            # 项目初始化（6 Phase）
│   │   ├── skill-evolution/SKILL.md         # 自进化引擎（5 Phase）  ← OpenSpace
│   │   ├── safety-check/SKILL.md            # 安全审查                ← OpenSpace
│   │   └── ultrawork/SKILL.md              # 并行编排（5 Phase）    ← oh-my-openagent
│   │
│   ├── commands/                             # 8 个自定义命令
│   │   ├── sprint.md                        # /sprint
│   │   ├── hotfix.md                        # /hotfix
│   │   ├── compound-janitor.md              # /compound-janitor
│   │   ├── sprint-status.md                 # /sprint-status
│   │   ├── harness-init.md                  # /harness-init
│   │   ├── skill-evolution.md               # /skill-evolution        ← OpenSpace
│   │   ├── safety-check.md                  # /safety-check           ← OpenSpace
│   │   └── ultrawork.md                    # /ultrawork              ← oh-my-openagent
│   │
│   ├── agents/                               # 4 个自定义 Agent
│   │   ├── sprint-planner.md                # 只读规划 Agent
│   │   ├── quality-gate.md                  # 质量关卡 Agent
│   │   ├── task-runner.md                   # 并行任务执行器         ← oh-my-openagent
│   │   └── parallel-planner.md             # 并行任务规划器         ← oh-my-openagent
│   │
│   └── hooks/
│       └── hooks.json                        # PreToolUse/PostToolUse + Agent 调用跟踪
│
├── docs/
│   ├── progress/                             # Sprint 进度跟踪
│   │   ├── current-sprint.md               # 当前 Sprint 状态
│   │   ├── session-bridge.md               # 跨 session 交接
│   │   ├── skill-metrics.md                # 技能质量跟踪            ← OpenSpace
│   │   └── parallel-tasks.md               # 并行任务跟踪            ← oh-my-openagent
│   └── solutions/                           # CE 知识沉淀
│       ├── build-errors/
│       ├── test-failures/
│       ├── runtime-errors/
│       ├── performance-issues/
│       ├── database-issues/
│       ├── security-issues/
│       ├── ui-bugs/
│       ├── integration-issues/
│       ├── logic-errors/
│       └── patterns/
│           └── critical-patterns.md         # 关键模式
│
├── plans/                                    # CE 计划文档
└── scripts/                                  # 自动化脚本
    ├── harness-init.sh                       # 项目初始化
    └── compound-janitor.sh                   # 知识清理
```

---

## 四、使用方法

### 4.1 前置依赖

```bash
# 1. Claude Code（Anthropic CLI）
# 2. gstack
git clone --single-branch --depth 1 https://github.com/garrytan/gstack.git ~/.claude/skills/gstack
cd ~/.claude/skills/gstack && ./setup

# 3. CE Plugin（在 Claude Code 中）
/plugin marketplace add https://github.com/EveryInc/compound-engineering-plugin
/plugin install compound-engineering

# 4. Bun ≥ 1.0（gstack 需要）
curl -fsSL https://bun.sh/install | bash
```

### 4.2 安装到项目

```bash
# 方式一：脚本安装
bash /path/to/myharness/scripts/harness-init.sh /your-project

# 方式二：在 Claude Code 中
/harness-init

# 方式三：手动复制
cp -r myharness/.claude /your-project/.claude
cp myharness/CLAUDE.md /your-project/CLAUDE.md
cp myharness/settings.json /your-project/settings.json
```

### 4.3 日常使用

```bash
# 新功能开发
/sprint 开发用户认证功能

# Bug 修复
/hotfix 用户登录后白屏

# 并行编排（多任务同时执行）
/ultrawork 同时完成注册、登录、个人资料三个模块
/ultrawork 研究 5 个竞品的 API 设计

# 查看状态
/sprint-status

# 每日知识整理
/compound-janitor

# 技能自进化分析（通常在 Sprint COMPOUND 阶段自动触发）
/skill-evolution

# 安全审查
/safety-check
```

---

## 五、命令速查

| 命令 | 工作流 | 阶段数 | 来源 |
|------|--------|:------:|------|
| `/sprint` | THINK → PLAN → BUILD → REVIEW → TEST → SHIP → COMPOUND | 7 | 原创设计 |
| `/hotfix` | INVESTIGATE → PLAN → FIX → REVIEW → DEPLOY → COMPOUND | 6 | 原创设计 |
| `/ultrawork` | DECOMPOSE → DISPATCH → GATHER → INTEGRATE → COMPOUND | 5 | oh-my-openagent 启发 |
| `/compound-janitor` | SCAN → CLASSIFY → CONFIRM → BATCH → MAINTAIN | 5 | 原创设计 |
| `/harness-init` | CHECK → DIRS → CONFIG → INSTALL → VERIFY | 5 | 原创设计 |
| `/sprint-status` | 读取并展示当前 Sprint 状态 | 1 | 原创设计 |
| `/skill-evolution` | 回顾 → 分类 → 进化 → 评估 → 更新 | 5 | OpenSpace 启发 |
| `/safety-check` | 读取 → 检查规则 → 报告 → 阻断处理 | 4 | OpenSpace 启发 |

---

## 六、质量关卡

```
GATE 1: PLAN → BUILD
  ✋  /autoplan 或分步审查必须通过
  ✋  current-sprint.md status ≥ PLANNING

GATE 2: REVIEW → TEST
  ✋  /ce:review 的 P0 问题必须清零
  ✋  current-sprint.md status ≥ REVIEWED

GATE 3: TEST → SHIP
  ✋  /qa 必须无阻塞性 bug
  ✋  current-sprint.md status ≥ TESTED

GATE 4: SHIP 前
  ✋  涉及 API/数据/权限变更时，必须 /cso
  ✋  current-sprint.md status ≥ SHIPPING
```

---

## 七、设计原则

1. **引擎而非说明书** — 所有规则编码为 Claude Code 可自动执行的指令
2. **关卡不可跳过** — 状态机 + Hooks 强制执行质量标准
3. **跨 Session 连续** — 进度文件 + 交接协议解决"每次从零开始"
4. **知识复利** — 三层知识体系：问题知识 + 技能知识 + 项目知识
5. **自进化** — Skill 在使用中自动学习、适应、进化（FIX/DERIVED/CAPTURED）
6. **安全优先** — 新建/修改 skill 时自动运行安全审查
7. **并行编排** — 自动识别可并行任务，Wave 分发 + 熔断保护
8. **渐进增强** — 核心工作流 → 质量关卡 → 自动化脚本 → 自进化 → 并行编排，按需启用

---

## 八、三个框架的分工

```
┌──────────────────────────────────────────────────────────────┐
│                  MyHarness 四源协作                           │
│                                                              │
│  gstack（决策 + 测试）                                       │
│  ├── /office-hours      → 需求头脑风暴                       │
│  ├── /autoplan          → CEO+设计+Eng 一键审查               │
│  ├── /review            → Staff Engineer 代码审查             │
│  ├── /qa                → 真实浏览器端到端测试                 │
│  ├── /ship              → 发版 + 部署                         │
│  └── /cso               → 安全审查                           │
│                                                              │
│  CE Plugin（规划 + 审查 + 知识）                              │
│  ├── /ce:plan           → 深度规划 + 3 并行研究代理           │
│  ├── /ce:work           → worktree 隔离 + 持续测试            │
│  ├── /ce:review         → 13+ 专项 Reviewer 并行              │
│  └── /ce:compound       → 知识沉淀到 docs/solutions/          │
│                                                              │
│  MyHarness（引擎 + 进化 + 并行）                             │
│  ├── CLAUDE.md          → 14 条引擎指令                       │
│  ├── Sprint Skill       → 7 阶段状态机 + 4 质量关卡           │
│  ├── /ultrawork         → 5 阶段并行编排（DECOMPOSE→COMPOUND）│
│  ├── /skill-evolution   → FIX/DERIVED/CAPTURED 自进化         │
│  ├── /safety-check      → 安全审查                           │
│  ├── /compound-janitor  → 知识清理筛选                       │
│  └── Session 桥接       → current-sprint + session-bridge     │
│                                                              │
│  三个项目的贡献：                                             │
│  ├── OpenSpace  → 自进化引擎 + 质量指标 + 谱系追踪            │
│  ├── oh-my-openagent → 并行编排 + 熔断器 + 任务路由           │
│  └── OpenHarness → 10 子系统架构基准                          │
└──────────────────────────────────────────────────────────────┘
```

---

## 九、参考来源

- **gstack** — Garry Tan (YC CEO)：https://github.com/garrytan/gstack
- **Compound Engineering Plugin** — EveryInc：https://github.com/EveryInc/compound-engineering-plugin
- **OpenHarness** — HKUDS：https://github.com/HKUDS/OpenHarness
- **OpenSpace** — HKUDS：https://github.com/HKUDS/OpenSpace
- **oh-my-openagent** — 并行执行架构参考：https://github.com/sst/opencode
- **Jason Zuo 推文** — 组合工作流原始思路：https://x.com/xxxjzuo/status/2038086450013495554
- **Claude Code Skills 文档**：https://docs.anthropic.com/en/docs/claude-code/skills
- **Claude Code Hooks 文档**：https://docs.anthropic.com/en/docs/claude-code/hooks

---

## 许可

MIT
