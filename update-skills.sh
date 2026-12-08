#!/usr/bin/env bash
# 이 파일과 같은 경로의 직속 하위 Git 저장소를 최신 GitHub Release로 갱신한다.
set -u
root=$(cd -- "$(dirname -- "$0")" && pwd) || exit 1
command -v gh >/dev/null || { echo "GitHub CLI(gh)가 필요합니다." >&2; exit 1; }

update_repo() (
    cd -- "$1" || exit 1
    origin=$(git remote get-url origin) || exit 1
    tag=$(gh release view --repo "$origin" --json tagName --jq .tagName) || exit 1
    git check-ref-format "refs/tags/$tag" || exit 1
    branch=$(git symbolic-ref --quiet --short HEAD)
    if [[ $branch != main ]]; then
        echo "현재 브랜치가 main이 아니어서 건너뜁니다." >&2
        exit 1
    fi
    changes=$(git status --porcelain --untracked-files=all) || exit 1
    if [[ -n $changes ]]; then
        echo "로컬 변경이 있어 건너뜁니다." >&2
        exit 1
    fi

    git fetch --no-tags origin "refs/tags/$tag:refs/tags/$tag" || exit 1
    target=$(git rev-parse --verify "refs/tags/${tag}^{commit}") || exit 1
    if [[ $(git rev-parse HEAD) == "$target" ]]; then
        echo "이미 최신 릴리스입니다 ($tag)."
        exit 0
    fi
    if ! git merge-base --is-ancestor HEAD "$target"; then
        echo "main에서 $tag까지 fast-forward할 수 없어 건너뜁니다." >&2
        exit 1
    fi
    git merge --ff-only "$target" || exit 1
    echo "main을 $tag 태그로 갱신했습니다."
)

status=0
for repo in "$root"/*/; do
    [[ "$repo" != "$root/pm-skills/" && -e "${repo}.git" ]] || continue
    name=${repo%/}
    echo "[${name##*/}]"
    update_repo "$repo" || status=1
done
exit "$status"
