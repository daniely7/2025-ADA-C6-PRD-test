# CONTEXT_STRUCTURE (context.json 구조 가이드)

> **에이전트가 `state/context.json`을 읽고 쓸 때 참고하는 구조 명세**

---

## 📊 전체 구조 (v2.0)

```json
{
  // 1. 기본 슬롯 (10개)
  "persona": "...",
  "situation": "...",
  "core_pain": "...",
  "desired_outcome": "...",
  "core_tasks": [...],
  "interaction_constraints": "...",
  "success_signals": "...",
  "product_guardrails": null,
  "edge_behavior": null,
  "data_state_spine": null,

  // 2. 레거시 필드
  "idea_intro": "...",
  "core_features": [...],
  "main_scenario": "...",

  // 3. 진행 상태
  "q_status": {
    "q7_done": false,
    "q7_done": false,
    // ...
    "q7_done": false
  },

  // 4. 검증 상태 (NEW in v2.0)
  "validation": {
    "persona": {
      "status": "valid" | "invalid" | "not_validated" | "not_set",
      "checked_at": "2025-01-10T12:00:00Z" | null,
      "rules_passed": ["min_length", "must_contain"],
      "errors": []
    },
    // ...
  },

  // 5. 변경 이력 (NEW in v2.0)
  "history": {
    "persona": [
      {
        "timestamp": "2025-01-10T12:00:00Z",
        "question": "Q1",
        "value": "...",
        "agent": "agent.discovery",
        "action": "set" | "update" | "delete"
      }
    ],
    // ...
  },

  // 6. 메타데이터 (NEW in v2.0)
  "metadata": {
    "version": "2.0",
    "created_at": "2025-01-10T12:00:00Z",
    "last_updated": "2025-01-10T12:30:00Z",
    "last_agent": "agent.discovery",
    "session_id": "uuid-xxx"
  }
}
```

---

## 🔧 섹션별 상세 가이드

### 1. 기본 슬롯 (Primary Slots)

#### 1.1 persona
- **타입**: `string`
- **필수**: ✅ (Q1에서 확정)
- **Validation**: `INTERNAL_SLOTS.md` 참고
- **예시**: `"20~30대 직장인, 자기계발·효율 중심"`

#### 1.2 situation
- **타입**: `string`
- **필수**: ✅ (Q1에서 구체화)
- **Validation**: `INTERNAL_SLOTS.md` 참고
- **예시**: `"출퇴근 중 15~25분 짧은 집중 시간"`

#### 1.3 core_pain
- **타입**: `string`
- **필수**: ✅ (Q2에서 확정)
- **Validation**: `INTERNAL_SLOTS.md` 참고
  - ⚠️ **must_not_contain**: `["경쟁사", "차별화", "차이점", "타사"]`
- **예시**: `"설정 프로세스 복잡도가 실행 의지를 꺾는 문제"`

#### 1.4 desired_outcome
- **타입**: `string`
- **필수**: ✅ (Q4에서 확정)
- **Validation**: `INTERNAL_SLOTS.md` 참고
- **예시**: `"앱 켜면 3초 이내 타이머 시작, '바로 됐다' 즉각 효용 체감"`

#### 1.5 core_tasks
- **타입**: `array<string>`
- **필수**: ✅ (Q6에서 최종 확정)
- **Validation**:
  ```json
  {
    "min_items": 1,
    "max_items": 3,
    "item_pattern": "동사 형태"
  }
  ```
- **예시**: `["타이머 시작", "진행 표시", "완료 기록"]`

#### 1.6 interaction_constraints
- **타입**: `string` or `array<string>`
- **필수**: ❌ (Q2/Q4에서 수집)
- **예시**: `"한 손 사용, 3탭 이내 시작, 소음 환경"`

#### 1.7 success_signals
- **타입**: `string` or `array<string>`
- **필수**: ❌ (Q6에서 확정)
- **예시**: `["3초 이내 시작", "타이머 실행 중 표시"]`

#### 1.8 product_guardrails
- **타입**: `array<string>` or `null`
- **필수**: ❌ (Q6에서 정리)
- **예시**: `["설정을 복잡하게 만드는 기능 추가 금지"]`

#### 1.9 edge_behavior
- **타입**: `array<string>` or `null`
- **필수**: ❌ (Q6에서 정의)
- **예시**: `["오프라인 시 로컬 저장 후 동기화"]`

#### 1.10 data_state_spine
- **타입**: `object` or `null`
- **필수**: ❌ (Q6에서 초안)
- **예시**:
  ```json
  {
    "entities": ["Timer", "Session", "History"],
    "key_states": ["idle", "running", "paused", "completed"]
  }
  ```

