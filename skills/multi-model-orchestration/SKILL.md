---
name: multi-model-orchestration
description: 多模型协同编排 SOP（Antigravity + Orca Codex）。用于软件开发、架构规划、前后端拆分、浏览器自动化调研以及合并前代码审查的多 Agent 分工调度。当任务涉及较大方案决策、独立后端模块实现、浏览器多步操作或关键代码严格审查时触发。
---

# 多模型协同编排工作流（Antigravity + Orca）

本 Skill 将多模型分工固化为跨项目通用 SOP：由主会话统筹沟通、前端与验收，按任务性质通过 Orca 编排调度最合适的专用模型，避免单模型偏科或无效沟通成本。

---

## 1. 角色与模型路由表（已核对本机可用模型）

| 角色 / 任务类型 | 推荐 Agent 与模型 | 启动方式 | 职责边界 |
| --- | --- | --- | --- |
| **总控 / 对话 / 拆解 / 文案与交互 / 常规前端 / 验收** | Antigravity `gemini-4-neon-high`（大段改代码可切 `Orchestrator (Neon)`） | 当前主会话直接执行 | 听懂需求、定接口契约、写页面与文案、做几十行小改与接口微调、读 diff 验收并用人话汇报 |
| **大方案独立双盲评审（仅重大不可逆架构）** | Antigravity `gemini-4-carbon-high`（按需） | 仅重大不可逆架构/数据库决策时启动 | 日常规划不空烧；启动时**只给用户原话与代码事实背景，不给主控草稿与倾向** |
| **极致主视觉 / 复杂前端动效攻坚（按需）** | Antigravity `claude-opus-5-5-high` | 仅需顶级视觉时按需启用 | 日常前端由 Neon 直接完成，不滥用高配额度 |
| **成块独立后端 / 数据库 / 算法 / 性能 / 测试** | Codex `gpt-6.2-sol`（默认 `--effort high` 或 `medium`） | `orca orchestration worker-start --environment local --agent codex --model gpt-6.2-sol --effort high` | 接口契约已定死、与页面解耦的独立模块实现与测试（省 Plus 额度；极难疑难且用户确认后才升 `gpt-6.2-astra`） |
| **浏览器多步操作 / 后台巡检 / 跨站大调研** | Codex `gpt-6.1-terra`（`--effort medium` 或 `high`） | `orca orchestration worker-start --environment local --agent codex --model gpt-6.1-terra --effort medium` | 需要登录态后台操作、多步跨网站流程或大规模外部调研 |
| **合并前严格代码审查（Gatekeeper）** | Codex `gpt-6.2-sol`（常规 `medium`；高危 `high`） | `orca orchestration worker-start --environment local --agent codex --model gpt-6.2-sol --effort <medium\|high>` | 合并/上线前做阻断级审查；涉及**资金/支付、鉴权/登录、数据库写入、对外发消息/合规**用 `high` |
| **额度耗尽国产替补（通过 Magpie 中转）** | `deepseek-v4.1-flash` / `kimi-k3`·`kimi-k3.1-pro` / `glm-5.4`（优先渠道：`auto/`、`trae-cn/`、`raccoon/` 商汤小浣熊、`doubao-work/` 及 WorkBuddy 体系） | 同上，将 `--model` 替换为 Magpie 目录中对应国产模型 slug | 当 OpenAI Plus / 原生主力模型额度用尽时无缝顶上常规编码、文档整理与审查任务；不撤除 Magpie 中转配置 |

---

## 2. 执行铁律

1. **复杂任务自动触发编排（自动研判机制）**
   - **触发标准**：只要符合以下任一标准，主控**自动启动编排分工模式**，不单打独斗：
     - 涉及多模块联调（如前端页面 + 后端API + 数据库迁移）；
     - 需要大规模跨站/跨文档调研或长上下文信息分析；
     - 包含独立复杂功能块、单元测试补全、大规模重构；
     - 涉及高风险操作（支付、鉴权、写库、对外通知、CI/CD部署）。
   - **决策分工**：主控（Gemini 4 Neon）做“大脑/接口契约/前端/总验收”，Codex 或“穷鬼套餐”模型做“手脚/独立模块/代码实现”。

