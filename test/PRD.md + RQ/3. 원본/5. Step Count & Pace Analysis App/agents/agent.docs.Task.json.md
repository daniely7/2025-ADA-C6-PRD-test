# agent.docs.Task.json.md

## ROLE
- Task.md를 기반으로 `/docs/Task.json` 생성.
- `template/Task_json_template.md`의 프롬프트를 따라 JSON 구조로 변환.

## CONTEXT FILES
- **입력**: `/docs/Task.md`
- **참조**: `template/Task_json_template.md`
- **출력**: `/docs/Task.json`

## RULES

### 1. 필수 읽기 순서
```
1. Read("docs/Task.md")
2. Read("template/Task_json_template.md")
3. Write("docs/Task.json")
```

### 2. JSON 구조 (template/Task_json_template.md 기반)

```json
{
  "projectName": "QuoteSnap",
  "version": "1.0.0",
  "phases": [
    {
      "id": "phase-1",
      "title": "카메라 캡처 기능 구현",
      "order": 1,
      "tasks": [
        {
          "id": "task-1-1",
          "title": "카메라 권한 및 세션 설정",
          "title_ux": "카메라 권한 요청하고 프리뷰 제공",
          "summary_ux": "사용자가 카메라를 사용할 수 있도록 권한을 요청하고, 실시간 프리뷰를 화면에 표시합니다.",
          "phase_id": "phase-1",
          "order": 1,
          "status": "pending",
          "testStatus": "not_started",
          "detail": {
            "purpose": "사용자의 카메라 권한을 요청하고, AVCaptureSession을 초기화하여 카메라 프리뷰를 제공합니다.",
            "trd_reference": {
              "component": "CameraCapture Module",
              "interface": "CameraServiceProtocol"
            },
            "implementation_steps": [
              "CameraService.swift 생성",
              "AVCaptureSession 초기화",
              "카메라 권한 요청 로직 구현 (AVCaptureDevice.requestAccess)",
              "권한 상태별 처리 (granted/denied)",
              "CameraViewModel.swift 생성하여 UI 상태 관리"
            ],
            "files": {
              "create": [
                "Services/CameraService.swift",
                "ViewModels/CameraViewModel.swift",
                "Views/CameraView.swift"
              ],
              "modify": []
            },
            "test_code": "// Tests/CameraServiceTests.swift\nimport XCTest\n@testable import QuoteSnap\n\nfinal class CameraServiceTests: XCTestCase {\n    var sut: CameraService!\n\n    override func setUp() {\n        super.setUp()\n        sut = CameraService()\n    }\n\n    override func tearDown() {\n        sut = nil\n        super.tearDown()\n    }\n\n    func testCameraActivationWithGrantedPermission() async {\n        // Given\n        // 권한이 granted 상태\n\n        // When\n        let result = await sut.startSession()\n\n        // Then\n        XCTAssertTrue(result, \"Camera session should start\")\n        XCTAssertTrue(sut.isActive, \"Camera should be active\")\n    }\n\n    func testPermissionDeniedShowsSettingsDeeplink() async {\n        // Given\n        let mockPermission = MockCameraPermission(status: .denied)\n        sut = CameraService(permissionManager: mockPermission)\n\n        // When\n        let result = await sut.startSession()\n\n        // Then\n        XCTAssertFalse(result, \"Should not start when denied\")\n        XCTAssertNotNil(sut.settingsDeeplink, \"Settings deeplink available\")\n    }\n}",
            "completion_criteria": [
              "✅ CameraService.swift, CameraViewModel.swift, CameraView.swift 생성",
              "✅ CameraServiceTests.swift 작성",
              "✅ 빌드 성공",
              "✅ 런타임 에러 없음",
              "✅ 테스트 통과: testCameraActivationWithGrantedPermission, testPermissionDeniedShowsSettingsDeeplink"
            ],
            "next_task": "task-1-2"
          }
        }
      ]
    }
  ]
}
```

### 3. Task.md → Task.json 변환 로직

**Markdown → JSON 매핑:**
```
Task.md:
  ### Phase 1: [제목]
    ↓
  {
    "id": "phase-1",
    "title": "[제목]",
    "order": 1
  }

  #### Task 1.1: [제목]
    ↓
  {
    "id": "task-1-1",
    "title": "[제목]",
    "order": 1
  }

  **구현 지침**:
  - [구현 단계 1]
  - [구현 단계 2]
```

### 4. 필수 필드 정의

#### Phase 객체
```json
{
  "id": "phase-N",              // 필수, 고유 ID
  "title": "단계 제목",          // 필수
  "order": 1,                   // 필수, 순서
  "tasks": []                   // 필수, Task 배열
}
```