---

### 2. 레거시 필드 (Legacy Fields)

#### 2.1 idea_intro
- **타입**: `string`
- **용도**: Q0에서 사용자가 처음 설명한 아이디어 원본
- **예시**: `"출퇴근할 때 쓸 수 있는 간단한 타이머 앱"`

#### 2.2 core_features
- **타입**: `array<object>`
- **용도**: Q7 이전 버전에서 사용 (현재는 `core_tasks`로 대체)
- **구조**:
  ```json
  [
    {
      "name": "기능 이름",
      "description": "상세 설명"
    }
  ]
  ```

#### 2.3 main_scenario
- **타입**: `string`
- **용도**: Q5에서 확정한 주 사용 시나리오
- **예시**: `"출퇴근 중 → 앱 실행 → 타이머 시작 → ..."`

---

### 3. 진행 상태 (q_status)

#### 구조
```json
{
  "q7_done": false,  // 앱 아이디어 소개
  "q7_done": false,  // 타겟 사용자
  "q7_done": false,  // 페인 포인트
  "q7_done": false,  // 유저 골/아하 모먼트
  "q7_done": false,  // [필요 시] 추가 정보
  "q7_done": false,  // [선제안] 주 사용 시나리오
  "q7_done": false,  // [선제안] 핵심 기능 확정
  "q7_done": false   // [선제안] 제품 소개
}
```

#### 사용법
- **에이전트**: 각 Q 완료 시 해당 플래그를 `true`로 업데이트
- **체크 순서**:
  1. context.json 읽기
  2. `q_status` 확인
  3. `false`인 첫 번째 단계부터 시작
  4. 완료 시 해당 플래그 `true`로 변경
  5. 다음 단계로 자동 진행

---

### 4. 검증 상태 (validation) ⭐ NEW in v2.0

#### 목적
각 슬롯의 validation 상태를 추적하여 데이터 품질 보장

#### 구조
```json
{
  "validation": {
    "<slot_name>": {
      "status": "valid" | "invalid" | "not_validated" | "not_set",
      "checked_at": "2025-01-10T12:00:00Z" | null,
      "rules_passed": ["min_length", "must_contain", "must_not_contain"],
      "errors": [
        {
          "rule": "min_length",
          "expected": 10,
          "actual": 5,
          "message": "너무 짧습니다"
        }
      ]
    }
  }
}
```

#### status 값
- **`valid`**: 모든 validation 규칙 통과
- **`invalid`**: 1개 이상의 규칙 실패
- **`not_validated`**: 값은 있으나 아직 검증 안 함
- **`not_set`**: 값이 null 또는 undefined

#### 에이전트 사용법

##### 슬롯 저장 시 (저장 전)
```python
# 1. 사용자 답변 파싱
user_answer = "20대 직장인"

# 2. Validation 체크
from system.INTERNAL_SLOTS import validate_slot

result = validate_slot("persona", user_answer)

if result.is_valid:
    # 3. context.json 업데이트
    context["persona"] = user_answer
    context["validation"]["persona"] = {
        "status": "valid",
        "checked_at": "2025-01-10T12:00:00Z",
        "rules_passed": result.passed_rules,
        "errors": []
    }
else:
    # 4. 재질문
    return f"좀 더 구체적으로 말씀해주실 수 있을까요? ({result.errors[0].message})"
```

##### 슬롯 읽기 시 (읽은 후)
```python
# 1. context.json 읽기
context = load_context()

# 2. Validation 상태 확인
if context["validation"]["persona"]["status"] != "valid":
    # 3. 재검증 필요
    revalidate_slot("persona")
```

---

### 5. 변경 이력 (history) ⭐ NEW in v2.0

#### 목적
각 슬롯의 변경 이력을 추적하여 디버깅 및 롤백 가능

#### 구조
```json
{
  "history": {
    "<slot_name>": [
      {
        "timestamp": "2025-01-10T12:00:00Z",
        "question": "Q1",
        "value": "20대 직장인",
        "agent": "agent.discovery",
        "action": "set" | "update" | "delete"
      },
      {
        "timestamp": "2025-01-10T12:05:00Z",
        "question": "Q1",
        "value": "20~30대 직장인, 자기계발·효율 중심",
        "agent": "agent.discovery",
        "action": "update"
      }
    ]
  }
}
```

#### action 값
- **`set`**: 최초 설정
- **`update`**: 값 변경
- **`delete`**: 값 삭제 (null로 변경)

#### 에이전트 사용법