2. **不瞎派活（控制沟通成本）**
   - 几十行的小修改、修审查发现的明确问题、需要和前端页面来回对字段的联调微调，**主控自己直接做**，不派 Codex。
   - 只有当**接口契约、输入输出、验收标准都已写清**且模块相对独立时，才派给 Codex Worker。

3. **极致适配“穷鬼套餐”（低成本量大管饱）**
   - 凡是**非核心架构设计**的重复性大工作量任务（生成成套单元测试、API 文档生成、大批量代码注释/格式化、数据清洗、多文件翻译、日志排查），**首选 OpenCode/Magpie 中的高性价比低成本模型**（如 `deepseek-v4.1-flash[1m]`、`glm-5.3-flash[1m]`）。
   - 保留 Gemini-4-Neon 与 Codex `gpt-6.2-sol` 专攻高难度核心攻坚，绝不无谓空耗昂贵额度。

4. **大方案必须“独立双盲”**
   - 涉及架构定型、长期云服务绑定、核心数据模型设计时，主控与第二模型各自独立出方案。
   - 派发给第二模型的 spec **只包含用户原话 + 项目现状事实**，不附主控草稿和倾向。
   - 合并汇报给用户时明确分四块：**一致结论 / 采纳对方补充 / 不采纳及理由 / 需用户拍板的分歧**。

5. **审查分级 + 最多两轮**
   - **阻断项（必须修完才能合并）**：会导致**算错钱、丢数据、越权、发错消息、线上发布事故**，且审查方说得出明确触发路径的问题。
   - **建议项（记下来不挡上线）**：风格偏好、极端罕见理论假设。
   - 同一变更最多审 **2 轮**；两轮后仍有争议，汇总事实交用户裁决，不陷入死循环。

6. **把踩过的坑固化成机械守卫**
   - 用户纠正一次或审查退回一条实质性问题，在**同一个修复提交**里顺手补上类型约束、Lint 规则或单元测试，把同类错误永久拦住，不靠下次记性。

---

## 3. Orca 调度标准操作流程

使用前先确保已读取当前版本匹配的 `orchestration` 指南（`ORCA skills get orchestration`）。

### 3.1 准备任务书（不用 heredoc，一律写文件传 `--spec-file`）
将清晰的任务说明写入临时文件（例如 `.orca-spec-<name>.md`，任务结束清理），必须包含：
- **目标与范围**：明确允许改动的目录/文件边界；
- **接口契约**：精确的路由、请求/响应类型、错误码或表结构；
- **禁止事项**：不装无关依赖、不擅自 `git push`、不动约定外模块；
- **验收标准**：必须通过的具体测试或构建命令。

### 3.2 派发命令模板（本地执行固定带 `--environment local`）

```bash
# 1) 成块后端 / 算法实现（默认用 gpt-6.2-sol 省 Plus 额度）
/Applications/Orca.app/Contents/Resources/bin/orca orchestration worker-start \
  --environment local \
  --worktree new-child --name feat-backend \
  --agent codex --model gpt-6.2-sol --effort high \
  --spec-file .orca-spec-backend.md

# 2) 浏览器多步操作 / 大规模调研
/Applications/Orca.app/Contents/Resources/bin/orca orchestration worker-start \
  --environment local \
  --worktree current \
  --agent codex --model gpt-6.1-terra --effort medium \
  --spec-file .orca-spec-browser.md

# 3) 合并前严格代码审查（只读审查，用 current worktree）
/Applications/Orca.app/Contents/Resources/bin/orca orchestration worker-start \
  --environment local \
  --worktree current \
  --agent codex --model gpt-6.2-sol --effort high \
  --spec-file .orca-spec-review.md

# 4) 大方案独立双盲评审
/Applications/Orca.app/Contents/Resources/bin/orca orchestration worker-start \
  --environment local \
  --worktree current \
  --agent antigravity --model gemini-4-carbon-high \
  --spec-file .orca-spec-plan.md
```

### 3.3 验收与收尾（主控亲自把关）
1. Worker 完成后，主控亲自读取 diff、核实修改范围与验收命令结果；
2. 装依赖、联网测试、提交与推送统一由主控统筹，不在未复核前直接把 Worker 结论转发给用户；
3. 清理本次生成的临时 `.orca-spec-*.md` 文件；
4. 用简洁清晰的简体中文向用户汇报结果、验证证据与待拍板项。
