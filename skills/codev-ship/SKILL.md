---
name: codev-ship
description: 人工验证通过后的统一收口；先执行 `codev-checkpoint` 的收口核心，再执行版本 bump、`VERSION` 工件同步、附注 tag 与 GitHub Release。提交正文、tag 附注和 Release 说明复用同一份 changelog 版本段。目标仓库缺少 `VERSION` 或 changelog 时主动创建并写入内容（首发版本 `0.0.1`），不负责补做 build/test/lint/typecheck 或脚本验证。
---

# Ship

## 第一规则：先用中文交流

- skill 一触发，第一句就用中文和用户交流。
- 整个执行过程中的检查、阻塞说明和结果摘要默认都用中文。
- 只有用户明确要求英文或双语时，才切换语言。

## 两阶段执行模型

1. **第一阶段**：执行 `codev-checkpoint` 的收口核心动作，但不提交不 push（无版本 bump 与 tag）。
2. **第二阶段**：在第一阶段通过后，再执行版本 bump、版本工件更新，并在最终收口提交前统一提交。

进入第一阶段的 `CHANGELOG` 同步之前，必须先完成版本工件初始化：仓库根没有 `VERSION` 或 changelog 时主动创建并写入内容，不得因文件缺失而停止。

## Preconditions

- 用户触发即表示 `codev-taskdev` 收尾编译责任与人工功能验证已经完成；无 task 模式也表示用户已在外部完成确认。
- 收口范围与 `codev-checkpoint` 相同：当前工作目录对应的仓库及其本地规则中的可见子仓，不使用其他项目路径。
- 每次 ship 必须推送整个收口范围：有改动的可见子仓，以及包含这些子仓的根仓。不得只推 submodule、把根仓指针留在本地。
- 第一阶段前置条件通过；本 skill 不负责补做 build/test/lint/typecheck 或脚本验证。
- 用户触发 `ship` / `codev-ship`（Codex 为 `$...`，Grok、Claude Code、Cursor 与 Antigravity 为 `/...`）即执行两阶段收口，不额外询问是否进入版本阶段。
- `VERSION` 与 tag 规则可解析（若仓库规则不存在，允许默认规则）。仓库尚未初始化版本工件时不阻塞，按下方规则创建 `VERSION` 与 `CHANGELOG.md`。
- 本地可判断远端 tag 状态。

## Execution Flow

### 版本工件初始化（缺则创建）

0. 在 git 仓库根检查版本工件；此步必须先于第一阶段的 `CHANGELOG` 同步：

   - changelog 定位顺序：`CHANGELOG.md`、`CHANGELOG`、`changelog.md`。找到任一则沿用，不另建第二份。
   - 都没有则创建根目录 `CHANGELOG.md`，先写入结构：

     ```markdown
     # Changelog

     ## Unreleased
     ```

     紧接着按本轮改动写入未发布摘要（task 标题、实现范围或 git 改动归纳）。禁止只建空文件或只留标题。
   - 没有 `VERSION`，且 changelog 也没有已发布版本段：创建 `VERSION`，内容只有一行 `0.0.1`。这就是本轮目标版本，禁止再递增。
   - 没有 `VERSION`，但 changelog 已有发布段：取最新发布版本作为当前版本，再按规则递增，并补写 `VERSION`。
   - 已有 `VERSION`：本步不改内容，留到第二阶段按规则处理。
   - 用户显式给出合法版本时，以用户版本为准。

### 第一阶段：复用 checkpoint 核心

1. 按 `codev-checkpoint` 第一阶段流程执行其核心动作（任务定位、`docs/memory/AGENTS` 同步、`CHANGELOG` 未发布同步、收口范围确认），但不执行提交与 push。
2. 记录用户触发即表示实现收尾与人工验证已经完成；不读取或补齐验证证据，不运行 build/test/lint/typecheck 或脚本验证。
3. 将 `issue` 映射关系与 close 前置要求先记录在位，等版本阶段完成后再按顺序处理（先 comment 再 close）。
4. 若第一阶段失败，直接停止，不进入版本阶段；否则默认自动进入版本与 tag 阶段。

### 第二阶段：版本与 tag 收口

