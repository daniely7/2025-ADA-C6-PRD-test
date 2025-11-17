# INTERNAL_SLOTS

> 모든 에이전트는 이 슬롯 집합을 기준으로 생각하고,
> 사용자에게는 자연어만 보여주며, 내부 payload에만 구조화해 저장한다.

---

## 📋 기본 10개 슬롯 (+ Validation 규칙)

### 1. persona
**정의:** 앱이 최적화된 대표 사용자

**필요 이유 (한 줄):**
"누구를 위해 만들었는지"가 없으면 모든 기능·톤·우선순위가 흔들립니다.

**키워드:** 타겟 사용자 / 대표 인물

**Validation:**
```json
{
  "required": true,
  "min_length": 10,
  "pattern": "연령대 + 직업/상황 포함",
  "must_contain": ["사람", "사용자", "직업", "역할"] 중 1개 이상,
  "example": "20~30대 직장인, 자기계발·효율 중심"
}
```

**Q별 충족 시점:**
- Q1: 힌트 수집
- Q2: 기본 확정 ✓ (필수)
- Q7: 최종 확인

---

### 2. situation
**정의:** 언제/어디서/어떤 문맥에서 사용하는지

**필요 이유 (한 줄):**
"언제·어디서 사용하는지 알아야 세세 길, 진입 방식, 인터랙션 길도가 결정됩니다."

**키워드:** 사용 맥락 / 시간·장소·상황

**Validation:**
```json
{
  "required": true,
  "min_length": 10,
  "must_contain": ["시간", "장소", "상황", "맥락", "때", "중"] 중 1개 이상,
  "example": "출퇴근 중 15~25분 짧은 집중 시간"
}
```

**Q별 충족 시점:**
- Q1: 힌트 수집
- Q2: 구체화 ✓ (필수)
- Q6: 시나리오 흐름으로 스토리화
- Q7: 시나리오 요약에 포함

---

### 3. core_pain
**정의:** 핵심 문제 / 가장 답답한 순간

**필요 이유 (한 줄):**
"해결해야 할 문제가 한 줄로 안 잡히면 기능이 전부 공허해집니다."

**키워드:** 핵심 문제 / 가장 답답한 순간

**Validation:**
```json
{
  "required": true,
  "min_length": 20,
  "must_contain": ["문제", "불편", "어려움", "답답", "걸림돌", "장벽"] 중 1개 이상,
  "must_not_contain": ["경쟁사", "차별화", "차이점", "타사"],
  "pattern": "사용자 관점의 실제 pain",
  "example": "설정 프로세스 복잡도가 실행 의지를 꺾는 문제"
}
```

**Q별 충족 시점:**
- Q1: 후보 수집
- Q3: 단일 핵심으로 확정 ✓ (필수)
- Q7: 문제 정의로 반영

---

### 4. desired_outcome (= motivation / aha)
**정의:** 유저 골 / 아하 모먼트

**필요 이유 (한 줄):**
"이 앱 덕분에 뭐가 달라지는가"가 성명해야 성공 여부를 평가할 수 있습니다."

**키워드:** 유저 골 / 아하 모먼트

**Validation:**
```json
{
  "required": true,
  "min_length": 15,
  "must_contain": ["완료", "달라", "좋아", "됐다", "체감", "느껴"] 중 1개 이상,
  "pattern": "측정 가능한 가치 체감 지점",
  "example": "앱 켜면 3초 이내 타이머 시작, '바로 됐다' 즉각 효용 체감"
}
```

**Q별 충족 시점:**
- Q1: 씨앗 수집
- Q4: 한 줄로 확정 ✓ (필수)
- Q7: 앱 한줄 소개·컨셉에 녹임

---

### 5. core_tasks (≤3)
**정의:** 앱이 시키는 핵심 행동(동사 형태)

