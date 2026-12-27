# ws-base 스킬 환경

이 폴더는 Codex·Pi와 Claude Code에서 함께 쓰는 스킬을 관리한다. 각 스킬의 원본은 하위 Git 저장소에 한 번만 받고, 각 에이전트의 전역 스킬 폴더에는 심볼릭 링크를 만든다.

## 프로젝트에서 활용하기

- [스킬 구성과 개발 워크플로](docs/skill-workflow.md)에서 작업별 스킬 선택법, 예시 프롬프트, 개발 문서 관리 후보 비교를 확인한다.
- [프로젝트 문서 관리](docs/project-documentation.md)에서 PRD·아키텍처·설계의 경계, 모듈 문서와 ADR 예시, 기존 문서 정비 방법을 확인한다.

## 새 컴퓨터에서 복원

Git과 Bash가 있는 macOS 또는 Linux에서 이 설정 저장소를 클론한 뒤 실행한다. 클론 위치와 사용자 이름은 컴퓨터마다 달라도 된다.

```bash
cd ~/ws-base  # 이 설정 저장소를 클론한 경로
./setup-skills.sh
```

새로 받는 저장소는 `skills.lock`에 기록한 커밋으로 로컬 `main`을 만든다. 같은 스크립트를 다시 실행하면 이미 맞는 링크는 그대로 사용한다. 이미 있는 하위 저장소에서는 현재 체크아웃의 스킬을 바로 연결한다. 이때 원격 URL이나 커밋이 달라도 되고, 네트워크 접근도 필요 없다. 같은 이름의 다른 스킬과 충돌하면 해당 경로를 출력하고 중단한다.

### Windows에서 PowerShell로 설치

Git for Windows를 설치하고, 에이전트를 사용할 계정의 PowerShell에서 이 저장소를 클론한 폴더로 이동한다. PowerShell 7에서는 Windows 개발자 모드를 켜면 일반 권한으로 심볼릭 링크를 만들 수 있다. Windows PowerShell 5.1을 쓰거나 링크 생성 권한 오류가 나면 같은 계정에서 PowerShell을 관리자 권한으로 실행한다.

```powershell
.\setup-skills.ps1
Get-Item "$HOME\.agents\skills\archify", "$HOME\.claude\skills\archify" | Select-Object FullName, LinkType, Target
```

두 항목의 `LinkType`이 `SymbolicLink`이고 `Target`이 클론 안의 같은 `archify\archify` 폴더를 가리키면 연결된 것이다. 스킬 목록과 설치 기준 커밋은 Bash 설치와 같다.

## 회사 Ubuntu에서 Codex·Claude Code·Pi 사용

세 에이전트를 실행하는 일반 사용자 계정에서 `./setup-skills.sh`를 한 번 실행한다. 스크립트가 Ubuntu의 홈과 실제 클론 경로를 기준으로 링크를 만든다. Mac의 홈 디렉터리에 있는 링크를 복사할 필요가 없다.

| 에이전트 | 사용하는 전역 경로 | 설치 후 확인 |
|---|---|---|
| Codex | `~/.agents/skills/` | 새 세션에서 `$archify` 입력 후 스킬 선택 |
| Claude Code | `~/.claude/skills/` | 새 세션에서 `/archify` 검색 |
| Pi 0.54.0 이상 | `~/.agents/skills/` (Codex와 공유) | Pi에서 `/reload` 후 `/skill:archify` 검색 |