5. 读取仓库本地版本规则，先确定发版范围，再确认目标版本来源：
   - 发版范围以仓库本地版本规则为准，并且必须在选版本号之前做完。规则要求对照上次发版 tag 与 `HEAD` 的，对规则点名的每个仓库都要执行；工作区干净、没有未提交 diff，都不能跳过。漏掉规则要求发版的仓库，不得进入后面的 tag，也不得把这次 ship 报成完成。
   - 若用户给出显式版本，先验有效性后采用；
   - 若本轮新建 `VERSION` 且取首发 `0.0.1`：目标版本就是 `0.0.1`，不再递增；
   - 否则按本地规则自动递增；
   - 无本地规则时按三段或四段数字最后一段递增。
6. 执行版本同步与工件更新（默认自动执行）：
   - 更新根 `VERSION`（及本地约定的衍生版本工件）；本轮新建且首发时写入 `0.0.1`；
   - 将 checkpoint 阶段积累的未发布记录整理入本次版本日志，写入 `## <目标版本> - YYYY-MM-DD`（日期用收口当天）；本轮新建的 `CHANGELOG.md` 同样必须有这一段和具体条目，禁止空段；
   - 刚写入的这一整段（标题加条目）是本轮版本说明的唯一文本。提交正文、附注 tag、GitHub Release 都复用它，不另写一套摘要；
   - 按本地规则执行版本工件物化；没有定义则记录跳过；
   - 版本同步属于 ship 职责，但不能附带通用编译、测试或验证门禁。
7. 生成版本提交：
   - 将步骤 0 与步骤 6 的变更与第一阶段结果合并；
   - 在本阶段一次性进行最终收口提交。标题使用 `type: 具体工作摘要 (v<VERSION>)`；空一行后的提交正文复用同一份 changelog 版本段；
   - 提交前再次确认工作区和可提交范围。
   - 全仓推送，不看本地规则是否要求记指针。有改动的可见子仓先提交并 push。然后在包含这些子仓的根仓，把每个可见 submodule 目录里已 push 的当前 HEAD 用 `git add` 记成 gitlink（本轮没改的子仓也记入；HEAD 必须已在该子仓 origin 上）。根仓只有 gitlink 变化时也要提交并 push。这一步覆盖 checkpoint「本地规则未要求则不刷新指针」。根仓提交遵守根仓自己的版本规则，不因子仓发版而给根仓加版本后缀或 tag。
8. 提交后 issue 处理：
   - 合并阶段完成后按 issue 映射执行 `gh issue comment`；
   - 再执行 `gh issue close`。
9. Tag 与 GitHub Release：
   - 按规则生成 tag 名（默认 `v<目标VERSION>`）；
   - 推送前确认 tag 与 `VERSION` 一致；
   - 检查本地/远端是否已存在同名 tag，存在则阻塞；
   - 用 `git tag -a <tag> -F <说明文件>` 创建附注 tag。说明文件就是同一份 changelog 版本段。不要创建没有附注的轻量 tag，也不要只用 tag 名当附注；
   - 推送该 tag；
   - 远端是 GitHub 且 `gh` 可用时，在该仓库执行 `gh release create <tag> --title <tag> --notes-file <说明文件>`，让 Releases 页面显示新特性。不要使用 `--generate-notes`；
   - 同名 Release 已存在，或 Release 创建失败，则阻塞。不得把只有 tag、没有发版说明的结果报成完成；
   - 远端不是 GitHub，或没有 `gh`：附注 tag 仍然必须带上同一份说明并推送；汇报里写明 GitHub Release 未创建的原因；
   - 本轮没有版本 bump 的仓库不打这个 tag，也不创建 Release。说明只取该仓库自己的 changelog 版本段。
10. 返回汇报：
    - 回传第一阶段收口结果与第二阶段版本信息；
    - 若本轮新建了 `VERSION` 或 `CHANGELOG.md`，明确写出创建路径与目标版本；
    - 输出目标版本、版本工件变更、`CHANGELOG` 版本归并结果、附注 tag 推送结果，以及 GitHub Release 是否已用同一份说明创建。

## Stops / Failure Modes

- 第一阶段失败或被阻塞。
- 仓库本地版本规则要求发版的仓库被跳过。
- 版本规则不可解析，或显式版本不符合规则。
- 无法创建或写入 `VERSION` / changelog。
- `CHANGELOG` 归并目标在创建后仍无法定位。
- tag 已存在、附注 tag 没有版本说明，或 tag 推送失败。
- 远端是 GitHub 时，Release 已存在、说明缺失，或 `gh release create` 失败。
- 可见子仓已推送，但根仓 gitlink 提交或 push 失败。不得把这种情况报成收口完成。
