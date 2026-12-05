# `$codev-ship`

Source: `codev`

## Purpose

人工验证通过后统一收口：`codev-checkpoint` 是第一阶段（不含版本 bump 与 tag），`codev-ship` 承接第二阶段（版本和 tag）。
用户触发即表示 `codev-taskdev` 收尾编译责任与人工功能验证已经完成；无 task 模式也表示用户已在外部完成确认。ship 不负责补做 build/test/lint/typecheck 或脚本验证。

目标仓库缺少 `VERSION` 或 changelog 时，ship 必须主动创建并写入本轮内容，不得因文件缺失而停止。首发版本是 `0.0.1`。

## Execution（2 阶段模型）

进入阶段 1 的 `CHANGELOG` 同步之前，先做版本工件初始化。

### 版本工件初始化（缺则创建）

- changelog 定位顺序：`CHANGELOG.md`、`CHANGELOG`、`changelog.md`。找到任一则沿用，不另建。
- 都没有则创建根目录 `CHANGELOG.md`：写入 `# Changelog`、`## Unreleased`，以及本轮改动摘要。禁止只建空文件。
- 没有 `VERSION`，且 changelog 也没有已发布版本段：创建 `VERSION`，内容为 `0.0.1`。这就是本轮目标版本，不再递增。
- 没有 `VERSION`，但 changelog 已有发布段：取最新发布版本为当前版本，再按规则递增并补写 `VERSION`。
- 已有 `VERSION`：按既有规则在阶段 2 递增。
- 用户显式给出合法版本时，以用户版本为准。

### 阶段 1：执行 `codev-checkpoint` 收口第一阶段

按 `codev-checkpoint` 的流程执行：

- 人工验收结果与任务归档（有 task 时归档到 `tasks/done/`，补齐验收与 AC）；
- 任务相关 `docs` / `memory` / 必要时宿主入口同步；
- `CHANGELOG` 未发布区同步；
- 收口范围从当前工作目录解析，与 `codev-checkpoint` 相同，不使用其他项目路径；
- 收口范围与阻塞条件确认，不运行自动验证；
- 本阶段先不提交，不 push，issue 在第二阶段在收口提交后再处理；
- 明确返回“本阶段不做版本 bump 与 tag”。

### 阶段 2：版本与 tag 收口（含最终提交）

仅在阶段 1 成功后自动执行（无额外用户确认）：

- 选版本号之前，先按仓库本地版本规则确定发版范围。规则点名的每个仓库都要对照上次发版 tag 与 `HEAD`；工作区干净、没有未提交 diff，也不能跳过。漏掉规则要求发版的仓库，不得进入后面的 tag，也不得把这次 ship 报成完成；
- 解析版本来源：优先显式版本；本轮新建且首发时用 `0.0.1` 且不再递增；否则按仓库规则自动增量（无规则默认三段或四段数字最后一段 +1）；
- 更新根 `VERSION` 与本地版本工件（若有）；
- 将本轮未发布变更汇总到版本日志，写入 `## <目标版本> - YYYY-MM-DD`；新建的 `CHANGELOG.md` 同样必须有具体条目。这一整段是本轮版本说明的唯一文本；
- 生成最终收口提交：标题格式 `type: 具体工作摘要 (v<VERSION>)`，提交正文复用同一份 changelog 版本段（先把第一阶段变更与版本变更一起提交）；
- 全仓推送，不看本地规则是否要求记指针。有改动的可见子仓先提交并 push，再把每个可见 submodule 目录里已 push 的当前 HEAD 用 `git add` 记成根仓 gitlink（本轮没改的子仓也记入；HEAD 必须已在该子仓 origin 上）。根仓只有 gitlink 变化时也要提交并 push。根仓提交遵守根仓自己的版本规则，不因子仓发版而加版本后缀或 tag；
- 检查 tag 冲突后，用 `git tag -a <tag> -F <说明文件>` 创建附注 tag（默认 `v<VERSION>`）并推送。说明文件就是同一份 changelog 版本段。不要创建轻量 tag；
- 远端是 GitHub 且 `gh` 可用时，在该仓库执行 `gh release create <tag> --title <tag> --notes-file <说明文件>`，让 Releases 页面显示新特性。不要使用 `--generate-notes`。同名 Release 已存在或创建失败则阻塞；
- 远端不是 GitHub 或没有 `gh` 时，仍推送带同一份说明的附注 tag，并在汇报里写明 GitHub Release 未创建的原因；
- 本轮没有版本 bump 的仓库不打这个 tag，也不创建 Release。说明只取该仓库自己的 changelog 版本段；
- 若存在映射 issue，在提交与 tag push 后执行 `gh issue comment` 再 `gh issue close`；
- 输出阶段 1 与阶段 2 的汇总结果（含 target 版本、是否新建 `VERSION` / `CHANGELOG.md`、附注 tag 与 GitHub Release 状态）。

## Stops / Failure Modes

- 阶段 1 被阻塞（权限、`CHANGELOG` 写入失败、issue 映射等）。
- 仓库本地版本规则要求发版的仓库被跳过。
- 版本规则无法解析或显式版本不合法。
- 无法创建或写入 `VERSION` / changelog。
- `CHANGELOG` 版本归并目标不可定位。
- tag 已存在、附注 tag 没有版本说明，或推送失败。
- 远端是 GitHub 时，Release 已存在、说明缺失，或 `gh release create` 失败。
- 可见子仓已推送，但根仓 gitlink 提交或 push 失败。