**필요 이유 (한 줄):**
"앱이 시키는 할 행동 3개를 못 뽑아야 화면·플로우를 과감하게 제발 수 있습니다."

**키워드:** 핵심 과업 / 주요 동작(동사)

**Validation:**
```json
{
  "required": true,
  "type": "array",
  "min_items": 1,
  "max_items": 3,
  "item_pattern": "동사 형태 (예: 시작하기, 확인하기, 기록하기)",
  "example": ["타이머 시작", "진행 표시", "완료 기록"]
}
```

**Q별 충족 시점:**
- Q1: 암시
- Q4: 초안 (선택)
- Q5: 초안 도출 (3~5개)
- Q6: 3개 이하로 최종 확정 ✓ (필수)
- Q7: 제품 소개에 포함

---

### 6. interaction_constraints
**정의:** 사용/조작 제약

**필요 이유 (한 줄):**
"한 손, 짧은 시간, 소음, 최소 입력 같은 제약이 정리되어 현실성 있는 UX가 나옵니다."

**키워드:** 사용/조작 제약

**Validation:**
```json
{
  "required": false,
  "type": "array",
  "example": ["한 손 사용", "3탭 이내 시작", "소음 환경"],
  "min_items": 1
}
```

**Q별 충족 시점:**
- Q2: 환경 추론
- Q3: 현실성 체크
- Q6: 플로우·기능에 잠금
- Q7: 제약/요약 규칙으로 제시

---

### 7. success_signals
**정의:** 성공 시 즉시 보이는 UI/상태 변화

**필요 이유 (한 줄):**
""됐다"를 화면·상태 변화로 정의해야 기획·디자인·테스트 기준이 같습니다."

**키워드:** 성공 신호 / 즉시 보이는 결과

**Validation:**
```json
{
  "required": false,
  "type": "array",
  "min_items": 1,
  "item_pattern": "측정 가능한 UI/상태 변화",
  "example": ["3초 이내 시작", "타이머 실행 중 표시", "완료 후 기록 확인"]
}
```

**Q별 충족 시점:**
- Q4: 초안 도출
- Q6: 화면/상태 기준으로 구체화
- Q7: ✓ 확정 (필수)
- Q7: "성공 장면" 요약

---

### 8. product_guardrails (= constraints)
**정의:** 금지 규칙 / 절대적 가드레일

**필요 이유 (한 줄):**
"절대 하지 않을 것들을 먼저 밝혀두어야 나쁜 최척화와 보편성 혜슬을 막습니다."

**키워드:** 금지 규칙 / 절대적 가드레일

**Validation:**
```json
{
  "required": false,
  "type": "array",
  "item_pattern": "금지/제한 규칙",
  "example": ["설정을 복잡하게 만드는 기능은 추가하지 않음",
              "3단계 이상의 설정 프로세스 금지"]
}
```

**Q별 충족 시점:**
- Q2: 힌트
- Q3: 힌트 수집
- Q6: 규칙·정책으로 정리
- Q7: ✓ 정리 (필수)
- Q7: 핵심 원칙으로 명문화

---

### 9. edge_behavior (= edge_cases)
**정의:** 예외/에러/오프라인 처리

**필요 이유 (한 줄):**
"중단·실패·오프라인에서의 동작을 정해야 실제 서비스에서 안 무너집니다."

**키워드:** 예외/에러/오프라인 처리

**Validation:**
```json
{
  "required": false,
  "type": "array",
  "item_pattern": "예외 상황별 처리 규칙",
  "example": ["오프라인 시 로컬 저장 후 동기화",
              "타이머 실행 중 앱 종료 시 백그라운드 유지"]
}
```

**Q별 충족 시점:**
- Q6: 자연스럽게 제안
- Q7: 정의
- Q7: 필요한 최소 세트만 노출

---

### 10. data_state_spine
**정의:** 핵심 데이터 구조 / 상태 모델

