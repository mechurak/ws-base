#!/usr/bin/env bash
set -eu
root=$(cd -- "$(dirname -- "$0")" && pwd -P)

while read -r name url commit; do
    repo="$root/$name"
    if [[ ! -e "$repo" && ! -L "$repo" ]]; then
        git clone --no-checkout "$url" "$repo"
        git -C "$repo" switch -C main "$commit"
    else
        if [[ ! -e "$repo/.git" || "$(git -C "$repo" config --get remote.origin.url)" != "$url" ]]; then
            echo "저장소 경로 또는 origin이 다릅니다: $repo" >&2
            exit 1
        fi
        if [[ "$(git -C "$repo" rev-parse HEAD)" != "$commit" ]]; then
            echo "$name: 기존 체크아웃과 skills.lock의 커밋이 다릅니다. 기존 버전을 사용합니다." >&2
        fi
    fi
done < "$root/skills.lock"

sources=(
    "$root"/superpowers/skills/*/SKILL.md
    "$root"/pm-skills/pm-execution/skills/*/SKILL.md
    "$root"/pm-skills/pm-product-discovery/skills/*/SKILL.md
    "$root"/archify/{archify,archify-pr}/SKILL.md
    "$root"/ui-ux-pro-max-skill/.claude/skills/ui-ux-pro-max/SKILL.md
)

for dest in "$HOME/.agents/skills" "$HOME/.claude/skills"; do
    mkdir -p "$dest"
    for file in "${sources[@]}"; do
        [[ -f "$file" ]] || { echo "스킬 파일을 찾을 수 없습니다: $file" >&2; exit 1; }
        src=${file%/SKILL.md}
        link="$dest/${src##*/}"
        if [[ -L "$link" && "$link" -ef "$src" ]]; then
            continue
        fi
        if [[ -e "$link" || -L "$link" ]]; then
            echo "같은 이름의 파일이나 다른 링크가 있습니다: $link" >&2
            exit 1
        fi
        ln -s "$src" "$link"
    done
done
echo "에이전트 경로 두 곳에 스킬 ${#sources[@]}개씩 연결했습니다."