`pi --version`으로 회사 버전을 확인한다. Pi 0.54.0에서 공용 경로 자동 탐색이 추가됐다. 이전 버전을 고정해서 쓰는 경우에는 Pi의 스킬 설정에 공용 폴더를 추가하거나 지원 버전으로 갱신한다. [Pi 변경 기록](https://github.com/badlogic/pi-mono/blob/main/packages/coding-agent/CHANGELOG.md#0540---2026-02-19) · [Pi 스킬 문서](https://docs.pi.dev/latest/skills)

원격 저장소 없이 옮기려면 Mac의 설정 저장소에서 아래 명령을 실행한 뒤 생성된 파일을 Ubuntu로 전송한다.

```bash
git -C ~/ws-base bundle create ~/ws-base.bundle main
```

Ubuntu에서 번들을 홈에 두고 아래 명령을 실행한다. 이 번들에는 하위 저장소가 포함되지 않는다. GitHub 접근이 제한된 환경에서는 설정 저장소를 클론한 뒤 아래 표의 폴더 이름으로 사내 미러를 클론하거나 기존 체크아웃을 `.git`과 함께 복사한다. 표에 있는 폴더를 모두 준비하면 오프라인으로 설치할 수 있다.

```bash
git clone -b main ~/ws-base.bundle ~/ws-base
cd ~/ws-base
# 오프라인 설치 시 여기에 표의 하위 저장소를 준비한다.
./setup-skills.sh
```

## 설치되는 스킬

| 저장소 | 연결할 원본 폴더 | 현재 개수 |
|---|---|---:|
| superpowers | `skills/` 아래에서 `SKILL.md`가 있는 각 폴더 | 15 |
| archify | `archify/`, `archify-pr/` | 2 |
| addyosmani-agent-skills | `skills/documentation-and-adrs/` | 1 |
| obsidian-skills | `plugins/obsidian/skills/obsidian-markdown/` | 1 |
| pm-skills | `pm-execution/skills/` 아래의 `create-prd/`, `user-stories/`, `test-scenarios/` | 3 |
| ui-ux-pro-max-skill | `.claude/skills/` 아래의 `ui-ux-pro-max/`, `design-system/`, `ui-styling/` | 3 |
| vercel-agent-skills | `skills/react-best-practices/` | 1 |

[addyosmani/agent-skills](https://github.com/addyosmani/agent-skills)에서는 `documentation-and-adrs`만 연결한다. ADR 작성과 코드·문서 불일치 검토에 사용한다. Codex에서는 `$documentation-and-adrs`, Claude Code에서는 `/documentation-and-adrs`, Pi에서는 `/skill:documentation-and-adrs`로 호출한다.

Obsidian 스킬은 `obsidian-markdown`만 연결한다. Codex에서 `$obsidian-markdown`으로 노트의 위키링크, 임베드, 콜아웃, 속성을 편집할 수 있다.

PM Skills는 세 개만 연결한다. Codex에서는 `$create-prd`로 제품 요구사항 문서를 작성하고, `$user-stories`로 기능별 사용자 스토리와 인수 조건을 정리한 뒤 `$test-scenarios`로 검증 절차와 기대 결과를 작성할 수 있다. 설치 스크립트는 이 체크아웃의 `pm-execution`과 `pm-product-discovery`에서 연결한 이전 링크 중 설치 목록에서 빠진 것만 정리한다.

화면 설계와 사용성 검토에는 `ui-ux-pro-max`, 디자인 토큰과 컴포넌트 상태 정의에는 `design-system`, shadcn/ui와 Tailwind CSS로 화면을 구현할 때는 `ui-styling`을 사용할 수 있다.

React 스킬은 원본 `SKILL.md`에 선언된 이름인 `vercel-react-best-practices`로 연결된다. 설치 스크립트를 다시 실행하면 이 체크아웃에서 연결했던 `web-design-guidelines` 링크가 제거된다.

각 스킬은 Codex·Pi용 `~/.agents/skills/`와 Claude Code용 `~/.claude/skills/`에 같은 이름으로 연결된다. 복원 범위는 위 저장소의 스킬이다. 에이전트 앱, 플러그인, 계정 설정은 컴퓨터별로 관리한다.

설치 후 Archify는 Node.js 18 이상, UI/UX 검색은 Python 3으로 확인할 수 있다.

```bash
node ~/.agents/skills/archify/bin/archify.mjs doctor
python3 -B ~/.agents/skills/ui-ux-pro-max/scripts/search.py "keyboard focus" --domain ux -n 1
```

## 최신 릴리스로 갱신

GitHub CLI(`gh`)에서 릴리스를 조회할 수 있는 상태에서 실행한다.

```bash
./update-skills.sh
```

Windows PowerShell에서는 같은 폴더에서 아래 명령을 실행한다.

```powershell
.\update-skills.ps1
```

업데이트 스크립트는 직속 하위 Git 저장소마다 최신 GitHub 릴리스를 확인한다. 작업 트리가 깨끗한 `main`에서 fast-forward 가능한 경우에만 갱신한다. 현재 커밋이 릴리스보다 앞서면 건너뛴다. 링크는 갱신된 파일을 바로 가리킨다. 갱신 후 새로 추가된 스킬 폴더도 연결하려면 Windows에서는 `.\setup-skills.ps1`, macOS·Linux에서는 `./setup-skills.sh`를 다시 실행한다.

## 다른 컴퓨터에도 같은 버전 적용

`skills.lock`의 각 줄은 폴더 이름, 원격 URL, 커밋 SHA 순서다. 최신 릴리스 갱신과 설치 기준 버전 변경은 별도다. 검증한 버전을 다음 설치의 기준으로 삼으려면 해당 저장소에서 `git rev-parse HEAD`를 실행하고 그 SHA를 `skills.lock`에 반영해 커밋한다.

이미 설치한 다른 컴퓨터에서는 이 설정 저장소를 갱신한 뒤 변경된 하위 저장소에서 `git fetch origin`과 `git merge --ff-only <기록한-SHA>`를 실행하고 `./setup-skills.sh`로 링크를 확인한다.

Git으로 공유할 파일은 `README.md`, `docs/`의 문서, `.gitignore`, `skills.lock`, `setup-skills.sh`, `setup-skills.ps1`, `update-skills.sh`, `update-skills.ps1`이다. 하위 저장소는 `.gitignore`로 제외한다.