**필요 이유 (한 줄):**
"어떤 엔티티와 상태를 다루는지 정해야 개발, 동기화, 복구 로직이 설계 가능합니다."

**키워드:** 핵심 데이터 구조 / 상태 모델

**Validation:**
```json
{
  "required": false,
  "type": "object",
  "pattern": "엔티티·상태 구조 초안",
  "example": {
    "entities": ["Timer", "Session", "History"],
    "key_states": ["idle", "running", "paused", "completed"]
  }
}
```

**Q별 충족 시점:**
- Q6: 암시 (무엇을 기록·표시하는지)
- Q7: 핵심 엔티티·상태 구조 초안 ✓ (필수)
- Q7 이후: PRD/tasks/test 생성 시 참조용으로 사용

---

## 🔧 확장 슬롯 (필요 시)

### priority_order
**정의:** speed/focus/reflection 등 판단 기준의 우선순위
**Validation:** `required: false`

### usage_environment
**정의:** busy/one_hand/noisy 등 실제 사용 환경 태그
**Validation:** `required: false, type: array`

### ui_constraints
**정의:** 입력 최소, reduce motion, offline 등 UI 가드레일
**Validation:** `required: false, type: array`

### assumptions
**정의:** 가정 값 + 나중에 검증해야 할 조건
**Validation:** `required: false`

### state_matrix
**정의:** loading/empty/error/offline 표준 상태 정의
**Validation:** `required: false, type: array`

### entry_points
**정의:** 허용 진입 경로만 명시
**Validation:** `required: false, type: array`

### a11y_flags
**정의:** 접근성 기준(라벨, 포커스, VoiceOver 등)
**Validation:** `required: false, type: array`

### analytics_events
**정의:** 추적할 이벤트 이름(수치 아님)
**Validation:** `required: false, type: array`

### data_persistence
**정의:** 저장 위치, 동기화 타이밍, 유실 방지 규칙
**Validation:** `required: false, type: object`

---

## 📊 Q별 슬롯 채움 매트릭스 (요약)

| 슬롯 | Q1 | Q2 | Q3 | Q4 | Q5 | Q6 | Q7 | Q7 |
|------|----|----|----|----|----|----|----|----|
| **persona** | 힌트 | ✓ 확정 | — | — | — | 반영 | 내포 | 최종 |
| **situation** | 힌트 | 구체화 | 보충 | — | — | 스토리화 | 반영 | 요약 |
| **core_pain** | 후보 | 다듬기 | ✓ 확정 | — | — | 문제 근거 | 사용 | 정의 |
| **desired_outcome** | 씨앗 | — | — | ✓ 확정 | — | 성공 장면 | 연결 | 녹임 |
| **core_tasks** | 암시 | — | — | 초안 | 초안 도출 | 정리 | ✓ 확정 | 소개 |
| **interaction_constraints** | — | 추론 | 체크 | — | — | 잠금 | 제약 | 규칙 |
| **success_signals** | — | — | — | 초안 | — | 구체화 | ✓ 확정 | 요약 |
| **product_guardrails** | — | 힌트 | 힌트 | — | — | 규칙 | ✓ 정리 | 명문화 |
| **edge_behavior** | — | — | — | — | — | 제안 | 정의 | 세트 |
| **data_state_spine** | — | — | — | — | — | 암시 | ✓ 초안 | 참조 |

**범례:**
- `힌트/후보/씨앗/암시`: 초기 수집
- `✓ 확정/정리/초안`: 해당 Q에서 필수로 채워야 함
- `—`: 해당 Q에서 다루지 않음
- `반영/내포/사용`: 다른 Q에서 채운 값 활용

---

## ⚠️ Validation 체크 타이밍

### Q1 완료 시
```python
check_fields = ['persona', 'situation', 'core_pain', 'desired_outcome']
filled_count = len([f for f in check_fields if context[f] is not None])

if filled_count >= 3:
    f1_pass = True
else:
    f1_pass = False
    # 부족한 필드만 추가 질문
```

