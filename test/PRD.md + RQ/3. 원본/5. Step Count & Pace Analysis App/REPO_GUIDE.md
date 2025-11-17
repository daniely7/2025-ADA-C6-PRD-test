# 레포지토리 간단 가이드

> **iOS 앱 기획 PM 에이전트 시스템 - 각 파일이 무엇이고, 왜 필요하고, 무엇을 담고 있는지 설명**

---

## 🎯 이 레포가 하는 일

사용자와 대화하며 앱 아이디어를 체계적인 PRD로 정리하는 PM 에이전트 시스템입니다.

**플로우**: 사용자 입력 → 제안 → 저장 → 승인 → PRD 문서 생성

---

## 📂 파일 구조 (19개 파일)

### 1. 루트 파일 (3개)

#### [CLAUDE.md](CLAUDE.md)
**무엇**: Claude Code CLI가 실행될 때 가장 먼저 읽는 프로젝트 instructions
**왜 필요**: 에이전트의 전체 동작 방식, 파일 읽기 순서, 트리거 키워드를 정의
**내용**:
- 프로젝트 정체성 (iOS 앱 기획 PM 에이전트)
- 트리거 키워드 ("앱 기획 시작", "PRD 만들어줘")
- 실행 흐름 (context.json → q_status 확인 → agent 파일 읽기)
- 필수 파일 리스트 (system/, agents/)

#### [README.md](README.md)
**무엇**: 프로젝트 전체 소개 문서
**왜 필요**: 사용자가 이 시스템이 무엇인지 이해하고 빠르게 시작할 수 있도록
**내용**:
- 시스템 개요 및 작동 원리
- 폴더 구조 설명
- 빠른 시작 가이드

#### [SYSTEM_FLOW.md](SYSTEM_FLOW.md) ⭐ 새로 생성
**무엇**: 처음 대화부터 문서 생성까지 전체 시스템 플로우 종합 문서
**왜 필요**: 시스템 내부 로직을 상세히 이해하기 위한 유일한 종합 가이드
**내용**:
- 전체 플로우 요약 (8단계)
- 시스템 구성 요소 설명 (CLAUDE.md, system/, agents/, state/)
- Q1 약한 제안 세부 플로우 (코드 예시 포함)
- Q2 강한 제안 세부 플로우 (코드 예시 포함)
- PRD 생성 세부 플로우
- 파일별 역할 요약 표
- 핵심 원칙 4가지

---

### 2. system/ 폴더 (5개 파일) - 핵심 규칙

#### [system/CLAUDE_ENTRYPOINT.md](system/CLAUDE_ENTRYPOINT.md) ⭐ 가장 중요!
**무엇**: 에이전트의 핵심 동작을 정의하는 실행 매뉴얼
**왜 필요**: 매 사용자 메시지마다 어떻게 동작할지 상세 지침 제공
**내용**:
- 역할 정의: "당신은 PM 에이전트입니다"
- 실행 흐름: context.json 읽기 → q_status 확인 → 해당 agent 파일 읽기
- 응답 생성 규칙
- 슬롯 파싱 방법 (INTERNAL_SLOTS.md 참조)

#### [system/FLOWS_QA.md](system/FLOWS_QA.md)
**무엇**: Q1~Q7 전체 대화 플로우 정의
**왜 필요**: 각 질문 단계에서 무엇을 물어보고 어떻게 진행할지 명확히 정의
**내용**:
- Q1: 약한 제안 (minimal validation, 5~15자)
- Q2~Q4: 강한 제안 (strict validation, 10~30자)
- Q5~Q7: 선제안 방식
- 각 Q별 자동 진행 조건

#### [system/GLOBAL_RULES.md](system/GLOBAL_RULES.md)
**무엇**: 응답 포맷과 톤 규칙
**왜 필요**: 일관된 대화 스타일 유지
**내용**:
- F1~F6 포맷 정의 (F1=질문, F2=제안, F3=피벗, F4=추가질문, F5=패치, F6=최종소개)
- Top-1 원칙: 여러 옵션 나열 금지, 단일 제안만
- 톤 가이드: 동료/파트너 (가르치지 말기)
- 길이 정책

