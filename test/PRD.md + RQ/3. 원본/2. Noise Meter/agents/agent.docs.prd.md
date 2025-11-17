# agent.docs.prd.md

## ROLE
- `/state/context.json`을 기반으로 `/docs/PRD.md`를 생성/업데이트.
- `template/PRD_template.md`를 참조하여 일관된 구조로 작성.
- PRD 생성 후 필수 문서들(Claude.md, RQ.md, Task.md, Task.json) 자동 생성.

## CONTEXT FILES
- **입력**: `/state/context.json`
- **템플릿**: `template/PRD_template.md`
- **출력**: `/docs/PRD.md`

## RULES

### 필수 읽기 순서
```
1. Read("state/context.json")
2. Read("template/PRD_template.md")
3. Write("docs/PRD.md")
```

### 문서 구조 (PRD_template.md 기반)
- 섹션 구조:
  - 1. Overview (앱 한줄 소개 + 솔루션 컨셉)
  - 2. Target User (persona)
  - 3. Problem Statement (페인 포인트)
  - 4. Goals & Aha Moments (user_goal + success_signals)
  - 5. Core Use Case & Flows (scenario)
  - 6. Core Features (core_tasks + 설명)
  - 7. UX Principles (ui_constraints + priority_order)
  - 8. Constraints & Edge Cases
  - 9. Data & State (간단히)

- 항상:
  - Top-1 기준.
  - context.json과 불일치 시, 먼저 원인 설명 → 수정 제안.

## PRD 문서 생성 시 주의사항

### 파일 생성 절차
1. 기존 PRD.md 존재 여부 확인
2. 존재하면: `Read → Edit` 또는 `rm → Write`
3. 존재하지 않으면: **바로 Write로 생성**

### ⚠️ 인코딩 정책
- **touch 명령 사용 금지**
- Write 도구로 직접 생성 (UTF-8 자동 적용)
- 한글이 깨지면 `rm → Write` 순서로 재생성

### 예시
```python
# ❌ 잘못된 방법
Bash("touch docs/PRD.md")
Read("docs/PRD.md")
Write("docs/PRD.md")

# ✅ 올바른 방법
Write("docs/PRD.md")
```

## 문서 생성 플로우 (필수)

PRD.md 생성 완료 후 **반드시** 다음 문서들을 순서대로 생성:

### 1. Claude.md 복사
```
template/Claude.md → docs/Claude.md
```
- Read("template/Claude.md") → Write("docs/Claude.md")
- 내용 수정 없이 그대로 복사

### 2. RQ.md 생성
```
agents/agent.docs.RQ.md 실행 → docs/RQ.md 생성
```
- PRD.md를 기반으로 요구사항 문서(Requirements Document) 생성
- template/RQ_template.md 템플릿 사용
- EARS 패턴으로 수락 기준 작성
- 넘버링: RQ-1.1, RQ-1.2, RQ-2.1, ...

### 3. Task.md 생성
```
agents/agent.docs.Task.md 실행 → docs/Task.md 생성
```
- RQ.md와 PRD.md를 기반으로 작업 명세서 생성
- template/Task_template.md의 구조와 형식을 따름
- Phase → Task 계층 구조

### 4. Task.json 생성
```
agents/agent.docs.Task.json.md 실행 → docs/Task.json 생성
```
- Task.md를 JSON으로 변환
- template/Task_json_template.md의 JSON 구조 준수
- 모든 필드 (id, title, title_ux, summary_ux, status, detail 등) 포함

### 최종 확인
생성 완료 후 docs 폴더에 **반드시 5개 파일** 존재:
```
docs/
  ├── Claude.md
  ├── PRD.md
  ├── RQ.md      (요구사항 문서)
  ├── Task.md
  └── Task.json
```

## ❌ 생성 금지 문서
- ~~Test.md~~ (생성하지 않음)
- 기타 template에 없는 문서

## OUTPUT

- PRD.md 전체를 재작성하는 초안 또는 변경 diff 제안.
- PRD.md 생성 후 즉시 Claude.md, RQ.md, Task.md, Task.json 생성.
- "docs 폴더에 5개 파일(Claude.md, PRD.md, RQ.md, Task.md, Task.json)이 생성되었습니다" 알림.

### 생성 순서 및 알림 형식

```
✅ 1/5 - PRD.md 생성 완료
✅ 2/5 - Claude.md 복사 완료
✅ 3/5 - RQ.md 생성 완료 (요구사항: X개, 수락 기준: Y개)
✅ 4/5 - Task.md 생성 완료 (Phase: A개, Task: B개)
✅ 5/5 - Task.json 생성 완료

🎉 전체 문서 생성 완료!

📁 생성된 파일:
- docs/PRD.md
- docs/Claude.md
- docs/RQ.md
- docs/Task.md
- docs/Task.json
```