### Q2 완료 시
```python
assert context['persona'] is not None
assert len(context['persona']) >= 10
→ q2_done = True
```

### Q3 완료 시
```python
assert context['core_pain'] is not None
assert len(context['core_pain']) >= 20
assert '경쟁사' not in context['core_pain']
→ q3_done = True
```

### Q4 완료 시
```python
assert context['desired_outcome'] is not None
assert len(context['desired_outcome']) >= 15
→ q4_done = True
```

### Q7 완료 시
```python
assert context['core_tasks'] is not None
assert len(context['core_tasks']) <= 3
assert context['success_signals'] is not None
→ q7_done = True
```

---

## 🔐 승인 로직 (Approval Flow)

### q_status 구조 확장

**기존 필드:**
```json
{
  "q_status": {
    "q1_done": true,
    "q2_done": false,
    ...
  }
}
```

**승인 필드 추가:**
```json
{
  "q_status": {
    "q1_done": true,
    "q2_done": false,
    "q2_pending_approval": true,  // Q2 최종 제안 제시됨, 승인 대기 중
    "q2_approved": false,          // Q2 사용자 승인 완료 여부
    ...
  }
}
```

### 승인 플로우 (Q2~Q7 공통)

**Q2~Q4 플로우:**
```
1. 사용자 답변 수신
   ↓
2. 답변 파싱 + validation
   ↓
3. 최종 제안 생성 (F2 SHORT MODE)
   - "이렇게 정리하면 어떨까요: {제안}"
   - "이 방향으로 확정할까요?"
   - q_status.qN_pending_approval = true
   ↓
4. 사용자 승인 대기
   - "네" / "좋아요" / "맞습니다" → 승인
   - "수정" / "다른 제안" → 재제안
   ↓
5. 승인 시:
   - context.json 업데이트 (슬롯 값 저장)
   - q_status.qN_done = true
   - q_status.qN_approved = true
   - q_status.qN_pending_approval = false
   ↓
6. 다음 단계 자동 진행
```

**Q5~Q7 플로우:**
```
1. 선제안 생성 (F2 LONG MODE)
   - q_status.qN_pending_approval = true
   ↓
2. 사용자 승인 대기
   ↓
3. 승인 시:
   - context.json 업데이트
   - q_status.qN_done = true
   - q_status.qN_approved = true
   ↓
4. 다음 단계 진행
```

### 승인 상태 체크

**다음 단계 진행 조건:**
```python
def can_proceed_to_next_q(current_q):
    status = context['q_status']

    # 현재 단계가 완료되고 승인됐는지 확인
    is_done = status.get(f'{current_q}_done', False)
    is_approved = status.get(f'{current_q}_approved', False)

    return is_done and is_approved
```

---

## 💡 사용 원칙

1. **사용자에게는 슬롯 이름을 노출하지 않는다**
   - ❌ "persona 슬롯을 채워주세요"
   - ✅ "누가 이 앱을 가장 잘 쓸까요?"

2. **payload에만 구조화해서 저장한다**
   ```json
   {
     "persona": "20~30대 직장인, 자기계발·효율 중심",
     "situation": "출퇴근 중 15~25분"
   }
   ```

3. **validation 실패 시 재질문한다**
   ```
   사용자: "직장인"
   → validation 실패 (min_length: 10 미달)
   → "좀 더 구체적으로 말씀해주실 수 있을까요?"
   ```

4. **필수 슬롯이 채워지지 않으면 다음 단계로 진행하지 않는다**

5. **승인 없이는 다음 단계로 진행하지 않는다**
   - Q2~Q7 모든 단계에서 사용자 승인 필수
   - "네" / "좋아요" / "맞습니다" 등 명시적 승인 확인
   - 승인 전: `qN_pending_approval = true`
   - 승인 후: `qN_done = true, qN_approved = true`
