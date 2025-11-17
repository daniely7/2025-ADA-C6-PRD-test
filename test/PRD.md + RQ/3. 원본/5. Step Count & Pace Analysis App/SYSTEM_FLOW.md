# 시스템 플로우: 처음 대화부터 문서 생성까지

> **전체 유저 플로우 종합 정리**
> 사용자 입력 → 약한 제안 → 강한 제안 → PRD/Tasks 생성

---

## 🎯 전체 플로우 요약

```
1. 사용자: "뽀모도로 앱 만들고 싶어"
   ↓
2. Q1: 약한 제안 생성 (5~15자, 최소 validation)
   → "직장인", "집중 필요한 순간", "설정 복잡"
   ↓
3. 사용자: "네" (승인)
   ↓
4. context.json에 약한 상태로 저장
   ↓
5. Q2~Q4: 강한 제안 생성 (10~30자, 엄격 validation)
   → Q2: "20~30대 직장인, 자기계발 중심"
   → Q3: "설정 프로세스가 복잡해서 시작 의지가 꺾임..."
   → Q4: "앱 켜면 3초 이내 타이머 시작, '바로 됐다' 경험"
   ↓
6. Q5~Q7: 시나리오·기능·소개 제안
   ↓
7. PRD + 필수 문서 생성 제안
   ↓
8. docs/ 폴더에 4개 파일 저장:
   - docs/Claude.md (template 복사)
   - docs/PRD.md (context 기반)
   - docs/Task.md (template 참조)
   - docs/Task.json (JSON 변환)
```

---

## 📂 시스템 구성 요소

### 1. 진입점: CLAUDE.md
**역할**: Claude Code가 맨 처음 읽는 프로젝트 instructions

**내용**:
- "당신은 iOS 앱 기획 PM 에이전트입니다"
- 실행 흐름 정의
- 트리거 키워드: "앱 기획 시작", "PRD 만들어줘"
- 세션 시작 시 읽을 파일 순서

**플로우에서의 역할**:
```
사용자가 Claude Code 실행
  ↓
CLAUDE.md 자동 읽기
  ↓
system/CLAUDE_ENTRYPOINT.md 읽기 지시
  ↓
에이전트 모드 시작
```

---

### 2. 핵심 규칙: system/ 폴더

#### system/CLAUDE_ENTRYPOINT.md ⭐ 가장 중요!
**역할**: 에이전트의 핵심 동작 정의

**내용**:
- 역할: "당신은 PM 에이전트입니다"
- 실행 흐름: context.json 읽기 → q_status 확인 → 해당 agent 파일 읽기
- 응답 규칙: F1~F6 포맷
- 슬롯 파싱: INTERNAL_SLOTS.md 기준

**플로우에서의 역할**:
```
매 사용자 메시지마다:
  ↓
1. context.json 읽기
2. q_status 확인 (Q1? Q2? Q3?)
3. 해당 agent 파일 읽기
4. GLOBAL_RULES.md 포맷 적용
5. 응답 생성
```

#### system/FLOWS_QA.md
**역할**: Q1~Q7 전체 플로우 정의

**내용**:
- Q1: 약한 제안 (minimal validation)
- Q2~Q4: 강한 제안 (strict validation)
- Q5~Q7: 선제안 방식
- 각 Q별 자동 진행 조건

#### system/GLOBAL_RULES.md
**역할**: 응답 포맷 + 톤 규칙

**내용**:
- F1 (질문), F2 (제안), F3 (피벗), F4 (추가질문), F5 (패치), F6 (최종소개)
- Top-1 원칙: 여러 옵션 나열 금지
- 톤: 동료/파트너 (가르치지 말기)

#### system/INTERNAL_SLOTS.md
**역할**: 10개 슬롯 정의 + validation 규칙

**내용**:
- persona, situation, core_pain, desired_outcome...
- 각 슬롯별 validation 규칙 (min_length, must_contain, must_not_contain)
- Q별 슬롯 채움 매트릭스

#### system/CONTEXT_STRUCTURE.md
**역할**: context.json 구조 정의

**내용**:
- q_status (q1_done, q2_done...)
- 슬롯 값들
- validation 상태

---

### 3. 단계별 에이전트: agents/ 폴더

#### agents/agent.discovery.md (Q1~Q4)
**역할**: 아이디어 → 타겟 → 페인 → 골 정리

**플로우**:
```
Q1: 약한 제안 생성
  - 도메인 키워드 추출 ("뽀모도로" → 집중/시간관리)
  - 최소한의 추론 (5~15자)
  - F2 (WEAK) 포맷

Q2: Persona 구체화
  - Q1 약한 제안 기반 강화
  - 연령대 + 특성 추가 (10자 이상)
  - F2 (STRONG) 포맷

Q3: Core Pain 구체화
  - Q1 약한 pain 강화 (20자 이상)
  - 경쟁사 언급 금지

Q4: Desired Outcome 구체화
  - 사용자가 효용/가치를 느끼는 지점 (15자 이상)
  - 즉시성 표현 필수 ("3초", "바로")
```

