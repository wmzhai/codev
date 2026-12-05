#!/usr/bin/env bash
# 把 memory/ 里可机械判定的约束落成检查，相应文字不再写进 memory/。
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd "$REPO_ROOT"

ENTRY_MAX_BYTES=1024
MEMORY_MAX_BYTES=4096
ENTRIES=(AGENTS.md .grok/rules/memory.md .claude/rules/memory.md .cursor/rules/memory.mdc .agents/rules/memory.md)

errors=0
fail() {
  echo "FAIL: $*" >&2
  errors=$((errors + 1))
}

bytes() { wc -c <"$1" | tr -d ' '; }

# 1. 五份宿主入口存在且足够短；不得出现 CLAUDE.md
for entry in "${ENTRIES[@]}"; do
  if [[ ! -f "$entry" ]]; then
    fail "missing host entry: $entry"
    continue
  fi
  size="$(bytes "$entry")"
  ((size <= ENTRY_MAX_BYTES)) || fail "$entry is ${size}B (> ${ENTRY_MAX_BYTES}B)"
done
[[ ! -e CLAUDE.md ]] || fail "CLAUDE.md should not exist"
[[ -f memory/README.md ]] || fail "missing memory/README.md"
[[ -f memory/core/invariants.md ]] || fail "missing memory/core/invariants.md"

# 2. memory/ 总量预算
memory_total=0
while IFS= read -r f; do
  memory_total=$((memory_total + $(bytes "$f")))
done < <(find memory -type f -name '*.md')
((memory_total <= MEMORY_MAX_BYTES)) || fail "memory/ is ${memory_total}B (> ${MEMORY_MAX_BYTES}B)"

# 3. memory/ 与入口里反引号引用的仓库路径必须真实存在
#    只检查首段是仓库根下已有条目的路径（如 memory/、docs/、test/），裸文件名与相对片段跳过
while IFS= read -r f; do
  while IFS= read -r ref; do
    case "$ref" in
      *'<'* | *'*'* | *'$'* | '~'* | /* | *' '*) continue ;;
    esac
    [[ "$ref" == */* && -e "${ref%%/*}" ]] || continue
    [[ -e "$ref" ]] || fail "$f references missing path: $ref"
  done < <(grep -o '`[^`]*`' "$f" | tr -d '`' | sed 's#^\./##')
done < <({ find memory -type f -name '*.md'; printf '%s\n' "${ENTRIES[@]}"; })

# 4. 受管 skill 注册表一致：setup == smoke test == skills/*/SKILL.md
read_managed() {
  sed -n 's/^MANAGED_SKILLS=(\(.*\))$/\1/p' "$1" | tr ' ' '\n' | sort
}
setup_list="$(read_managed setup)"
smoke_list="$(read_managed test/setup-smoke.sh)"
dir_list="$(find skills -mindepth 2 -maxdepth 2 -name SKILL.md | awk -F/ '{print $2}' | sort)"
[[ -n "$setup_list" ]] || fail "cannot parse MANAGED_SKILLS from setup"
[[ "$setup_list" == "$smoke_list" ]] || fail "MANAGED_SKILLS differs between setup and test/setup-smoke.sh"
[[ "$setup_list" == "$dir_list" ]] || fail "MANAGED_SKILLS differs from skills/*/SKILL.md: setup=[$(echo $setup_list)] dirs=[$(echo $dir_list)]"

# 5. 每个受管 skill 的配套文件、命名与导航
for name in $setup_list; do
  skill="skills/$name/SKILL.md"
  [[ -f "$skill" ]] || continue
  fm_name="$(sed -n '2,5s/^name: *//p' "$skill" | head -n1)"
  [[ "$fm_name" == "$name" ]] || fail "$skill name '$fm_name' != directory '$name'"
  sed -n '2,5p' "$skill" | grep -Eq '^description: *.{20,}' || fail "$skill missing description"
  [[ -f "skills/$name/agents/openai.yaml" ]] || fail "missing skills/$name/agents/openai.yaml"
  [[ -f "docs/skills/$name.md" ]] || fail "missing docs/skills/$name.md"
  grep -Fq "$name" README.md || fail "README.md does not mention $name"
  grep -Fq "$name" docs/skills/README.md || fail "docs/skills/README.md does not mention $name"
done

# 6. 受管 skill 不写死本机绝对路径
if grep -rEn '/Users/[A-Za-z]|/home/[A-Za-z]' skills >/dev/null; then
  fail "skills/ contains hard-coded absolute home paths: $(grep -rEln '/Users/[A-Za-z]|/home/[A-Za-z]' skills | tr '\n' ' ')"
fi

# 7. codev-memorize 必须保留“机制优先”原则
grep -Fq '## 机制优先：能强制就不写成文字' skills/codev-memorize/SKILL.md \
  || fail "skills/codev-memorize/SKILL.md lost the 机制优先 section"

# 8. 测试不得反向钉死 memory/ 的措辞（断言应指向事实源）
if grep -En 'assert_(not_)?contains +"memory/' test/*.sh >/dev/null; then
  fail "tests pin wording in memory/: $(grep -Eln 'assert_(not_)?contains +"memory/' test/*.sh | tr '\n' ' ')"
fi

((errors == 0)) || exit 1
echo "memory lint checks passed (memory/=${memory_total}B)"
