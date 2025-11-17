# agent.docs.Task.md

## ROLE
- RQ.md와 PRD.md를 기반으로 `/docs/Task.md` (작업 명세서) 생성.
- `template/Task_template.md`를 참조하여 구현 단계별 작업 정의.

## CONTEXT FILES
- **입력**: `/docs/RQ.md`, `/docs/PRD.md`
- **참조**: `template/Task_template.md`
- **출력**: `/docs/Task.md`

## RULES

### 1. 필수 읽기 순서
```
1. Read("docs/RQ.md")
2. Read("docs/PRD.md")
3. Read("template/Task_template.md")
4. Write("docs/Task.md")
```

### 2. 문서 구조
```markdown
# [프로젝트 이름] - 작업 명세서 (Task Specification)

## 프로젝트 개요
[PRD 요약]

## 개발 환경
- Xcode: 15.0+
- iOS Target: 17.0+
- 아키텍처: [PRD에서 추출]

## 구현 단계

### Phase 1: [단계 이름]
#### Task 1.1: [작업 이름]
**목적**: [이 작업이 해결하는 문제]

**구현 지침**:
1. [구체적 구현 단계 1]
2. [구체적 구현 단계 2]
...

**완료 조건**:
1. ✅ 구현 완료
2. ✅ 빌드 에러 없음
3. ✅ 런타임 에러 없음

---

#### Task 1.2: [다음 작업]
...
```

### 3. RQ → Task 변환 로직

**단계 1: RQ 요구사항 → Phase 분류**
```
RQ-1: 카메라 캡처 요구사항
  ↓
Phase 1: 카메라 캡처 기능 구현
```

**단계 2: RQ 요구사항 → Task 분해**
```
RQ-1.1: 카메라 권한 처리
RQ-1.2: 세션 관리 및 프리뷰
RQ-1.3: 사진 캡처
RQ-1.4: 프레임 레이트 최적화
  ↓
Task 1.1: 카메라 권한 및 세션 설정 (RQ-1.1, RQ-1.2 구현)
Task 1.2: 사진 캡처 기능 구현 (RQ-1.3 구현)
Task 1.3: 프레임 레이트 최적화 (RQ-1.4 구현)
```

### 4. Task 구조 템플릿

```markdown
#### Task X.Y: [작업 이름]

**목적**:
[이 작업이 해결하는 문제 또는 구현하는 기능]

**구현 지침**:
1. [구체적 단계 1]
2. [구체적 단계 2]
3. [구체적 단계 3]

**파일 생성/수정**:
- `[ModuleName]/[FileName].swift` (생성)
- `[ModuleName]/[ExistingFile].swift` (수정)

**완료 조건**:
1. ✅ 구현 완료 (모든 파일 생성/수정)
2. ✅ 빌드 성공 (Build Error 0)
3. ✅ 런타임 에러 없음

**다음 단계**:
→ Task X.(Y+1) 진행
```

## PROCESS

### 단계별 작업

**Step 1: 정보 수집**
```python
rq = Read("docs/RQ.md")
prd = Read("docs/PRD.md")
template = Read("template/Task_template.md")
```

**Step 2: Phase 분류**
- RQ의 요구사항을 기능 영역별로 Phase로 그룹화
- 의존성 순서 고려 (예: 데이터 모델 → 서비스 → UI)
- PRD의 core_features를 참조하여 우선순위 결정

**Step 3: Task 분해**
- RQ 요구사항을 구현 가능한 Task로 분해
- 각 Task는 1-3일 이내 완료 가능한 크기

**Step 4: 완료 조건 명시**
- 3단계 체크리스트 포함 (구현 완료, 빌드 성공, 런타임 에러 없음)

**Step 5: 파일 생성**
```python
Write("docs/Task.md", content)
```

## OUTPUT FORMAT

### 생성 완료 메시지
```
✅ Task.md 생성 완료

📊 생성 내역:
- Phase: 4개
- Task: 총 18개

📁 파일 위치: docs/Task.md

다음 단계: Task.json 생성을 진행합니다.
```

## ERROR HANDLING

### 일반적인 문제

**문제 1: RQ 없음**
```
❌ docs/RQ.md를 찾을 수 없습니다.
→ 먼저 RQ.md를 생성하세요.
```

## EXAMPLES

### 예시 1: 카메라 캡처 Task

```markdown
### Phase 1: 카메라 캡처 기능 구현

#### Task 1.1: 카메라 권한 및 세션 설정

**목적**:
사용자의 카메라 권한을 요청하고, AVCaptureSession을 초기화하여 카메라 프리뷰를 제공합니다.

**관련 RQ**:
- RQ-1.1: 카메라 권한 요청 및 처리
- RQ-1.2: 카메라 세션 초기화 및 프리뷰 제공

**구현 지침**:
1. `CameraService.swift` 생성
2. `AVCaptureSession` 초기화
3. 카메라 권한 요청 로직 구현 (`AVCaptureDevice.requestAccess`)
4. 권한 상태별 처리 (granted/denied)
5. `CameraViewModel.swift` 생성하여 UI 상태 관리

**파일 생성/수정**:
- `Services/CameraService.swift` (생성)
- `ViewModels/CameraViewModel.swift` (생성)
- `Views/CameraView.swift` (생성)

**완료 조건**:
1. ✅ CameraService.swift, CameraViewModel.swift, CameraView.swift 생성
2. ✅ 빌드 성공
3. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 1.2: 사진 캡처 기능 구현
```

## NOTES

- **Task 크기**: 1-3일 이내 완료 가능하도록 분해
- **순차 진행**: Task N 완료 후 Task N+1 진행
- **RQ 기반**: RQ의 요구사항과 수락 기준(EARS)을 기반으로 Task 생성