#### agents/agent.scenario.md (Q5)
**역할**: 주 사용 시나리오 5단계 제안

#### agents/agent.features.md (Q6)
**역할**: 핵심 기능 3개 확정

#### agents/agent.summary.md (Q7)
**역할**: 최종 소개 (F6 포맷)

#### agents/agent.docs.prd.md
**역할**: PRD + 필수 문서 생성 (4개 파일)

**플로우**:
```
Q7 완료
  ↓
"PRD 문서를 생성해드릴까요?"
  ↓
사용자: "네"
  ↓
4개 파일 순서대로 생성:
  1. docs/PRD.md (context.json 기반)
  2. docs/Claude.md (template/Claude.md 복사)
  3. docs/Task.md (template/Task.md 참조하여 생성)
  4. docs/Task.json (Task.md → JSON 변환)
  ↓
"docs 폴더에 4개 파일이 생성되었습니다" 알림
```

#### agents/agent.docs.tasks.md
**역할**: 작업 명세 생성 (PRD 생성 시 참조됨)

#### agents/agent.patch.md
**역할**: F3 (피벗), F5 (부분 수정) 처리

---

### 4. 상태 저장: state/ 폴더

#### state/context.json ⭐ Single Source of Truth
**역할**: 현재 대화 상태 저장

**구조**:
```json
{
  "q_status": {
    "q1_done": true,
    "q2_done": true,
    "q3_done": false
  },
  "persona": "20~30대 직장인, 자기계발 중심",
  "situation": "집중 필요한 순간",
  "core_pain": "설정 프로세스가 복잡해서...",
  "desired_outcome": null,
  "validation": {
    "persona": {
      "status": "valid",
      "strength": "strong"
    }
  }
}
```

**플로우에서의 역할**:
```
매 사용자 답변 후:
  ↓
1. 슬롯 파싱 (INTERNAL_SLOTS.md 기준)
2. validation 체크
3. context.json 업데이트
4. q_status 업데이트
5. 다음 Q로 자동 진행
```

---

## 🔄 세부 플로우: Q1 약한 제안

### 입력
```
사용자: "뽀모도로 앱 만들고 싶어"
```

### 처리
```python
# 1. 도메인 키워드 추출
domain_map = {
    '뽀모도로': {
        'persona': '직장인',
        'situation': '집중 필요한 순간',
        'pain': '설정 복잡'
    }
}

# 2. 약한 제안 생성 (최소 validation만 통과)
weak_proposal = {
    'persona': '직장인',  # 5자
    'situation': '집중 필요한 순간',  # 10자
    'core_pain': '설정이 복잡해서 시작이 어려움',  # 15자
    'desired_outcome': None
}

# 3. Validation (minimal)
assert len(weak_proposal['persona']) >= 5  # ✅
assert len(weak_proposal['core_pain']) >= 10  # ✅
# must_contain 규칙은 Q1에서 체크 안 함

# 4. F2 (WEAK) 포맷으로 응답
```

### 출력
```
[인지] 뽀모도로 앱을 만들고 싶으시군요.

[제안]
이렇게 잡아보면 어떨까요?

• 타겟: 집중이 필요한 직장인
• 상황: 짧은 시간에 빠르게 시작하고 싶을 때
• 문제: 기존 앱은 설정이 복잡해서 바로 시작하기 어려움

[확인]
이 방향으로 시작해볼까요?
(더 구체적인 내용은 다음 단계에서 함께 정리해요)
```

### 사용자 승인
```
사용자: "네"
```

### 저장
```json
// context.json 업데이트
{
  "q_status": {
    "q1_done": true
  },
  "persona": "직장인",
  "situation": "집중 필요한 순간",
  "core_pain": "설정이 복잡해서 시작이 어려움",
  "validation": {
    "persona": {
      "status": "weak",
      "strength": "minimal"
    }
  }
}
```

### 자동 진행
```
q1_done = True
  ↓
즉시 Q2 시작:
"좋아요! 이제 타겟을 조금 더 구체화해봅시다!"
```

---

## 🔄 세부 플로우: Q2 강한 제안

### 입력
```
Q1 약한 제안:
- persona: "직장인" (5자, weak)
- situation: "집중 필요한 순간"
```

