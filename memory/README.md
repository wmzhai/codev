# Memory

`memory/` 是本仓库唯一的公共记忆正文，五家宿主入口（`AGENTS.md`、`.grok/rules/memory.md`、`.claude/rules/memory.md`、`.cursor/rules/memory.mdc`、`.agents/rules/memory.md`）只放前缀和跳转。本仓库是 codev skills 集合，不是业务仓库。

能机械判定的约束已落成 `test/` 下的检查，不在这里重复；这里只写检查管不到的导航与判断。

## 先看哪里
- 判断性约束与检查索引：`memory/core/invariants.md`
- 用户流程与该用哪个 skill：`docs/workflows.md`
- 某个 skill 的行为：`skills/<name>/SKILL.md`（运行规则唯一来源）；用户手册在 `docs/skills/<name>.md`
- 安装链路：`setup`，行为以 `test/setup-smoke.sh` 为准

## 改哪里、跑什么
| 改动 | 同步落点 | 必跑 |
| --- | --- | --- |
| 新增或删除 skill | `skills/<name>/`、`setup` 与 `test/setup-smoke.sh` 的 `MANAGED_SKILLS`、`docs/skills/`、`README.md` | `npm test` |
| 改 skill 行为或描述 | `SKILL.md`、`agents/openai.yaml`、`docs/skills/<name>.md` | `npm test` |
| 改安装链路 | `setup`、`test/setup-smoke.sh`、`README.md` | `./test/setup-smoke.sh` |
| 改 memory 或宿主入口 | 本目录与五份入口 | `./test/memory-lint.sh` |

`npm test` 依次运行 `test/*.sh`。同一类错误反复出现时，补一条检查，不追加文字。