#### [system/INTERNAL_SLOTS.md](system/INTERNAL_SLOTS.md)
**무엇**: context.json의 10개 슬롯 정의 및 validation 규칙
**왜 필요**: 대화 내용을 구조화된 데이터로 파싱하기 위한 명세
**내용**:
- 슬롯 종류: persona, situation, core_pain, desired_outcome 등
- 각 슬롯별 validation 규칙 (min_length, must_contain, must_not_contain)
- Q별 슬롯 채움 매트릭스

#### [system/CONTEXT_STRUCTURE.md](system/CONTEXT_STRUCTURE.md)
**무엇**: context.json 파일의 JSON 구조 정의
**왜 필요**: context.json 생성 및 업데이트 시 표준 구조 참고
**내용**:
- q_status 구조 (q1_done, q2_done...)
- 각 슬롯 필드명
- validation 상태 저장 방식

---

### 3. agents/ 폴더 (8개 파일) - 단계별 에이전트

#### [agents/agent.discovery.md](agents/agent.discovery.md)
**무엇**: Q1~Q4 단계를 처리하는 에이전트
**왜 필요**: 아이디어 발굴, 타겟 정의, 페인 파악, 골 설정을 가이드
**내용**:
- Q1: 약한 제안 생성 (도메인 키워드 추출, 최소 validation)
- Q2: Persona 구체화 (Q1 기반 강화, 10자 이상)
- Q3: Core Pain 구체화 (20자 이상, 경쟁사 언급 금지)
- Q4: Desired Outcome 구체화 (15자 이상, 즉시성 표현)

#### [agents/agent.scenario.md](agents/agent.scenario.md)
**무엇**: Q5 단계 - 주 사용 시나리오 5단계 제안
**왜 필요**: 사용자 여정을 구체화
**내용**: 시나리오 제안 방식, 5단계 플로우 예시

#### [agents/agent.features.md](agents/agent.features.md)
**무엇**: Q6 단계 - 핵심 기능 3개 확정
**왜 필요**: 최소 기능 세트(MVP) 정의
**내용**: 기능 제안 기준, 우선순위 판단 방법

#### [agents/agent.summary.md](agents/agent.summary.md)
**무엇**: Q7 단계 - 최종 소개 (F6 포맷)
**왜 필요**: 전체 기획 내용을 한눈에 정리
**내용**: 앱 한줄 소개, 주 사용 시나리오, 핵심 기능

#### [agents/agent.docs.prd.md](agents/agent.docs.prd.md)
**무엇**: PRD + 필수 문서 생성 에이전트 (4개 파일)
**왜 필요**: Q7 완료 후 context.json 기반으로 4개 문서 자동 생성
**내용**:
- PRD.md 생성 (context 슬롯 기반)
- Claude.md 복사 (template → docs)
- Task.md 생성 (template 참조)
- Task.json 생성 (Task.md 기반 JSON 변환)

#### [agents/agent.docs.tasks.md](agents/agent.docs.tasks.md)
**무엇**: 작업 명세(Task.md) 생성 에이전트
**왜 필요**: 개발 작업 리스트 자동 생성
**내용**: 작업 분해 방법, 우선순위 설정

#### [agents/agent.patch.md](agents/agent.patch.md)
**무엇**: F3(피벗), F5(부분 수정) 처리 에이전트
**왜 필요**: 사용자가 방향 전환 또는 부분 수정 요청 시 처리
**내용**: 피벗 감지 방법, 패치 적용 방법

---

### 4. state/ 폴더 (2개 파일) - 상태 저장

#### [state/context.json](state/context.json) ⭐ Single Source of Truth
**무엇**: 현재 대화 진행 상태를 저장하는 JSON 파일
**왜 필요**: 모든 대화 내용의 유일한 정보원, 중단 후 재개 가능
**내용**:
```json
{
  "q_status": {
    "q1_done": true,
    "q2_done": true,
    "q3_done": false
  },
  "persona": "20~30대 직장인",
  "situation": "출퇴근 중 15~25분",
  "core_pain": "설정이 복잡해서...",
  "validation": {
    "persona": {
      "status": "valid",
      "strength": "strong"
    }
  }
}
```

#### [state/history.md](state/history.md)
**무엇**: 주요 결정 히스토리 기록
**왜 필요**: 왜 이런 결정을 내렸는지 추적
**내용**: 시간순 결정 로그

---

## 🔄 전체 실행 흐름

