# `$codev-memorize`

Source: `codev`

## Purpose

为当前仓库建立或刷新以 `memory/` 为公共正文、并为 Codex / Grok / Claude Code / Cursor / Antigravity 各留一份短入口的记忆体系，让任意宿主的新 session 都知道先读什么、规则从哪里继承、流程文档去哪里找。不生成、不更新、不维护 `CLAUDE.md`；Claude Code 的入口是 `.claude/rules/memory.md`，Cursor 的入口是 `.cursor/rules/memory.mdc`，Antigravity 的入口是 `.agents/rules/memory.md`。

## Preconditions

- 当前目录是可读仓库根目录。
- 允许更新 `memory/`、`AGENTS.md`、`.grok/rules/memory.md`、`.claude/rules/memory.md`、`.cursor/rules/memory.mdc`、`.agents/rules/memory.md` 和相关导航文档。
- 不生成、不更新、不维护 `CLAUDE.md`，也不把 `GEMINI.md` 当成受管入口创建或覆盖。
- 不要求 clean tree，但最好知道现有文档是否已漂移。

## Inputs / Source Of Truth

- 仓库根目录结构
- `README.md`
- 如果是全新项目，则把用户明确提供的项目目标、边界和约定一起视为初始输入
- 现有 `AGENTS.md`、`.grok/rules/`、`.claude/rules/`、`.cursor/rules/`、`.agents/rules/`；已有 `CLAUDE.md` 或 `GEMINI.md` 时只读不写
- `memory/`
- 主要入口文件、配置文件、脚本与目录分层

## Produces / Writes

- `memory/README.md`
- `memory/core/*`
- `AGENTS.md`
- `.grok/rules/memory.md`
- `.claude/rules/memory.md`
- `.cursor/rules/memory.mdc`
- `.agents/rules/memory.md`
- 必要时更新文档导航，例如 `README.md` 或 `docs/workflows.md`

无论当前会话是哪家宿主，都必须写齐公共 `memory/` 以及 Codex、Grok、Claude Code、Cursor 与 Antigravity 五份入口。不要创建或改写 `CLAUDE.md`。

## Execution Flow

1. 扫描仓库入口、结构信号和已有文档，确认当前 repo 的真实边界。
2. 如果这是全新项目、代码与目录尚未长成，则用 `README.md` 和用户明确输入的项目信息先建立最小记忆骨架。
3. 机制优先：盘点面向智能体的文档及字节数，把每条约束分为重复（删除）、可强制（先落成 lint / 测试 / CI 并跑通，再删文字）、判断性（简洁保留）；反复出现的失败模式写成测试而不是新文字。公共正文只写一份。
4. 重写或刷新 `memory/README.md`，把热路径、冷路径和默认读法说清楚。
5. 更新 `memory/core/` 中的系统图、工作流、稳定约束和仓库职责边界。
6. 写齐或刷新 Codex、Grok、Claude Code、Cursor 与 Antigravity 入口：守卫、默认中文、指向 `memory/`、该宿主前缀。保留已有入口中的宿主专用段落。不要创建或改写 `CLAUDE.md`。
7. 删除已经失效的旧路由、旧目录名和过期流程说明。
8. 向用户汇报字节变化、删除的重复、新增的检查和保留的判断性内容。盲法消融评估只在用户明确要求时执行。

## Stops / Failure Modes

- 无法判断仓库根目录或主要结构。
- 关键事实只能靠猜测，无法从代码或现有文档确认。
- 全新项目场景下，用户输入本身仍然过于模糊，无法形成可落地的最小记忆骨架。
- 仓库入口文档与 `memory/` 的事实有冲突，且无法安全收敛。

## Next Recommended Steps

- 需要总流程时：读 `docs/workflows.md`
- 需要具体 skill：读 `docs/skills/README.md`
- 要进入任务流：继续 `codev-issue2task`（Codex：`$codev-issue2task`，Grok：`/codev-issue2task`，Claude Code：`/codev-issue2task`，Cursor：`/codev-issue2task`，Antigravity：`/codev-issue2task`）
