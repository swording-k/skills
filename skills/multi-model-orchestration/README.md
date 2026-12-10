# multi-model-orchestration

多模型协同编排 SOP（Antigravity + Orca Codex + Magpie 低成本模型分层路由）。用于软件开发、架构规划、前后端拆分、浏览器自动化调研以及合并前代码审查的多 Agent 分工调度。

## 核心能力

- **自动触发编排**：面对多模块联调、大规模重构/单测补全、跨站调研、高风险写库/鉴权等复杂任务时，主控自动拆分并派发给专用 Worker。
- **按能力与成本分层路由**：
  - 主控统筹与前端：`Antigravity`（`gemini-4-neon-high`）
  - 重大架构独立双盲：`Antigravity`（`gemini-4-carbon-high`）
  - 独立后端/算法/严格审查：`Codex`（`gpt-6.2-sol`）
  - 浏览器多步操作/跨站调研：`Codex`（`gpt-6.1-terra`）
  - 量大管饱辅助工作与额度替补：Magpie / OpenCode 高性价比模型（`deepseek-v4.1-flash`、`glm-5.3-flash`、`kimi-k3.1-pro` 等）
- **契约化派发与两轮闭环审查**：通过 `--spec-file` 定死范围、接口契约与验收标准，合并前最多两轮阻断级审查，并将踩坑固化为类型/Lint/单测守卫。

## 文件结构

```
multi-model-orchestration/
├── SKILL.md     # 完整编排 SOP、模型路由表、执行铁律与 Orca 派发模板
└── README.md    # 安装与使用说明
```

## 安装

```bash
# 方式 1：sparse-checkout 仅拉取此 skill
git clone --depth 1 --filter=blob:none --sparse https://github.com/swording-k/skills.git
cd skills
git sparse-checkout set skills/multi-model-orchestration
cp -r skills/multi-model-orchestration ~/.agents/skills/

# 方式 2：完整克隆后复制到对应客户端 skills 目录
git clone https://github.com/swording-k/skills.git
cp -r skills/multi-model-orchestration ~/.agents/skills/   # 或 ~/.claude/skills/ ~/.codex/skills/
```

## 使用

安装后（建议在全局 `AGENTS.md` 中声明复杂任务优先读取本 Skill），当遇到较大方案决策、独立后端模块实现、大规模单测/文档生成、浏览器多步调研或合并前严格代码审查时，主控 Agent 会自动按 `SKILL.md` 中的路由表与 Orca 命令模板执行多模型协同编排。
