#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
codex_home="${CODEX_HOME:-$HOME/.codex}"
skill_target="$codex_home/skills/loop-engineering"
agents_file="$codex_home/AGENTS.md"
start_marker='<!-- loop-engineering:start -->'
end_marker='<!-- loop-engineering:end -->'

mkdir -p "$codex_home/skills"
rm -rf "$skill_target"
cp -R "$repo_dir/loop-engineering" "$skill_target"

touch "$agents_file"
tmp_file="$(mktemp)"
awk -v start="$start_marker" -v end="$end_marker" '
  $0 == start { skipping = 1; next }
  $0 == end { skipping = 0; next }
  !skipping { print }
' "$agents_file" > "$tmp_file"

while [[ -s "$tmp_file" ]] && [[ "$(tail -c 1 "$tmp_file" | wc -l | tr -d ' ')" == "0" ]]; do
  printf '\n' >> "$tmp_file"
done
printf '\n' >> "$tmp_file"
cat "$repo_dir/codex-global-rule.md" >> "$tmp_file"
printf '\n' >> "$tmp_file"
mv "$tmp_file" "$agents_file"

printf 'Installed Skill: %s\n' "$skill_target"
printf 'Updated global instructions: %s\n' "$agents_file"
printf 'Restart Codex or begin a new task to load the changes.\n'