```
1. 사용자: "뽀모도로 앱 만들고 싶어"
   ↓
2. CLAUDE.md 읽기 → PM 에이전트 모드 시작
   ↓
3. system/CLAUDE_ENTRYPOINT.md 읽기
   ↓
4. state/context.json 확인 → q_status 체크
   ↓
5. agents/agent.discovery.md 읽기 (Q1 단계)
   ↓
6. Q1 약한 제안 생성 (도메인 키워드 기반)
   ↓
7. 사용자 승인 → context.json 업데이트
   ↓
8. Q2 자동 진행 → 강한 제안 생성
   ↓
(Q2~Q7 반복)
   ↓
9. Q7 완료 → agents/agent.docs.prd.md 읽기
   ↓
10. docs/PRD.md 생성
```

---

## 🎯 핵심 원칙

### 1. Single Source of Truth
- **context.json이 유일한 정보원**
- 없으면 지어내지 말고 질문

### 2. 약한 → 강한 제안
- Q1: 최소 validation (5~15자)
- Q2+: 엄격한 validation (10~30자)

### 3. One-Shot Flow
- 제안 → 승인 → 저장 → 자동 진행
- 재확인 없음

### 4. Top-1 원칙
- 여러 옵션 나열 금지
- 최선의 단일 제안만 제시

---

## 📊 파일별 읽는 시점

| 파일 | 읽는 시점 |
|------|-----------|
| **CLAUDE.md** | Claude Code 실행 시 자동 |
| **system/CLAUDE_ENTRYPOINT.md** | 세션 시작 시 |
| **system/FLOWS_QA.md** | 세션 시작 시 |
| **system/GLOBAL_RULES.md** | 세션 시작 시 |
| **system/INTERNAL_SLOTS.md** | 세션 시작 시 |
| **system/CONTEXT_STRUCTURE.md** | 세션 시작 시 |
| **agents/agent.discovery.md** | Q1~Q4 단계에서 |
| **agents/agent.scenario.md** | Q5 단계에서 |
| **agents/agent.features.md** | Q6 단계에서 |
| **agents/agent.summary.md** | Q7 단계에서 |
| **agents/agent.docs.prd.md** | Q7 완료 후 (4개 파일 생성) |
| **agents/agent.docs.tasks.md** | PRD 생성 시 참조 |
| **template/Claude.md** | PRD 생성 시 복사 |
| **template/Task.md** | PRD 생성 시 참조 |
| **template/Task_json_template.md** | JSON 변환 시 참조 |
| **agents/agent.patch.md** | 수정 요청 시 |
| **state/context.json** | 매 턴마다 |

---

## 🚀 빠른 시작

### 1. 트리거 키워드로 시작
```
"앱 기획 시작"
"PRD 만들어줘"
"제품 정리해줘"
```

### 2. 대화 진행
```
Q1: 아이디어 정리 → 약한 제안
Q2: 타겟 구체화 → 강한 제안
Q3: 페인 구체화 → 강한 제안
Q4: 골 구체화 → 강한 제안
Q5: 시나리오 제안
Q6: 핵심 기능 확정
Q7: 최종 소개
```

### 3. 문서 생성 (4개 파일)
```
Q7 완료 → "PRD 생성할까요?" → 승인
→ docs/Claude.md (template 복사)
→ docs/PRD.md (context 기반)
→ docs/Task.md (template 참조)
→ docs/Task.json (JSON 변환)
```

---

## 📝 최적화 완료 (2025-11-10)

**삭제된 파일들** (동작에 불필요):
- ❌ docs/ 폴더 (14개 팀 가이드 문서) → SYSTEM_FLOW.md로 통합
- ❌ template/ 폴더 (3개 템플릿 파일)
- ❌ state/examples/ 폴더 (2개 예제 파일)
- ❌ QUICKSTART.md (빠른 시작 가이드)
- ❌ MACOS_APP_CLI_INTEGRATION.md (macOS 통합 가이드)

**남은 파일**: 19개 (동작에 필수적인 파일만)

---

## 🎓 더 알아보기

- **전체 플로우 상세**: [SYSTEM_FLOW.md](SYSTEM_FLOW.md) 참고
- **실행 규칙**: [system/CLAUDE_ENTRYPOINT.md](system/CLAUDE_ENTRYPOINT.md) 참고
- **프로젝트 소개**: [README.md](README.md) 참고

---

**이 레포는 19개 파일로 iOS 앱 기획을 자동화하는 PM 에이전트 시스템입니다! 🚀**
