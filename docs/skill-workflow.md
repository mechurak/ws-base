# 스킬 구성과 개발 워크플로

[설치 현황](../README.md#설치되는-스킬) · [예시 프롬프트](#예시-프롬프트) · [개발 문서 관리 후보 비교](#개발-문서-관리-후보-비교) · [프로젝트 문서 관리](project-documentation.md)

**ws-base는 7개 저장소에서 스킬 26개를 연결한다.** 제품 정책은 PM Skills, 변경 설계와 실행은 Superpowers, 현재 구현 계약과 결정 근거의 갱신은 `documentation-and-adrs`에 맡긴다. 도표가 필요할 때 Archify를 쓴다.

가장 큰 공백은 기존 코드를 읽어 모듈 경계와 불변 조건을 처음 찾아내는 일이다. 이때는 에이전트에 [코드 분석 범위와 근거](project-documentation.md#모듈-문서-예시)를 지정한다. 문서 스킬은 그 결과를 검토하고 유지하는 데 쓴다. 전용 스킬이나 별도 템플릿 저장소를 만들 필요는 없다.

## 작업 크기에 따라 시작점 고르기

| 상황 | 권장 순서 | 남길 것 |
|---|---|---|
| 오탈자, 경로 수정 | 원본 확인 → 해당 문장 수정 → 링크·명령 검사 | 기존 문서의 변경분 |
| 의도가 명확한 결함 | 재현·원인 확인 → 실패 테스트 → 수정 → 검증 | 회귀 테스트와 코드. 기존 설명이 틀릴 때만 문서 수정 |
| 새로운 사용자 동작 | 담당 PRD 확인 → 인수 조건 합의 → 설계 → 계획 → 구현·검증 → 사용자 안내 갱신 | 바뀐 정책과 동작, 필요한 설계·계획 |
| 짧은 수정이라도 저장 호환성, 공유 API, 주문 처리 등 영향이 큰 변경 | 소비자·제약 조사 → 설계 검토 → 필요시 ADR → 계획 → 양쪽 경로 검증 → 현재 계약 갱신 | 영향을 받는 계약, 테스트, 필요한 결정 근거 |
| 기존 프로젝트 문서 정비 | 문서 목록 확인 → 대표 경로 하나 추적 → 코드·테스트 대조 → 기존 문서 보완 | 확인한 사실, 근거 링크, 남은 의문 |

먼저 저장소의 작업 지침을 읽는다. 작은 수정의 생략 범위와 필요한 승인, 별도 작업 공간, 커밋·게시 여부는 해당 프로젝트와 사용자 요청에 맞춘다. 아래 표는 작업별 선택을 돕는다. 모든 행을 매번 실행하면 같은 내용을 여러 번 작성하게 된다.

## 단계별 역할과 산출물

| 시점 | 스킬 | 맡길 일과 다음 단계 |
|---|---|---|
| 문제와 범위를 정할 때 | PM `create-prd` | 목표·대상·범위·성공 기준을 짧은 PRD로 만든다. 기존 기능이면 담당 절을 먼저 고친다. |
| 기능을 나눌 때 | PM `user-stories` | 사용자 행동과 인수 조건을 구체화해 설계에 넘긴다. PRD나 이슈 안에 둘 수 있다. |
| 경계 사례가 많을 때 | PM `test-scenarios` | 사전 조건·조작·기대 결과를 만든다. 자동화할 사례는 테스트로 옮기고 관찰이 필요한 사례만 수동 검증에 남긴다. |
| 동작이나 경계를 설계할 때 | Superpowers `brainstorming` | PRD와 현재 구조에서 대안·실패 경로·검증 범위를 정리한다. 검토한 설계를 `docs/superpowers/specs/`에 둔다. |
| 흐름이 복잡할 때 | `archify` | 코드나 설계를 근거로 상태·시퀀스·데이터 흐름을 그린다. 제안과 현재 동작을 구분하고 필요한 문서 한 곳에서 관리한다. |
| 화면을 설계·검토할 때 | `ui-ux-pro-max` | 조작 흐름·접근성·반응형 기준을 설계와 화면 검증에 반영한다. |
| 여러 화면이 규칙을 공유할 때 | `design-system` | 토큰과 컴포넌트별 상태를 정한다. 기존 토큰·컴포넌트 명세를 재사용한다. |
| 구현 순서를 정할 때 | Superpowers `writing-plans` | 승인된 설계를 파일·테스트·검증 명령 단위로 나눠 `docs/superpowers/plans/`에 둔다. 관련 문서 갱신도 같은 계획에 넣는다. |
| 계획을 실행할 때 | Superpowers `executing-plans` 또는 `subagent-driven-development` | 직접 순서대로 실행하거나, 위임이 허용되고 도구가 있으면 독립 작업을 나누고 결과를 검토한다. 한 경로를 선택한다. |
| 결함 조사와 동작 구현 | Superpowers `systematic-debugging`, `test-driven-development` | 결함은 재현과 원인 확인부터 한다. 인수 조건·불변 조건을 실패하는 테스트로 표현하고 구현 후 통과를 확인한다. |
| 화면 구현 | `ui-styling` | shadcn/ui·Tailwind 등 해당 기술을 쓸 때 디자인 규칙을 실제 레이아웃과 상호작용에 적용한다. |
| React·Next.js 구현과 리뷰 | `vercel-react-best-practices` | 데이터 요청 순서, 렌더링, 번들 비용을 검토하고 필요한 부분을 측정·개선한다. C++·Canvas 작업에서는 생략한다. |
| 결정 시점과 구현 확정 후 | `documentation-and-adrs` | 중요한 대안 선택은 ADR로, 검증한 인터페이스·제약은 기존 아키텍처 문서로 연결한다. 사용법과 문서 불일치도 확인한다. |
| 변경 검토 | Superpowers `requesting-code-review`, `receiving-code-review` | 요구 충족 여부와 결함을 검토하고, 피드백을 코드·테스트로 확인한 뒤 반영한다. 계약이 달라지면 문서도 다시 확인한다. |
| 여러 경계를 넘는 변경 리뷰 | `archify-pr` | `archify`를 이용해 diff의 영향 범위를 그린다. PR 설명용 그림은 검토용으로 두고 게시 여부는 별도 요청을 따른다. |
| 완료 보고와 인계 | Superpowers `verification-before-completion`, `finishing-a-development-branch` | 최신 검사 결과와 미검증 범위를 제시하고 통합·보존 방법을 결정한다. 구현 검증과 배포 확인을 구분한다. |
| 개인 노트 편집 | `obsidian-markdown` | Obsidian 속성·위키링크·임베드가 필요할 때 쓴다. 공유 문서에는 일반 Markdown 상대 링크를 기본으로 쓴다. |

Superpowers의 나머지 스킬은 필요할 때만 쓴다. `using-superpowers`로 적용할 절차를 찾고, 격리가 필요한 경우 `using-git-worktrees`로 작업 공간을 준비한다. `dispatching-parallel-agents`는 서로 독립적인 문제를 병렬 조사할 때 쓴다. `diagnosing-superpowers`는 절차가 반복되거나 누락된 원인을 조사하고, `writing-skills`는 스킬 자체를 개발·검증할 때 쓴다.

## 예시 프롬프트

예시는 Codex의 `$이름` 표기다. 같은 폴더를 연결한 Claude Code에서는 `/이름`, Pi에서는 `/skill:이름`으로 해당 스킬을 선택한다. 각 예시는 앞 단계의 결과를 확인한 뒤 이어서 사용한다.

### 기능 추가 예시 — 보고서 CSV 내보내기

가상의 요구는 “화면에 적용한 필터를 다운로드에도 유지한다”이다.

1. **제품 범위** — “`$create-prd`로 기존 보고서 PRD에서 내보내기 범위만 보완해 줘. `$user-stories`로 현재 페이지와 필터 전체 중 어느 쪽인지 확인할 질문과 인수 조건을 정리해 줘.”
2. **설계** — “필터 전체로 합의했다. `$test-scenarios`로 빈 결과·권한 부족·페이지 경계를 짚고, `$brainstorming`으로 목록과 내보내기가 필터·권한 검사를 공유할 방법을 비교해 줘. 설계 검토까지만 진행해 줘.”
3. **계획과 구현** — “승인한 설계로 `$writing-plans`를 사용해 요청 파싱, 조회, 파일 응답, 안내 문구별 테스트와 갱신할 문서를 정리해 줘.” 계획 검토 후 “`$executing-plans`로 진행해 줘. `$test-driven-development`로 2페이지에서 내려받아도 허용된 전체 행만 담기는 실패 테스트부터 보여 줘.”
4. **문서와 리뷰** — “`$documentation-and-adrs`로 최종 diff와 테스트를 보고 필터 적용 범위, 권한 실패, 빈 결과를 기존 API 문서와 사용 가이드에 반영해 줘. 결정 근거가 설계에 충분하면 ADR은 생략해 줘. 리뷰 후 `$verification-before-completion`으로 실행한 검사와 남은 위험을 알려 줘.”

### 기존 코드에서 현재 계약 찾기

> 저장·복원 경로만 읽어 줘. 호출자에서 저장소까지 따라가며 누가 상태를 쓰는지, 어떤 입력을 거절하는지, 실패하면 원본이 남는지 정리해 줘. 각 주장에 코드 심볼과 테스트를 붙이고 설계에만 있는 내용은 따로 표시해 줘. 먼저 기존 문서에서 수정할 절과 빠진 내용만 제안해 줘.

### 불일치 검토와 ADR

> `$documentation-and-adrs`로 작업 트리와 기준 브랜치의 차이를 읽고 영향을 받는 문서의 문장, 실제 구현, 테스트 근거를 짝지어 줘. 확인한 불일치와 판단 보류를 구분해 줘. 승인된 제품 정책과 코드가 다르면 원인을 확인할 때까지 양쪽을 보존해 줘.

> 두 저장 방식 중 선택한 이유가 다음 버전의 이관에도 영향을 준다. 기존 ADR 위치와 번호를 확인하고 합의한 제약·대안·비용만 담은 ADR 초안을 만들어 줘. 현행 동작은 모듈 문서로 연결하고 결정되지 않은 사항을 표시해 줘.

## 개발 문서 관리 후보 비교

2026-12-27 조사. GitHub에서 공개 스킬을 검색하고, 기존 코드 분석·ADR·문서 유지 중 한 영역에 강점이 있는 대형 저장소 4곳에서 `SKILL.md` 11개를 읽었다. 아래 평가는 원문에 명시된 작업 절차와 필요한 파일을 기준으로 한다. 별 수는 저장소 전체에 대한 관심도다. 개별 스킬의 사용량이나 실행 성공률은 공개 지표로 확인하지 않았다.

### 저장소 활동과 배포

GitHub REST API의 `stargazers_count`, 기본 브랜치의 커밋, `gh release view`와 배포 태그의 파일 목록을 조회했다. 날짜는 UTC 기준이다. 활동량은 2026-11-27부터 조사 시점까지 조회한 커밋 수로, 첫 100건에서 끊었고 병합 커밋을 포함한다.

| 저장소 | Stars | 최근 커밋일 / 기간 내 건수 | GitHub Release와 선별 설치 판단 |
|---|---:|---|---|
| [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) | 126,955 | 12-22 / 100건 이상 | [0.6.21](https://github.com/addyosmani/agent-skills/releases/tag/0.6.21) · 12-22. 후보 파일이 기본 브랜치와 동일하다. |
| [github/awesome-copilot](https://github.com/github/awesome-copilot) | 42,477 | 12-23 / 100건 이상 | [공개 릴리스](https://github.com/github/awesome-copilot/releases) 0건. SHA로 복원 가능하지만 현재 갱신 절차는 실패한다. |
| [affaan-m/ECC](https://github.com/affaan-m/ECC) | 330,134 | 12-23 / 100건 이상 | [v2.2.3](https://github.com/affaan-m/ECC/releases/tag/v2.2.3) · 10-01. 아래 5개 중 3개 포함. 이후 추가된 관리 기능에 주의한다. |
| [mattpocock/skills](https://github.com/mattpocock/skills) | 358,368 | 12-27 / 57건 | [v1.3.2](https://github.com/mattpocock/skills/releases/tag/v1.3.2) · 10-29. 아래 두 스킬이 들어 있고 후속 용어 지침은 차이가 있다. |

### 개별 스킬의 강점과 한계

스킬 이름은 검토한 원문으로 연결된다. 날짜는 기본 브랜치의 해당 `SKILL.md` 경로에 마지막으로 기록된 2026년 커밋이다. 보조 파일만 바뀐 경우는 포함하지 않는다.

| 스킬 / 최근 수정 | 잘하는 일 | ws-base에서 고려할 점 |
|---|---|---|
| Addy [documentation-and-adrs](https://github.com/addyosmani/agent-skills/blob/0.6.21/skills/documentation-and-adrs/SKILL.md) · 12-02 | 기존 ADR 경로·번호·형식 존중, 대안·결과·대체 이력, API·README·문구 검증, Git 이력 점검 | 독립 Markdown 한 파일. 모듈 전체를 역추적해 불변 조건을 찾는 절차는 약하다. |
| GitHub [architecture-blueprint-generator](https://github.com/github/awesome-copilot/blob/72b50b3a8e3730d0d4f715cb8202740894414f74/skills/architecture-blueprint-generator/SKILL.md) · 02-24 | 설정·import·통신·계층에서 책임, 제공·소비 인터페이스, 의존 위반과 데이터 흐름을 뽑는 데 가장 구체적 | 큰 `Project_Architecture_Blueprint.md`가 기존 설계·도표와 겹친다. 그림 생략 가능. 코드만 보고 과거 결정 이유를 단정할 위험이 있다. |
| GitHub [oo-component-documentation](https://github.com/github/awesome-copilot/blob/72b50b3a8e3730d0d4f715cb8202740894414f74/skills/oo-component-documentation/SKILL.md) · 03-15 | 컴포넌트의 API·예외·생명주기·흐름을 분석하고 새 문서와 기존 문서 갱신을 구분 | `assets/`와 `references/`가 필요하다. 객체 중심 양식과 Mermaid는 작은 모듈에 과할 수 있다. ADR 관리는 별도다. |
| GitHub [docs-sync-audit](https://github.com/github/awesome-copilot/blob/72b50b3a8e3730d0d4f715cb8202740894414f74/skills/docs-sync-audit/SKILL.md) · 09-07 | 문장과 코드 양쪽 근거, 누락 추정, 영향도, 미검토 범위를 분리한다. 불일치 조사에 가장 적합하다. | 기본은 읽기 전용이고 요청 시 수정한다. 동봉 Python 검사는 링크·명령·환경 변수 위주다. 신규 구조 설명과 ADR 관리 범위는 좁다. |
| ECC [codebase-onboarding](https://github.com/affaan-m/ECC/blob/v2.2.3/skills/codebase-onboarding/SKILL.md) · 06-11 | 진입점·디렉터리·요청 하나의 흐름을 빠르게 파악 | 온보딩 안내와 `CLAUDE.md` 생성 중심이라 기존 README·AGENTS와 겹친다. |
| ECC [living-docs-governance](https://github.com/affaan-m/ECC/blob/v2.2.3/skills/living-docs-governance/SKILL.md) · 10-25 | 규칙·지도·상태·이력을 기존 문서에 배정하고 바뀐 곳만 갱신한다. 장기 프로젝트 정비에 유용하다. | 상세 인터페이스나 ADR 작성은 다른 스킬이 맡는다. 모듈 연계 지침은 릴리스 이후 추가됐다. |
| ECC [architecture-decision-records](https://github.com/affaan-m/ECC/blob/v2.2.3/skills/architecture-decision-records/SKILL.md) · 09-27 | 번호·승인·색인·교체를 명시하는 ADR 전용 절차 | `docs/adr/`, 색인과 템플릿, 별도 승인 절차를 전제한다. 다른 문서의 최신화는 다루지 않는다. |
| ECC [docs-governance](https://github.com/affaan-m/ECC/blob/88e768f5966094ce7ee163d205ce61c0a566ae31/skills/docs-governance/SKILL.md) · 10-25 | 역할별 스킬 선택과 Python 기반 링크·ADR 색인·근거 검사, 수동 의미 대조 | v2.2.3에 없다. 관련 ECC 스킬을 추가해야 위임 경로를 활용할 수 있다. |
| ECC [module-governance](https://github.com/affaan-m/ECC/blob/88e768f5966094ce7ee163d205ce61c0a566ae31/skills/module-governance/SKILL.md) · 10-29 | 모듈 책임·상태 소유자·소비자·제약을 확인하고 기존 계약에 연결 | v2.2.3에 없다. 영향 분석·계약·감사 등을 여러 ECC 스킬에 맡겨 단독 사용이 어렵다. |
| Matt [domain-modeling](https://github.com/mattpocock/skills/blob/v1.3.2/skills/engineering/domain-modeling/SKILL.md) · 12-23 | 용어 충돌을 사례·코드로 확인하고 되돌리기 어려운 선택에만 ADR을 제안 | `GLOSSARY.md`와 `docs/adr/` 중심. 용어 합의가 PM·설계 대화와 겹치며 구현 흐름은 별도로 기술해야 한다. |
| Matt [grill-with-docs](https://github.com/mattpocock/skills/blob/v1.3.2/skills/engineering/grill-with-docs/SKILL.md) · 08-15 | 설계 질의와 도메인 모델링 연결 | `Skill` 도구로 `grilling`과 `domain-modeling`을 호출한다. 단독 연결과 세 환경 공통 운용에 불리하며 `brainstorming`과 중복된다. |

### 한 개만 고르는 이유

- **지속 관리**에 가장 많은 시간이 든다고 보고, 기존 구조를 존중하면서 ADR과 문서 검토를 함께 제공하는 Addy를 골랐다. [실행 평가 사례](https://github.com/addyosmani/agent-skills/blob/0.6.21/evals/cases/documentation-and-adrs.json)에 ADR, 설명 수정, 낡은 문서와 변경 이력 보존이 포함된다. [드리프트 점검 도입](https://github.com/addyosmani/agent-skills/releases/tag/0.6.16) 이후 [얕은 복제의 경계 처리](https://github.com/addyosmani/agent-skills/commit/3ae8214c13f7891e167305629e86b9d2e8bf2f3f)도 수정됐다. 평가 사례의 존재와 실제 통과 여부는 구분한다.
- **초기 분석**이 반복되면 GitHub의 Blueprint, **기존 모듈 갱신**이 주된 병목이면 OO Component, **잘못된 사용법 탐지**가 잦으면 Docs Sync Audit을 다시 검토한다. 현재는 세 후보 모두 Release 제약이 있다. 문서의 소유권이 자주 충돌할 때는 ECC의 Living Docs가 차선이다.
- **불변 조건**은 모든 후보에서 별도 확인이 필요하다. 호출자·금지된 의존·실패 분기와 이를 지키는 테스트를 짝짓는다. Git에서 문서가 더 최근이어도 틀린 문장이 남을 수 있다. [구현 변경 시 점검법](project-documentation.md#구현-변경-시-점검법)을 함께 쓴다.

### 호환성과 설치 방식

[Codex](https://learn.chatgpt.com/docs/build-skills), [Claude Code](https://code.claude.com/docs/en/skills), [Pi](https://docs.pi.dev/latest/skills)의 스킬 형식과 [현재 연결 경로](../README.md#설치되는-스킬)를 기준으로 판단했다. 세 환경에서 설치·실행한 결과는 아니다.

1. Addy의 선택 폴더에는 `name`과 `description`이 있는 `SKILL.md`만 있고 전용 도구나 다른 스킬 호출이 필요 없다. [상위 저장소](https://github.com/addyosmani/agent-skills)는 Codex·Claude Code 설치를 안내한다. Pi는 공용 형식과 경로 기반으로 호환을 예상한다. 이력 예시는 Git과 POSIX 셸을 사용한다. Windows에서는 Git Bash 등에서 확인한다.
2. 다른 후보도 Markdown 폴더를 연결할 수 있다. 상대 경로로 읽는 양식·스크립트는 폴더째 유지해야 한다. 전용 도구 호출, 다른 스킬로의 위임, `CLAUDE.md` 자동 생성은 각 환경에서 별도로 확인한다.
3. [skills.lock](../skills.lock)에 릴리스의 **커밋 SHA**를 기록하고 [.gitignore](../.gitignore)에서 하위 저장소를 제외한다. [Bash](../setup-skills.sh)와 [PowerShell](../setup-skills.ps1) 설치 스크립트는 `addyosmani-agent-skills/skills/documentation-and-adrs` 폴더만 연결한다. 상위 저장소의 플러그인이나 훅은 활성화하지 않는다.
4. [업데이트](../update-skills.sh)는 직속 Git 저장소마다 최신 Release 태그를 조회하고 깨끗한 `main`에서 fast-forward할 수 있을 때만 진행한다. 릴리스 없는 저장소는 전체 명령도 실패 상태로 끝난다. 갱신은 lock을 고치지 않으며 기존 체크아웃은 설치 시 그대로 쓰인다. 설치 기준을 갱신할 때는 세 에이전트에서 스킬 이름을 확인하고 기존 ADR 번호 유지, 낡은 설명 감지, 이력이 불충분한 경우의 처리 방식을 작은 예제로 검증한다.