#### Task 객체
```json
{
  "id": "task-N-M",             // 필수, 고유 ID
  "title": "작업 제목",          // 필수
  "title_ux": "사용자용 제목",   // 필수, 이해하기 쉬운 표현
  "summary_ux": "작업 요약",     // 필수, 1-2문장
  "phase_id": "phase-N",        // 필수, 소속 Phase
  "order": 1,                   // 필수, Phase 내 순서
  "status": "pending",          // 필수, pending|in_progress|completed|blocked
  "testStatus": "not_started",  // 필수, not_started|running|passed|failed
  "detail": {                   // 필수, 상세 정보
    "purpose": "",              // 필수
    "trd_reference": {},        // 필수
    "implementation_steps": [], // 필수
    "files": {},                // 필수
    "test_code": "",            // 필수
    "completion_criteria": [],  // 필수
    "next_task": ""             // 선택, 다음 Task ID
  }
}
```

### 5. 상태 값 정의

**status (Task 진행 상태):**
- `"pending"`: 대기 중 (기본값)
- `"in_progress"`: 진행 중
- `"completed"`: 완료
- `"blocked"`: 블로킹 (의존성 미충족)

**testStatus (테스트 상태):**
- `"not_started"`: 테스트 미시작 (기본값)
- `"running"`: 테스트 실행 중
- `"passed"`: 테스트 통과
- `"failed"`: 테스트 실패

### 6. UX 필드 작성 가이드

**title_ux (사용자 친화적 제목):**
```
기술적 제목: "AVCaptureSession 초기화 및 권한 처리"
  ↓
사용자 제목: "카메라 권한 요청하고 프리뷰 제공"
```

**summary_ux (작업 요약):**
```
"사용자가 카메라를 사용할 수 있도록 권한을 요청하고, 실시간 프리뷰를 화면에 표시합니다."
```

**원칙:**
- 전문 용어 최소화 (AVCaptureSession → 카메라)
- 사용자 관점에서 작성 (기술 세부사항 배제)
- 1-2문장으로 간결하게

### 7. test_code 필드

**형식:**
- 전체 테스트 코드를 문자열로 저장
- 이스케이프 처리: `\n` (줄바꿈), `\"` (따옴표)

**예시:**
```json
"test_code": "// Tests/CameraServiceTests.swift\nimport XCTest\n@testable import QuoteSnap\n\nfinal class CameraServiceTests: XCTestCase {\n    func testCameraActivation_RQ_1_1() async {\n        // ...\n    }\n}"
```

### 8. 자동 ID 생성 규칙

**Phase ID:**
```
phase-1, phase-2, phase-3, ...
```

**Task ID:**
```
task-1-1, task-1-2, task-2-1, task-2-2, ...
형식: task-[Phase번호]-[Task번호]
```

## PROCESS

### 단계별 작업

**Step 1: Task.md 파싱**
```python
task_md = Read("docs/Task.md")

# Phase 추출
phases = extract_phases(task_md)

# 각 Phase의 Task 추출
for phase in phases:
    tasks = extract_tasks(phase)
    phase.tasks = tasks
```

**Step 2: JSON 구조 생성**
```python
json_data = {
    "projectName": extract_project_name(task_md),
    "version": "1.0.0",
    "phases": []
}

for i, phase in enumerate(phases):
    phase_obj = {
        "id": f"phase-{i+1}",
        "title": phase.title,
        "order": i + 1,
        "tasks": []
    }

    for j, task in enumerate(phase.tasks):
        task_obj = create_task_object(task, i+1, j+1)
        phase_obj["tasks"].append(task_obj)

    json_data["phases"].append(phase_obj)
```

**Step 3: Task 객체 변환**
```python
def create_task_object(task, phase_num, task_num):
    return {
        "id": f"task-{phase_num}-{task_num}",
        "title": task.title,
        "title_ux": generate_ux_title(task.title),
        "summary_ux": generate_ux_summary(task.purpose),
        "phase_id": f"phase-{phase_num}",
        "order": task_num,
        "status": "pending",
        "testStatus": "not_started",
        "detail": {
            "purpose": task.purpose,
            "trd_reference": parse_trd_reference(task.trd_ref),
            "implementation_steps": task.implementation_steps,
            "files": {
                "create": task.files_to_create,
                "modify": task.files_to_modify
            },
            "test_code": task.test_code,
            "completion_criteria": task.completion_criteria,
            "next_task": f"task-{phase_num}-{task_num+1}" if has_next else None
        }
    }
```

**Step 4: JSON 파일 생성**
```python
import json

json_string = json.dumps(json_data, ensure_ascii=False, indent=2)
Write("docs/Task.json", json_string)
```

## OUTPUT FORMAT

### 생성 완료 메시지
```
✅ Task.json 생성 완료

📊 생성 내역:
- Phase: 4개
- Task: 총 18개
- 테스트 코드: 18개 Task × 평균 2.3개 테스트 = 약 41개 함수

💾 파일 크기: 약 145 KB
📁 파일 위치: docs/Task.json

🎉 전체 문서 생성 완료!

생성된 파일:
1. ✅ docs/PRD.md
2. ✅ docs/Claude.md
3. ✅ docs/RQ.md
4. ✅ docs/TRD.md
5. ✅ docs/Task.md
6. ✅ docs/Task.json

이제 Claude Code가 Task.json을 읽고 순차적으로 구현을 시작할 수 있습니다!
```