##### 슬롯 저장 시 (history 추가)
```python
# 1. 기존 history 읽기
history_entry = {
    "timestamp": datetime.now().isoformat(),
    "question": "Q1",
    "value": user_answer,
    "agent": "agent.discovery",
    "action": "set" if context["persona"] is None else "update"
}

# 2. history 배열에 추가
if "persona" not in context["history"]:
    context["history"]["persona"] = []

context["history"]["persona"].append(history_entry)
```

##### 이력 조회
```python
# 1. 특정 슬롯의 전체 이력
persona_history = context["history"]["persona"]

# 2. 가장 최근 변경
latest_change = persona_history[-1]

# 3. 특정 시점으로 롤백
def rollback_to(slot_name, index):
    target_entry = context["history"][slot_name][index]
    context[slot_name] = target_entry["value"]
```

---

### 6. 메타데이터 (metadata) ⭐ NEW in v2.0

#### 목적
context.json 파일 자체의 메타 정보 관리

#### 구조
```json
{
  "metadata": {
    "version": "2.0",
    "created_at": "2025-01-10T12:00:00Z",
    "last_updated": "2025-01-10T12:30:00Z",
    "last_agent": "agent.discovery",
    "session_id": "uuid-xxx"
  }
}
```

#### 필드 설명
- **`version`**: context.json 구조 버전 (현재 `"2.0"`)
- **`created_at`**: 최초 생성 시각 (ISO 8601)
- **`last_updated`**: 마지막 업데이트 시각 (ISO 8601)
- **`last_agent`**: 마지막으로 수정한 에이전트 이름
- **`session_id`**: 현재 세션 ID (선택적)

#### 에이전트 사용법

##### 파일 저장 시 (metadata 업데이트)
```python
# 1. 메타데이터 업데이트
context["metadata"]["last_updated"] = datetime.now().isoformat()
context["metadata"]["last_agent"] = "agent.discovery"

# 2. 파일 저장
save_context(context)
```

---

## 🔄 에이전트별 읽기/쓰기 가이드

### agent.discovery (Q0~Q4)

#### 읽기
```python
# 1. context.json 로드
context = load_context()

# 2. q_status 확인
if not context["q_status"]["q7_done"]:
    current_q = "Q0"
elif not context["q_status"]["q7_done"]:
    current_q = "Q1"
# ...

# 3. 필요한 슬롯 읽기
persona = context.get("persona", None)
```

#### 쓰기
```python
# 1. 사용자 답변 파싱
parsed = parse_user_answer(user_input)

# 2. Validation 체크
if validate_slot("persona", parsed["persona"]):
    # 3. 슬롯 저장
    context["persona"] = parsed["persona"]

    # 4. Validation 상태 업데이트
    context["validation"]["persona"] = {
        "status": "valid",
        "checked_at": datetime.now().isoformat(),
        "rules_passed": ["min_length", "must_contain"],
        "errors": []
    }

    # 5. History 추가
    context["history"]["persona"].append({
        "timestamp": datetime.now().isoformat(),
        "question": "Q1",
        "value": parsed["persona"],
        "agent": "agent.discovery",
        "action": "set"
    })

    # 6. Q status 업데이트
    context["q_status"]["q7_done"] = True

    # 7. Metadata 업데이트
    context["metadata"]["last_updated"] = datetime.now().isoformat()
    context["metadata"]["last_agent"] = "agent.discovery"

    # 8. 파일 저장
    save_context(context)
```

---

### agent.scenario (Q5)

#### 읽기
```python
# 1. 이전 Q에서 채운 슬롯 읽기
persona = context["persona"]
situation = context["situation"]
core_pain = context["core_pain"]
desired_outcome = context["desired_outcome"]

# 2. Validation 상태 확인
if any(context["validation"][slot]["status"] != "valid"
       for slot in ["persona", "situation", "core_pain", "desired_outcome"]):
    raise ValueError("이전 단계 슬롯이 유효하지 않습니다")

# 3. 시나리오 생성에 사용
```

#### 쓰기
```python
# Q6 완료 시
context["main_scenario"] = generated_scenario
context["q_status"]["q7_done"] = True

# History 추가
context["history"]["main_scenario"].append({
    "timestamp": datetime.now().isoformat(),
    "question": "Q5",
    "value": generated_scenario,
    "agent": "agent.scenario",
    "action": "set"
})
```

---

### agent.features (Q6)

#### 읽기
```python
# 1. 시나리오 읽기
main_scenario = context["main_scenario"]

# 2. 기존 core_tasks 초안 읽기 (Q5에서 생성)
core_tasks_draft = context.get("core_tasks", [])
```

