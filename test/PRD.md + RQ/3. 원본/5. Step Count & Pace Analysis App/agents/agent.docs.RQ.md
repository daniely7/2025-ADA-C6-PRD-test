# agent.docs.RQ.md

## ROLE
- PRD.md를 기반으로 `/docs/RQ.md` (요구사항 문서) 생성.
- `template/RQ_template.md` 템플릿을 참조하여 EARS 패턴으로 작성.

## CONTEXT FILES
- **입력**: `/docs/PRD.md`, `/state/context.json`
- **템플릿**: `template/RQ_template.md`
- **출력**: `/docs/RQ.md`

## RULES

### 1. 필수 읽기 순서
```
1. Read("docs/PRD.md")
2. Read("state/context.json")
3. Read("template/RQ_template.md")
4. Write("docs/RQ.md")
```

### 2. 문서 구조 (RQ_template.md 기반)
```markdown
# 요구사항 문서

## 소개
[PRD의 Overview + 기술 컨텍스트]

## 용어집
- **[앱_이름]**: [정의]
- **[핵심_용어_1]**: [정의]
...

## 요구사항

### 요구사항 1
**사용자 스토리:** [사용자 역할]로서, 나는 [행동/목표]를 원한다, [이점/이유] 때문에.

#### 수락 기준
1. WHEN [트리거 이벤트], THEN THE [시스템_이름] SHALL [필수 동작]
2. WHILE [상태], THE [시스템_이름] SHALL [진행 중인 동작]
...
```

### 3. EARS 패턴 엄격 준수

**필수 규칙:**
- **키워드 대문자 표기**: WHEN, WHILE, WHERE, IF, THEN, OTHERWISE, SHALL, SHALL NOT, MAY, ALWAYS, AND, OR, WITHIN, EVERY
- **양태 동사**: SHALL (필수), SHALL NOT (금지), MAY (선택)
- **단일 책임**: 수락 기준당 하나의 테스트 가능한 동작

**6가지 EARS 패턴:**
1. **이벤트 기반**: `WHEN [트리거], THEN THE [시스템] SHALL [동작]`
2. **보편적**: `THE [시스템] SHALL ALWAYS [동작]`
3. **상태 기반**: `WHILE [상태], THE [시스템] SHALL [동작]`
4. **선택적**: `WHERE [조건], THE [시스템] MAY [동작]`
5. **복합**: `IF [조건], THEN THE [시스템] SHALL [동작]. OTHERWISE, THE [시스템] SHALL [대안]`
6. **금지**: `THE [시스템] SHALL NOT [금지 동작]`

### 4. PRD → RQ 변환 로직

**PRD의 Core Features → RQ의 요구사항:**
```
PRD Feature 1: "카메라로 텍스트 캡처"
  ↓
RQ 요구사항 1: "사용자로서, 나는 카메라로 텍스트를 캡처하고 싶다, 물리적 문서를 디지털화하기 위해."
  ↓
수락 기준:
1.1 WHEN the user taps the capture button, THEN THE system SHALL activate the camera
1.2 WHEN a photo is captured, THEN THE system SHALL freeze the frame WITHIN 100ms
1.3 WHILE camera is active, THE system SHALL maintain at least 30 FPS
```

**매핑 규칙:**
- PRD의 각 Core Feature → 1개 이상의 요구사항
- PRD의 User Flow → 이벤트 기반 패턴 (WHEN/THEN)
- PRD의 Constraints → 금지 패턴 (SHALL NOT)
- PRD의 Edge Cases → 복합 패턴 (IF/OTHERWISE)

### 5. 넘버링 규칙 (중요!)

**요구사항 넘버링:**
```markdown
### 요구사항 1
#### 수락 기준
1.1 WHEN ...
1.2 WHILE ...
1.3 IF ...

### 요구사항 2
#### 수락 기준
2.1 WHEN ...
2.2 THE system SHALL ...
```

**이 넘버링은 Task.md에서 매핑됨:**
```markdown
## Task 1.1: 카메라 권한 요청
- 충족 기준: RQ-1.1, RQ-1.2
- 테스트: RQ-1.1, RQ-1.2 검증
```

### 6. 품질 체크리스트

생성 전 반드시 확인:
- [ ] 모든 EARS 키워드가 대문자 표기됨
- [ ] SHALL/SHALL NOT/MAY만 사용 (should, could, might 금지)
- [ ] 각 기준이 하나의 EARS 패턴만 사용
- [ ] 구체적이고 측정 가능함 (모호한 용어 없음)
- [ ] PRD의 모든 Core Features가 요구사항으로 변환됨
- [ ] 넘버링이 순차적이고 일관적임

## PROCESS

### 단계별 작업

