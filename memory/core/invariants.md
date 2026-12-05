# Invariants

只收自动化检查管不到的判断性约束；已被检查覆盖的约束见文末索引，不再写成正文。

## 判断性约束
- 公共事实只写在 `memory/`；五份宿主入口只放宿主守卫、默认中文、调用前缀、本机 skills 路径和跳转。改入口时保留已有的宿主专用段落。
- 不生成、不更新、不维护 `CLAUDE.md`；不把 `GEMINI.md` 当受管入口创建或覆盖。
- 仓库文档只描述 codev 自身的受管 skills 与流程，不维护外部工具或外部 skill 的说明。
- skill 行为只在各自 `SKILL.md` 里定义，`memory/` 不复述；`docs/skills/` 是给人看的手册，与 `SKILL.md` 冲突时以 `SKILL.md` 为准。
- 受管 skill 不写死任何项目的路径或仓库名，路径从当前目录、git 根和目标仓库本地规则解析。
- `SKILL.md` 的 `description` 要同时写清"做什么"和"什么时候用"。
- 对话里提示下一步 skill 时按当前宿主写前缀（Codex `$name`，其余 `/name`）；落盘到 `memory/`、`docs/`、`README.md` 的调用说明要覆盖五家。
- 安装只认 PATH 里的客户端命令；不恢复 `--host`，不支持项目内 vendored 安装，不写 `~/.agents/skills`，不把 macOS 自带的 `gpt` 当成 Codex。

## 检查索引
| 约束 | 检查 |
| --- | --- |
| 客户端探测、跳过、混装、冲突、遗留链接清理、受管链接列表 | `test/setup-smoke.sh` |
| 受管列表在 `setup`、smoke test、`skills/` 三处一致；目录名与 `name` 一致；配套 `openai.yaml`、`docs/skills/`、README 导航齐全 | `test/memory-lint.sh` |
| 五份入口存在且不超过 1 KB；`memory/` 不超过 4 KB；引用路径真实存在；没有 `CLAUDE.md`；skill 不含本机绝对路径；测试不钉死 `memory/` 措辞 | `test/memory-lint.sh` |
| 宿主守卫文案与五家调用前缀 | `test/skill-invocation-prefix.sh` |
| ship / checkpoint 的版本、tag、changelog 与收口规则 | `test/version-rules.sh` |
| issue2task 输入规则 | `test/issue2task-input-rules.sh` |