#### 쓰기
```python
# Q7 완료 시
context["core_tasks"] = final_tasks  # 3개 이하
context["success_signals"] = success_signals
context["product_guardrails"] = guardrails
context["data_state_spine"] = data_model
context["q_status"]["q7_done"] = True

# Validation 업데이트
context["validation"]["core_tasks"] = {
    "status": "valid",
    "checked_at": datetime.now().isoformat(),
    "rules_passed": ["max_items", "item_pattern"],
    "errors": []
}
```

---

## 🚨 주의사항

### 1. 절대 진실의 원칙
- **context.json이 유일한 정보원**: 다른 곳에 저장된 데이터는 무시
- **없으면 물어봐**: 지어내지 말고 사용자에게 질문

### 2. 즉시 저장 원칙
- **답변 받으면 바로 저장**: 메모리에만 두지 말고 즉시 파일에 기록
- **Validation + History + Metadata 동시 업데이트**: 일관성 유지

### 3. Validation 필수 원칙
- **저장 전 반드시 검증**: 잘못된 데이터 저장 금지
- **검증 실패 시 재질문**: 사용자에게 다시 물어보기

### 4. History 추적 원칙
- **모든 변경 기록**: `set`, `update`, `delete` 액션 명시
- **timestamp 필수**: ISO 8601 형식 사용

### 5. 버전 호환성
- **v2.0 신규 필드**: `validation`, `history`, `metadata`
- **v1.0 호환**: 레거시 필드 유지 (`core_features`, `main_scenario`)
- **점진적 마이그레이션**: 에이전트가 자동으로 구조 업데이트

---

## 📝 예시: 완전한 Q2 처리 흐름

```python
# === 1. 세션 시작 ===
context = load_context()

# === 2. 현재 단계 확인 ===
if not context["q_status"]["q7_done"]:
    current_q = "Q1"
else:
    # 다음 단계로

# === 3. 질문 생성 ===
if context.get("persona") is None:
    question = "누가 이 앱을 가장 잘 쓸까요?"
else:
    # f0_pass 분기
    question = "좀 더 구체적으로 말씀해주실 수 있을까요?"

# === 4. 사용자 답변 수신 ===
user_answer = "20~30대 직장인"

# === 5. Validation ===
validation_result = validate_slot("persona", user_answer)

if not validation_result.is_valid:
    # 재질문
    return "좀 더 구체적으로 말씀해주실 수 있을까요?"

# === 6. Normalization ===
normalized_value = "20~30대 직장인, 자기계발·효율 중심"

# === 7. Proposal 생성 ===
proposal = f"""
[인지] "20~30대 직장인"으로 잡으셨군요.

[제안]
"{normalized_value}"
이 방향으로 갈까요?
"""

# === 8. 사용자 승인 대기 ===
user: "네"

# === 9. Context 업데이트 ===
context["persona"] = normalized_value

context["validation"]["persona"] = {
    "status": "valid",
    "checked_at": "2025-01-10T12:00:00Z",
    "rules_passed": ["min_length", "must_contain"],
    "errors": []
}

if "persona" not in context["history"]:
    context["history"]["persona"] = []

context["history"]["persona"].append({
    "timestamp": "2025-01-10T12:00:00Z",
    "question": "Q1",
    "value": normalized_value,
    "agent": "agent.discovery",
    "action": "set"
})

context["q_status"]["q7_done"] = True

context["metadata"]["last_updated"] = "2025-01-10T12:00:00Z"
context["metadata"]["last_agent"] = "agent.discovery"

# === 10. 파일 저장 ===
save_context(context)

# === 11. 다음 단계로 자동 진행 ===
return "Q2로 넘어갑니다..."
```

---

## 🔍 디버깅 가이드

### Validation 상태 확인
```python
def check_validation_status(context):
    for slot_name, validation in context["validation"].items():
        if validation["status"] == "invalid":
            print(f"❌ {slot_name}: {validation['errors']}")
        elif validation["status"] == "valid":
            print(f"✅ {slot_name}: OK")
```

### History 조회
```python
def show_history(context, slot_name):
    history = context["history"].get(slot_name, [])
    for entry in history:
        print(f"{entry['timestamp']} | {entry['question']} | {entry['action']} | {entry['value']}")
```

### 롤백
```python
def rollback_slot(context, slot_name, index=-2):
    """마지막에서 두 번째 값으로 롤백"""
    history = context["history"][slot_name]
    target = history[index]
    context[slot_name] = target["value"]
    save_context(context)
```

---

**이제 context.json v2.0 구조를 완전히 이해했습니다!**
**모든 에이전트는 이 가이드에 따라 읽기/쓰기를 수행하세요.**