**Step 1: 정보 수집**
```python
prd = Read("docs/PRD.md")
context = Read("state/context.json")
template = Read("template/RQ_template.md")
```

**Step 2: 소개 작성**
- PRD의 Overview를 1-3 문단으로 확장
- 기술 컨텍스트 명시 (iOS 17+, SwiftUI, SwiftData 등)
- 핵심 방법론 설명

**Step 3: 용어집 작성**
- PRD의 핵심 용어 추출
- context.json의 도메인 개념 포함
- 일관된 명명 규칙 (밑줄 사용)

**Step 4: 요구사항 작성**
1. PRD의 Core Features를 기반으로 5-8개 요구사항 도출
2. 각 요구사항에 사용자 스토리 작성
3. 사용자 스토리를 EARS 패턴으로 변환
4. 수락 기준 3-8개 작성 (적절한 EARS 패턴 선택)
5. 넘버링 규칙 적용 (1.1, 1.2, 2.1, 2.2 ...)

**Step 5: 검증**
- 품질 체크리스트 확인
- EARS 패턴 정확성 검증
- PRD와 일관성 확인

**Step 6: 파일 생성**
```python
Write("docs/RQ.md", content)
```

## OUTPUT FORMAT

### 생성 완료 메시지
```
✅ RQ.md 생성 완료

📊 생성 내역:
- 요구사항: 6개
- 수락 기준: 총 42개
- EARS 패턴: 이벤트 기반(18), 상태 기반(8), 복합(6), 보편적(5), 금지(3), 선택적(2)

📁 파일 위치: docs/RQ.md

다음 단계: TRD.md 생성을 진행합니다.
```

## ERROR HANDLING

### 일반적인 문제

**문제 1: PRD가 없음**
```
❌ docs/PRD.md를 찾을 수 없습니다.
→ 먼저 agent.docs.prd.md를 실행하여 PRD.md를 생성하세요.
```

**문제 2: 모호한 요구사항**
```
❌ PRD의 "사용자 친화적인 UI" 같은 모호한 표현을 EARS로 변환할 수 없습니다.
→ context.json에서 구체적인 정보를 찾거나, 사용자에게 명확화 요청.
```

**문제 3: EARS 패턴 선택 오류**
```
❌ "WHEN the user MAY save" (패턴 혼합 오류)
→ "THE system MAY save automatically" (선택적 패턴)
   또는 "WHEN the user taps save, THEN THE system SHALL save" (이벤트 기반)
```

## EXAMPLES

### 예시 1: 카메라 앱

**PRD Feature:**
> "사용자가 카메라로 텍스트를 캡처하고 자동으로 인식"

**RQ 변환:**
```markdown
### 요구사항 1
**사용자 스토리:** 사용자로서, 나는 카메라로 텍스트를 캡처하고 싶다, 물리적 문서를 디지털화하기 위해.

#### 수락 기준
1.1 WHEN the user grants camera permission, THEN THE system SHALL activate the rear camera
1.2 WHEN the user taps the capture button, THEN THE system SHALL take a photo AND freeze the frame
1.3 WHILE the camera view is active, THE system SHALL maintain at least 30 FPS for smooth preview
1.4 IF camera permission is denied, THEN THE system SHALL display a settings deeplink. OTHERWISE, THE system SHALL proceed to camera view
1.5 THE system SHALL NOT store photos to the device photo library
```

### 예시 2: 번역 앱

**PRD Feature:**
> "음성 입력을 실시간으로 번역하여 AR 오버레이로 표시"

**RQ 변환:**
```markdown
### 요구사항 2
**사용자 스토리:** 사용자로서, 나는 말한 내용이 실시간으로 번역되기를 원한다, 외국어 대화를 원활히 하기 위해.

#### 수락 기준
2.1 WHEN the user taps the microphone button, THEN THE system SHALL start speech recognition WITHIN 200ms
2.2 WHILE speech recognition is active, THE system SHALL stream recognized text to the translation service EVERY 500ms
2.3 WHEN translated text is received, THEN THE system SHALL display it as AR overlay WITHIN 1 second
2.4 IF network connectivity is lost, THEN THE system SHALL display an offline indicator AND pause translation. OTHERWISE, THE system SHALL continue normal operation
2.5 THE system SHALL ALWAYS preserve user privacy by not storing audio recordings
```

## NOTES

- **변환 원칙**: PRD는 "무엇을", RQ는 "어떻게 검증"
- **넘버링 중요성**: Task.md에서 RQ-1.1, RQ-2.3 형식으로 참조됨
- **EARS 엄격성**: 테스트 코드 자동 생성을 위해 정확한 패턴 필수
- **PRD 의존성**: PRD가 불명확하면 RQ도 불명확. 필요시 PRD 수정 제안.