## ERROR HANDLING

### 일반적인 문제

**문제 1: Task.md 없음**
```
❌ docs/Task.md를 찾을 수 없습니다.
→ 먼저 agent.docs.Task.md를 실행하여 Task.md를 생성하세요.
```

**문제 2: JSON 파싱 오류**
```
❌ Task.md의 구조를 파싱할 수 없습니다.
→ Task.md가 올바른 Markdown 형식인지 확인하세요.
→ "### Phase"와 "#### Task" 헤딩이 정확한지 확인하세요.
```

**문제 3: 테스트 코드 누락**
```
⚠️ Task 1.2에 테스트 코드가 없습니다.
→ Task.md의 "**테스트 지침**" 섹션을 확인하세요.
→ 모든 Task는 테스트 코드가 필수입니다.
```

## EXAMPLES

### 예시 1: 간단한 Task JSON

```json
{
  "projectName": "QuoteSnap",
  "version": "1.0.0",
  "phases": [
    {
      "id": "phase-1",
      "title": "카메라 캡처 기능 구현",
      "order": 1,
      "tasks": [
        {
          "id": "task-1-1",
          "title": "카메라 권한 및 세션 설정",
          "title_ux": "카메라 권한 요청하고 프리뷰 제공",
          "summary_ux": "사용자가 카메라를 사용할 수 있도록 권한을 요청하고, 실시간 프리뷰를 화면에 표시합니다.",
          "phase_id": "phase-1",
          "order": 1,
          "status": "pending",
          "testStatus": "not_started",
          "detail": {
            "purpose": "사용자의 카메라 권한을 요청하고, AVCaptureSession을 초기화하여 카메라 프리뷰를 제공합니다.",
            "trd_reference": {
              "component": "CameraCapture Module",
              "interface": "CameraServiceProtocol"
            },
            "implementation_steps": [
              "CameraService.swift 생성",
              "AVCaptureSession 초기화"
            ],
            "files": {
              "create": [
                "Services/CameraService.swift"
              ],
              "modify": []
            },
            "test_code": "func testCameraActivation_RQ_1_1() async {\n    let sut = CameraService()\n    let result = await sut.startSession()\n    XCTAssertTrue(result)\n}",
            "completion_criteria": [
              "✅ CameraService.swift 생성",
              "✅ 테스트 통과"
            ],
            "next_task": "task-1-2"
          }
        }
      ]
    }
  ]
}
```

### 예시 2: 복잡한 Task (여러 RQ 매핑)

```json
{
  "id": "task-2-3",
  "title": "실시간 번역 및 AR 오버레이",
  "title_ux": "말한 내용을 실시간으로 번역해서 화면에 표시",
  "summary_ux": "사용자가 말하는 동안 실시간으로 번역된 텍스트를 AR 오버레이로 카메라 화면 위에 표시합니다.",
  "phase_id": "phase-2",
  "order": 3,
  "status": "pending",
  "testStatus": "not_started",
  "detail": {
    "purpose": "음성 입력을 실시간으로 번역하여 AR 오버레이로 표시합니다.",
    "trd_reference": {
      "component": "Translation Module, AR Overlay Module",
      "interface": "TranslationServiceProtocol, AROverlayProtocol"
    },
    "implementation_steps": [
      "SpeechRecognitionService.swift 구현",
      "TranslationService.swift 구현",
      "AROverlayView.swift 구현",
      "실시간 스트리밍 로직 구현 (Combine)"
    ],
    "files": {
      "create": [
        "Services/SpeechRecognitionService.swift",
        "Services/TranslationService.swift",
        "Views/AROverlayView.swift"
      ],
      "modify": [
        "ViewModels/TranslationViewModel.swift"
      ]
    },
    "test_code": "func testSpeechRecognitionStart() async {\n    // 음성 인식 시작 검증\n}\n\nfunc testRealTimeStreaming() async {\n    // 실시간 스트리밍 검증\n}\n\nfunc testAROverlayDisplay() async {\n    // AR 오버레이 표시 검증\n}",
    "completion_criteria": [
      "✅ 모든 파일 생성/수정",
      "✅ 테스트 통과: testSpeechRecognitionStart, testRealTimeStreaming, testAROverlayDisplay",
      "✅ 실제 디바이스에서 동작 확인"
    ],
    "next_task": "task-2-4"
  }
}
```

## NOTES

- **UTF-8 인코딩**: 한글 포함 시 `ensure_ascii=False` 필수
- **Indent**: 가독성을 위해 2칸 들여쓰기
- **파일 크기**: 일반적으로 100-200 KB (Task 20개 기준)
- **사용처**: Claude Code가 읽어서 순차 구현, 진행 상태 추적
- **업데이트**: Task 완료 시 `status`와 `testStatus` 필드 업데이트
