# Skill Metrics — 技能质量跟踪

> 借鉴 OpenSpace 的 ExecutionAnalysis + SkillRecord 体系
> 最后更新：2026-04-06

---

## 质量指标定义

```
selections      = skill 被选中（准备使用）的次数
applied         = skill 实际执行（发挥作用）的次数
completions     = skill 执行后任务成功完成的次数
fallbacks       = skill 被选中但无法使用（回退）的次数

effective_rate  = completions / selections  （端到端有效率）
applied_rate    = applied / selections      （应用率）
completion_rate = completions / applied     （完成率）
fallback_rate   = fallbacks / selections    （回退率）
```

---

## 技能统计

### sprint
```yaml
version: 1
selections: 0
applied: 0
completions: 0
fallbacks: 0
effective_rate: 0%
status: untested
origin: imported
generation: 0
last_used: null
```

### hotfix
```yaml
version: 1
selections: 0
applied: 0
completions: 0
fallbacks: 0
effective_rate: 0%
status: untested
origin: imported
generation: 0
last_used: null
```

### compound-janitor
```yaml
version: 1
selections: 0
applied: 0
completions: 0
fallbacks: 0
effective_rate: 0%
status: untested
origin: imported
generation: 0
last_used: null
```

### harness-init
```yaml
version: 1
selections: 0
applied: 0
completions: 0
fallbacks: 0
effective_rate: 0%
status: untested
origin: imported
generation: 0
last_used: null
```

### skill-evolution
```yaml
version: 1
selections: 0
applied: 0
completions: 0
fallbacks: 0
effective_rate: 0%
status: untested
origin: captured
generation: 0
last_used: null
```

### safety-check
```yaml
version: 1
selections: 0
applied: 0
completions: 0
fallbacks: 0
effective_rate: 0%
status: untested
origin: captured
generation: 0
last_used: null
```

---

## 评级标准

```
effective_rate ≥ 80% → 🟢 优秀
effective_rate 50-79% → 🟡 一般（考虑 FIX）
effective_rate 20-49% → 🟠 较差（必须 FIX 或 DERIVED）
effective_rate < 20%  → 🔴 失败（考虑退役或重写）
```

---

## 进化记录

（暂无进化记录。运行 /skill-evolution 后自动填充。）
