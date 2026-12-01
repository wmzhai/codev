---
name: codev-commit
description: 把当前 git 仓库里已经存在的改动直接提交并推送当前分支，不改 VERSION、不写 CHANGELOG、不归档任务、不跑 build/test/lint，也不询问确认。适用于只改了小文档或小改动、希望马上提交的场景。Codex 用 `$codev-commit`，Grok、Claude Code、Cursor、Antigravity 用 `/codev-commit`。
---

# Commit

## 第一规则：先用中文交流

- skill 一触发，第一句就用中文和用户交流。
- 结果只用中文汇报。
- 只有用户明确要求英文或双语时，才切换语言。

## 作用

对当前工作目录所在 git 仓库里已经存在的改动做一次全量提交，并推送当前分支。
默认前提：用户已经在触发前人工浏览并确认过改动，不需要再审查、提醒或确认，以最少检查、最少的命令最快完成提交与推送。
不做任务归档、文档同步、`CHANGELOG`、`VERSION`、tag、Release、issue、build、test、lint、typecheck，也不询问确认。

需要版本和发版时用 `codev-ship`。需要任务归档和 `CHANGELOG` 时用 `codev-checkpoint`。

## 触发

用户触发 `commit` / `codev-commit`（Codex 为 `$codev-commit`，Grok、Claude Code、Cursor 与 Antigravity 为 `/codev-commit`）后立即执行。

## 执行（极速路径）

核心原则：尽量合并 shell 命令，减少工具调用回合数，不要把 `status`、`add`、`commit`、`push`、`rev-parse` 拆成多轮单独执行。

1. 只处理当前工作目录所在的 git 仓库。不切换分支，不合并主干，不处理别的仓库。
2. **用户已在指令里给出提交说明时**：争取 1 次命令调用完成（检查 `git status --porcelain=v1 --ignore-submodules=none` 非空且无脏子模块 → `git add -A` → `git commit -m "<说明>"` → 推送当前分支并输出分支名与短哈希）；不再额外读 diff。
3. **用户未给提交说明时**：最多 2 次命令调用完成：
   - 第 1 次：跑 `git status --porcelain=v1 --ignore-submodules=none`（无改动直接停，不建空提交）；直接根据变更路径快速拟定一行提交标题，不要逐文件读内容或跑全量 `git diff`。
   - 第 2 次：一条复合命令完成 `git add -A`、`git commit -m "<标题>"`、推送当前分支并打印分支名与短哈希。
4. 子模块目录里有未提交内容时，先进入该子模块，用同样的极速方式直接提交并推送它的当前分支，再回到父仓。除此之外不进入子模块。
5. 用 `git add -A` 把当前仓库工作区全部改动（含已修改、已删除、未暂存和未跟踪文件，仅遵守 `.gitignore`）一次暂存并提交。不区分改动是否由当前会话或自己产生，不核对来源、不筛选、不剔除。不要改文件内容，不要补文档，不要改 `VERSION` 或 changelog。
6. 提交说明用一行概括这次改动。用户在指令里已经给了说明时，整段说明就是提交标题，不要再改写。不带版本后缀。
7. 使用普通 `git commit`。不要加 `--no-verify`，除非用户在这次指令里明确要求跳过 hook。hook 失败就停下并原样汇报。
8. 提交成功后推送当前分支。已有上游就 `git push`；没有上游且存在 `origin` 时 `git push -u origin HEAD`。不要 force push，不要开 PR，不要打 tag。
9. 推送失败时保留提交，汇报失败原因后停止。
10. 用中文简短汇报提交哈希、说明、分支和推送结果，并写明没有做版本、`CHANGELOG`、任务归档和检查。

## 禁止

- 不读任务文件，不归档，不关 issue。
- 不改 `VERSION`、changelog、`docs/`、`memory/` 或宿主入口。
- 不运行 build、test、lint、typecheck 或任何检查脚本。
- 不区分改动是否由当前会话或自己修改，不按来源核对、筛选或剔除文件，也不因存在外部改动或未跟踪文件而提醒或停下询问。
- 不对文件内容做安全/质量/风险复查或额外提醒，不做多余的读取和检查步骤。
- 不询问要不要提交或要不要推送。
- 不 amend，不 rebase，不 force push。
