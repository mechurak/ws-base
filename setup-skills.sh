#!/usr/bin/env bash
set -eu
root=$(cd -- "$(dirname -- "$0")" && pwd -P)

while read -r name url commit; do
    repo="$root/$name"
    if [[ ! -e "$repo" && ! -L "$repo" ]]; then
        git clone --no-checkout "$url" "$repo"
        git -C "$repo" switch -C main "$commit"
    elif [[ ! -e "$repo/.git" ]] || ! git -C "$repo" rev-parse --verify --quiet 'HEAD^{commit}' >/dev/null; then
        echo "유효한 Git 체크아웃이 아닙니다: $repo" >&2
        exit 1
    fi
done < "$root/skills.lock"

sources=(
    "$root"/superpowers/skills/*/SKILL.md
    "$root"/archify/{archify,archify-pr}/SKILL.md
    "$root"/addyosmani-agent-skills/skills/documentation-and-adrs/SKILL.md
    "$root"/obsidian-skills/plugins/obsidian/skills/obsidian-markdown/SKILL.md
    "$root"/pm-skills/pm-execution/skills/{create-prd,user-stories,test-scenarios}/SKILL.md
    "$root"/ui-ux-pro-max-skill/.claude/skills/{ui-ux-pro-max,design-system,ui-styling}/SKILL.md
    "$root"/vercel-agent-skills/skills/react-best-practices/SKILL.md
)

for dest in "$HOME/.agents/skills" "$HOME/.claude/skills"; do
    mkdir -p "$dest"
    for file in "${sources[@]}"; do
        [[ -f "$file" ]] || { echo "스킬 파일을 찾을 수 없습니다: $file" >&2; exit 1; }
        src=${file%/SKILL.md}
        name=${src##*/}
        if [[ "$src" == "$root/vercel-agent-skills/skills/react-best-practices" ]]; then
            name=vercel-react-best-practices
        fi
        link="$dest/$name"
        if [[ -L "$link" && "$link" -ef "$src" ]]; then
            continue
        fi
        if [[ -e "$link" || -L "$link" ]]; then
            echo "같은 이름의 파일이나 다른 링크가 있습니다: $link" >&2
            exit 1
        fi
        ln -s "$src" "$link"
    done

    # 이 체크아웃에서 연결한 스킬 중 설치 목록에서 빠진 링크만 정리한다.
    for link in "$dest"/*; do
        [[ -L "$link" ]] || continue
        name=${link##*/}
        target=$(readlink "$link")
        case "$target" in
            "$root/vercel-agent-skills/skills/web-design-guidelines")
                if [[ "$name" == web-design-guidelines ]]; then
                    unlink "$link"
                fi
                ;;
            "$root/pm-skills/pm-execution/skills/$name"|"$root/pm-skills/pm-product-discovery/skills/$name")
                for file in "${sources[@]}"; do
                    [[ "$file" == "$target/SKILL.md" ]] && continue 2
                done
                unlink "$link"
                ;;
        esac
    done
done
echo "에이전트 경로 두 곳에 스킬 ${#sources[@]}개씩 연결했습니다."