### 처리
```python
# 1. Q1 약한 제안 추출
q1_persona = context['persona']  # "직장인"
q1_situation = context['situation']  # "집중 필요한 순간"

# 2. 강한 제안 생성 (Q1 기반 정교화)
strong_proposal = f"20~30대 {q1_persona}, {q1_situation} 짧은 시간 활용, 자기계발·효율 중심"
# → "20~30대 직장인, 집중 필요한 순간 짧은 시간 활용, 자기계발·효율 중심" (35자)

# 3. Validation (strict)
assert len(strong_proposal) >= 10  # ✅
assert any(kw in strong_proposal for kw in ['사람', '사용자', '직업', '역할'])  # ✅ "직장인"
assert '20대' in strong_proposal or '30대' in strong_proposal  # ✅

# 4. F2 (STRONG) 포맷으로 응답
```

### 출력
```
[인지] Q1에서 "직장인"으로 잡으셨죠.

[제안]
조금 더 구체화하면 이 방향이 좋겠어요:

"20~30대 직장인, 집중 필요한 순간 짧은 시간 활용, 자기계발·효율 중심"

[확정]
이 방향으로 확정할까요?
```

### 사용자 승인 → 저장 → Q3 자동 진행

---

## 🔄 세부 플로우: PRD 생성

### 트리거
```
Q7 완료
  ↓
에이전트: "이제 PRD 문서를 생성해드릴까요?"
  ↓
사용자: "네"
```

### 처리
```python
# 1. agent.docs.prd.md 읽기
# 2. context.json에서 모든 슬롯 추출
context = {
    "persona": "20~30대 직장인, 자기계발·효율 중심",
    "situation": "출퇴근 중 15~25분",
    "core_pain": "설정 프로세스가 복잡해서 시작 의지가 꺾임...",
    "desired_outcome": "앱 켜면 3초 이내 타이머 시작, '바로 됐다' 경험",
    "core_tasks": ["타이머 시작", "진행 표시", "완료 기록"],
    "success_signals": ["3초 이내 시작", "실행 중 표시", "완료 기록 확인"]
}

# 3. PRD 템플릿 채우기
prd_content = f"""
# PRD: {앱 이름}

## 1. 타겟 사용자
{context['persona']}

## 2. 주 사용 상황
{context['situation']}

## 3. 핵심 문제
{context['core_pain']}

## 4. 원하는 경험
{context['desired_outcome']}

## 5. 핵심 기능
{'\n'.join(context['core_tasks'])}

## 6. 성공 신호
{'\n'.join(context['success_signals'])}
"""

# 4. docs/PRD.md에 저장
save_file("docs/PRD.md", prd_content)
```

### 출력
```
docs 폴더에 4개 파일이 생성되었습니다:
- Claude.md (template에서 복사)
- PRD.md (제품 명세서)
- Task.md (개발 작업 명세)
- Task.json (작업 명세 JSON)

이제 개발을 시작할 수 있습니다!
```

---

## 📊 파일별 역할 요약

| 파일 | 역할 | 읽는 시점 |
|------|------|-----------|
| **CLAUDE.md** | 프로젝트 instructions | Claude Code 실행 시 자동 |
| **system/CLAUDE_ENTRYPOINT.md** | 에이전트 핵심 동작 | 세션 시작 시 |
| **system/FLOWS_QA.md** | Q1~Q7 플로우 | 세션 시작 시 |
| **system/GLOBAL_RULES.md** | 응답 포맷·톤 규칙 | 세션 시작 시 |
| **system/INTERNAL_SLOTS.md** | 슬롯 정의·validation | 세션 시작 시 |
| **system/CONTEXT_STRUCTURE.md** | context.json 구조 | 세션 시작 시 |
| **agents/agent.discovery.md** | Q1~Q4 에이전트 | Q1~Q4 단계에서 |
| **agents/agent.scenario.md** | Q5 에이전트 | Q5 단계에서 |
| **agents/agent.features.md** | Q6 에이전트 | Q6 단계에서 |
| **agents/agent.summary.md** | Q7 에이전트 | Q7 단계에서 |
| **agents/agent.docs.prd.md** | PRD + 필수 문서 생성 (4개) | Q7 완료 후 |
| **agents/agent.docs.tasks.md** | Tasks 생성 | PRD 생성 시 참조 |
| **template/Claude.md** | Claude.md 원본 | PRD 생성 시 복사 |
| **template/Task.md** | Task.md 템플릿 | PRD 생성 시 참조 |
| **template/Task_json_template.md** | JSON 변환 프롬프트 | JSON 생성 시 참조 |
| **agents/agent.patch.md** | F3/F5 패치 | 수정 요청 시 |
| **state/context.json** | 현재 상태 저장 | 매 턴마다 |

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

### 4. 재질문 느낌 방지
- Q2: "타겟을 조금 더 구체화해봅시다!" (❌ "타겟이 누구인가요?")
- Q3: "불편함을 구체화해볼까요!" (❌ "어떤 문제가 있나요?")

---

**문서 버전**: v1.0
**최종 수정**: 2025-11-10
