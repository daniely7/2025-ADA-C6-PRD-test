# Document Scanner - 작업 명세서 (Task Specification)

## 프로젝트 개요

Document Scanner는 학생과 직장인을 위한 자동 문서 스캔 iOS 애플리케이션입니다. 사용자가 카메라로 문서를 비추면 실시간으로 영역을 감지하고, 자동으로 촬영·평면화·보정하여 깔끔한 이미지를 사진 라이브러리에 저장합니다. 핵심 가치는 "비추기만 하면 끝나는 스캐너"로, 수동 보정 단계를 완전히 제거한 빠른 스캔 경험입니다.

## 개발 환경

- **Xcode**: 15.0+
- **iOS Target**: 17.0+
- **언어**: Swift 5.8+
- **UI Framework**: SwiftUI
- **아키텍처**: MVVM + Clean Architecture
- **주요 프레임워크**:
  - Vision Framework (문서 감지)
  - Core Image (이미지 보정)
  - AVFoundation (카메라 제어)
  - Photos Framework (사진 라이브러리 저장)

## 구현 단계

---

### Phase 0: 프로젝트 세팅

#### Task 0.1: Xcode 프로젝트 생성 및 초기 설정

**목적**:
Xcode 프로젝트를 생성하고 필요한 권한 및 기본 구조를 설정합니다.

**관련 RQ**:
- RQ-1.1 (카메라 권한)
- RQ-3.1 (사진 라이브러리 권한)

**구현 지침**:
1. Xcode에서 새 iOS App 프로젝트 생성 (SwiftUI, iOS 17.0+)
2. Info.plist에 권한 요청 메시지 추가:
   - `NSCameraUsageDescription`: "문서를 스캔하기 위해 카메라 접근이 필요합니다."
   - `NSPhotoLibraryAddUsageDescription`: "스캔한 문서를 저장하기 위해 사진 라이브러리 접근이 필요합니다."
3. 프로젝트 폴더 구조 생성:
   ```
   DocumentScanner/
   ├── Models/
   ├── ViewModels/
   ├── Views/
   ├── Services/
   └── Utilities/
   ```
4. 필요한 Framework 추가 (Vision, Core Image, AVFoundation, Photos)

**파일 생성/수정**:
- `Info.plist` (수정)
- 폴더 구조 생성

**완료 조건**:
1. ✅ 프로젝트 생성 완료 (폴더 구조 포함)
2. ✅ 빌드 성공 (Build Error 0)
3. ✅ 권한 설정 완료

**다음 단계**:
→ Task 1.1: 카메라 권한 및 세션 설정

---

### Phase 1: 카메라 및 문서 감지 기능

#### Task 1.1: 카메라 권한 및 세션 설정

**목적**:
사용자의 카메라 권한을 요청하고, AVCaptureSession을 초기화하여 실시간 카메라 프리뷰를 제공합니다.

**관련 RQ**:
- RQ-1.1: 앱 실행 시 카메라 활성화 (500ms 이내)
- RQ-1.6: 카메라 권한 거부 시 설정 이동 안내
- RQ-1.8: 30 FPS 이상 유지

**구현 지침**:
1. `CameraService.swift` 생성
   - `AVCaptureSession` 초기화
   - `AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)` 사용
   - 카메라 권한 요청: `AVCaptureDevice.requestAccess(for: .video)`
   - 권한 상태별 처리 (granted/denied)
2. `CameraViewModel.swift` 생성
   - `@Published var isAuthorized: Bool`
   - `@Published var shouldShowPermissionAlert: Bool`
   - `CameraService` 의존성 주입
3. `CameraView.swift` 생성
   - 전체 화면 카메라 프리뷰
   - 권한 거부 시 Alert 표시 (설정 앱 이동 버튼)
4. 프레임 레이트 설정: `session.sessionPreset = .high` (30 FPS 이상)

**파일 생성/수정**:
- `Services/CameraService.swift` (생성)
- `ViewModels/CameraViewModel.swift` (생성)
- `Views/CameraView.swift` (생성)

**완료 조건**:
1. ✅ CameraService.swift, CameraViewModel.swift, CameraView.swift 생성
2. ✅ 빌드 성공 (Build Error 0)
3. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 1.2: Vision Framework 문서 감지 구현

---

#### Task 1.2: Vision Framework 문서 감지 구현

**목적**:
Vision Framework를 사용하여 실시간으로 문서의 사각형 테두리를 감지하고, 초록색 테두리로 표시합니다.

**관련 RQ**:
- RQ-1.2: 100ms마다 문서 경계 스캔
- RQ-1.3: 감지 시 초록색 테두리 표시 (300ms 이내)
- RQ-1.4: 실시간 테두리 위치 업데이트
- RQ-5.7: 신뢰도 80% 미만 시 자동 촬영 금지

**구현 지침**:
1. `DocumentDetectionService.swift` 생성
   - `VNDetectDocumentSegmentationRequest` 생성
   - `VNImageRequestHandler`로 실시간 프레임 처리
   - 100ms 타이머로 지속적 감지
2. 감지 결과 파싱:
   - `VNRectangleObservation`에서 네 모서리 좌표 추출
   - 신뢰도(`confidence`) 체크 (0.8 이상만 허용)
3. `DocumentEdgeOverlay.swift` 생성 (SwiftUI Shape)
   - 초록색 라인 (`Color.green`, 두께 3pt)
   - 0.3초 fade-in 애니메이션
4. `CameraViewModel`에 감지 상태 추가:
   - `@Published var detectedCorners: [CGPoint]?`
   - `@Published var detectionConfidence: Float`

**파일 생성/수정**:
- `Services/DocumentDetectionService.swift` (생성)
- `Views/DocumentEdgeOverlay.swift` (생성)
- `ViewModels/CameraViewModel.swift` (수정)

**완료 조건**:
1. ✅ DocumentDetectionService.swift, DocumentEdgeOverlay.swift 생성
2. ✅ 빌드 성공
3. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 1.3: 자동 촬영 트리거 구현

---

#### Task 1.3: 자동 촬영 트리거 구현

**목적**:
문서 테두리가 1초간 안정적으로 유지되면 자동으로 촬영합니다.

**관련 RQ**:
- RQ-1.5: 1초간 안정 유지 시 Auto_Capture 트리거
- RQ-2.1: Auto_Capture 시 프레임 freeze 및 이미지 캡처 (200ms 이내)

**구현 지침**:
1. `StabilityTracker.swift` 생성
   - 테두리 좌표 변화량 모니터링
   - 1초 타이머: 좌표 변화가 5pt 이하면 "안정" 판정
2. `CameraService`에 캡처 메서드 추가:
   - `func capturePhoto() -> UIImage`
   - `AVCapturePhotoOutput` 사용
   - 프레임 freeze (캡처 순간 카메라 멈춤)
3. `CameraViewModel`에 자동 촬영 로직:
   - `stabilityTimer` 추가
   - 안정 상태 1초 유지 → `capturePhoto()` 호출
4. 촬영 완료 시 다음 Phase로 전달

**파일 생성/수정**:
- `Utilities/StabilityTracker.swift` (생성)
- `Services/CameraService.swift` (수정)
- `ViewModels/CameraViewModel.swift` (수정)

**완료 조건**:
1. ✅ StabilityTracker.swift 생성
2. ✅ 빌드 성공
3. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 1.4: 사용자 안내 메시지 구현

---

#### Task 1.4: 사용자 안내 메시지 구현

**목적**:
카메라 상태에 따라 적절한 안내 메시지를 표시하여 사용자 경험을 개선합니다.

**관련 RQ**:
- RQ-5.1: 3초간 미감지 시 "📷 문서를 비춰주세요"
- RQ-5.2: 감지 중 "문서 영역 감지 중..."
- RQ-5.3: 안정화 시 "스캔 준비 완료!"
- RQ-5.4: 문서가 너무 작으면 "문서를 가까이 대주세요"
- RQ-5.6: 조명이 어두우면 "조명이 어둡습니다..."

**구현 지침**:
1. `GuidanceMessageView.swift` 생성
   - 하단 중앙에 반투명 배경 + 흰색 텍스트
   - `SF Pro Text (Regular 16pt)`
2. `CameraViewModel`에 상태 추가:
   - `@Published var guidanceMessage: String`
   - 감지 상태별 메시지 로직 구현
3. 문서 크기 체크:
   - 감지된 영역이 화면의 20% 미만 → "문서를 가까이 대주세요"
4. 조명 레벨 체크 (선택적):
   - 30 lux 미만 → "조명이 어둡습니다..."

**파일 생성/수정**:
- `Views/GuidanceMessageView.swift` (생성)
- `ViewModels/CameraViewModel.swift` (수정)

**완료 조건**:
1. ✅ GuidanceMessageView.swift 생성
2. ✅ 빌드 성공
3. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 2.1: 평면화 및 원근 보정 구현

---

### Phase 2: 이미지 보정 및 저장 기능

#### Task 2.1: 평면화 및 원근 보정 구현

**목적**:
촬영된 이미지에서 문서 영역을 추출하고, Perspective Correction을 적용하여 평면화합니다.

**관련 RQ**:
- RQ-2.2: Vision Framework로 네 모서리 좌표 추출
- RQ-2.3: Perspective Correction 적용 (1초 이내)
- RQ-2.4: "평면화 중..." 진행 표시
- RQ-2.6: 실패 시 에러 메시지 + 재촬영

**구현 지침**:
1. `ImageProcessingService.swift` 생성
   - `func applyPerspectiveCorrection(image: UIImage, corners: [CGPoint]) -> UIImage?`
   - Core Image의 `CIPerspectiveCorrection` 필터 사용
2. 네 모서리 좌표를 입력으로 받아 평면화 수행
3. 에러 처리:
   - 좌표 유효성 검증
   - 변환 실패 시 `nil` 반환
4. `ProcessingViewModel.swift` 생성
   - `@Published var processingStage: ProcessingStage` (enum: idle, flattening, enhancing, complete)
   - `@Published var shouldShowError: Bool`

**파일 생성/수정**:
- `Services/ImageProcessingService.swift` (생성)
- `ViewModels/ProcessingViewModel.swift` (생성)

**완료 조건**:
1. ✅ ImageProcessingService.swift, ProcessingViewModel.swift 생성
2. ✅ 빌드 성공
3. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 2.2: 자동 보정 및 그림자 제거

---

#### Task 2.2: 자동 보정 및 그림자 제거

**목적**:
평면화된 이미지에 대비 향상 및 그림자 제거 필터를 적용하여 깔끔한 문서 이미지를 생성합니다.

**관련 RQ**:
- RQ-2.5: 대비 향상 및 그림자 제거 (Core Image 필터)
- RQ-2.7: JPEG 90% 품질로 Scan_Result 생성
- RQ-2.8: 원본 raw 이미지 저장 금지

**구현 지침**:
1. `ImageProcessingService`에 메서드 추가:
   - `func enhanceDocument(image: UIImage) -> UIImage`
   - `CIFilter.colorControls()` (대비 향상)
   - `CIFilter.exposureAdjust()` (그림자 제거)
2. JPEG 변환:
   - `image.jpegData(compressionQuality: 0.9)`
3. 최종 이미지 품질 검증
4. `ProcessingViewModel`에 진행 상태 업데이트

**파일 생성/수정**:
- `Services/ImageProcessingService.swift` (수정)
- `ViewModels/ProcessingViewModel.swift` (수정)

**완료 조건**:
1. ✅ 보정 로직 구현 완료
2. ✅ 빌드 성공
3. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 2.3: 사진 라이브러리 저장 기능

---

#### Task 2.3: 사진 라이브러리 저장 기능

**목적**:
보정된 이미지를 사용자의 사진 라이브러리에 자동으로 저장합니다.

**관련 RQ**:
- RQ-3.1: 사진 라이브러리 권한 요청
- RQ-3.2: 500ms 이내 저장 완료
- RQ-3.3: 저장 완료 시 Result_Preview 화면 표시
- RQ-3.5: 권한 거부 시 설정 안내
- RQ-3.6: 저장 실패 시 에러 메시지
- RQ-3.7: 외부 서버 업로드 금지
- RQ-3.8: 원본 종횡비 보존

**구현 지침**:
1. `PhotoLibraryService.swift` 생성
   - `PHPhotoLibrary.requestAuthorization()` 권한 요청
   - `PHAssetChangeRequest.creationRequestForAsset(from: image)` 저장
   - 에러 처리 (권한 거부, 저장 실패)
2. `SaveResultViewModel.swift` 생성
   - `@Published var saveStatus: SaveStatus` (enum: saving, success, error)
   - `@Published var shouldShowPermissionAlert: Bool`
3. 종횡비 보존 확인
4. 외부 전송 로직 없음 (로컬 저장만)

**파일 생성/수정**:
- `Services/PhotoLibraryService.swift` (생성)
- `ViewModels/SaveResultViewModel.swift` (생성)

**완료 조건**:
1. ✅ PhotoLibraryService.swift, SaveResultViewModel.swift 생성
2. ✅ 빌드 성공
3. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 3.1: 결과 확인 화면 구현

---

### Phase 3: 결과 확인 및 재촬영 기능

#### Task 3.1: 결과 확인 화면 구현

**목적**:
스캔 완료 후 보정된 이미지를 프리뷰로 표시하고, 사용자가 결과를 확인하거나 다시 스캔할 수 있도록 합니다.

**관련 RQ**:
- RQ-3.3: ✅ 스캔 완료 메시지
- RQ-3.4: 카드 형태 프리뷰 (둥근 모서리, 그림자)
- RQ-4.1: "저장됨", "다시 스캔" 버튼
- RQ-4.2: "저장됨" 탭 시 앱 종료
- RQ-4.3: "다시 스캔" 탭 시 Camera_View 복귀 (300ms 이내)
- RQ-4.4: 진행 바 애니메이션 (500ms)
- RQ-4.6: 이미지 탭 시 확대 (선택적)

**구현 지침**:
1. `ResultPreviewView.swift` 생성
   - 상단: "✅ 스캔 완료" (SF Pro Display Semibold 20pt, #34C759)
   - 중앙: 이미지 카드 (화면 가로 90%, 둥근 모서리 12pt, 그림자)
   - 진행 바: 0.5초 애니메이션 (0% → 100%)
   - 하단: "저장됨" (회색), "다시 스캔" (파란색 #007AFF)
2. `ResultViewModel.swift` 생성
   - `@Published var scanResult: UIImage`
   - `@Published var progressValue: Double`
3. "저장됨" 버튼 → 앱 종료 (`exit(0)` 또는 홈 버튼 동작)
4. "다시 스캔" 버튼 → Camera_View로 복귀
5. (선택적) 이미지 탭 → 전체 화면 확대

**파일 생성/수정**:
- `Views/ResultPreviewView.swift` (생성)
- `ViewModels/ResultViewModel.swift` (생성)

**완료 조건**:
1. ✅ ResultPreviewView.swift, ResultViewModel.swift 생성
2. ✅ 빌드 성공
3. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 3.2: 재촬영 플로우 연결

---

#### Task 3.2: 재촬영 플로우 연결

**목적**:
"다시 스캔" 버튼을 통해 Camera_View로 빠르게 복귀하고, 이전 스캔 결과는 유지합니다.

**관련 RQ**:
- RQ-4.3: 300ms 이내 Camera_View 복귀
- RQ-4.5: 저장된 이미지는 삭제하지 않음
- RQ-6.1: 다음 스캔 준비 완료 (300ms 이내)

**구현 지침**:
1. `AppCoordinator.swift` 생성 (Navigation 관리)
   - `@Published var currentView: AppView` (enum: camera, result)
   - "다시 스캔" 버튼 → `currentView = .camera`
2. Camera_View 복귀 시:
   - 이전 상태 초기화 (detected corners, guidance message)
   - 카메라 세션 재시작
3. 저장된 이미지는 Photo Library에 유지

**파일 생성/수정**:
- `Utilities/AppCoordinator.swift` (생성)
- `Views/ResultPreviewView.swift` (수정)

**완료 조건**:
1. ✅ AppCoordinator.swift 생성
2. ✅ 빌드 성공
3. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 4.1: 연속 스캔 최적화

---

### Phase 4: 연속 스캔 기능

#### Task 4.1: 연속 스캔 최적화

**목적**:
여러 문서를 연속으로 스캔할 때도 일관된 성능을 유지하고, 배터리 및 저장 공간 경고를 제공합니다.

**관련 RQ**:
- RQ-6.1: 다음 스캔 준비 (300ms 이내)
- RQ-6.2: 동일한 처리 파이프라인 유지
- RQ-6.3: 5회 이상 스캔 시 성능 유지
- RQ-6.4: 각 스캔을 별도 이미지로 저장
- RQ-6.5: PDF 생성 금지 (v1.0)
- RQ-6.6: 10회 이상 스캔 시 배터리 경고 (20% 미만)
- RQ-6.7: 저장 확인 프롬프트 없음
- RQ-6.8: 저장 공간 부족 경고 (100MB 미만)

**구현 지침**:
1. `SessionManager.swift` 생성
   - `var scanCount: Int`
   - 스캔 횟수 추적
2. 배터리 레벨 체크:
   - `UIDevice.current.batteryLevel` 사용
   - 10회 이상 + 배터리 20% 미만 → Alert 표시
3. 저장 공간 체크:
   - `FileManager.default.attributesOfFileSystem(forPath:)` 사용
   - 100MB 미만 → Alert 표시
4. 성능 최적화:
   - 메모리 관리 (이전 이미지 해제)
   - 카메라 세션 재사용 (세션 종료/재시작 없이 연속 사용)
5. PDF 생성 로직 없음 (v1.0에서 제외)

**파일 생성/수정**:
- `Utilities/SessionManager.swift` (생성)
- `ViewModels/CameraViewModel.swift` (수정)

**완료 조건**:
1. ✅ SessionManager.swift 생성
2. ✅ 빌드 성공
3. ✅ 런타임 에러 없음

**다음 단계**:
→ 전체 통합 테스트

---

### Phase 5: 통합 및 최적화

#### Task 5.1: 전체 플로우 통합 테스트

**목적**:
앱 진입부터 스캔 완료까지 전체 플로우를 테스트하고, RQ의 모든 수락 기준을 검증합니다.

**관련 RQ**:
- 모든 RQ (1.1~6.8)

**구현 지침**:
1. 시나리오 테스트:
   - 앱 실행 → 카메라 권한 허용 → 문서 감지 → 자동 촬영 → 보정 → 저장 → 결과 확인
   - 앱 실행 → 카메라 권한 거부 → 설정 안내 확인
   - 여러 문서 연속 스캔 (5회 이상)
2. 성능 체크:
   - 앱 실행 → 카메라 활성화: 500ms 이내
   - 문서 감지: 100ms 주기
   - 테두리 표시: 300ms 이내
   - 자동 촬영 → 보정 완료: 1초 이내
   - 저장 완료: 500ms 이내
3. 에러 시나리오:
   - 권한 거부
   - 저장 공간 부족
   - 어두운 환경
   - 복잡한 배경

**파일 생성/수정**:
- 테스트 시나리오 문서화

**완료 조건**:
1. ✅ 모든 RQ 수락 기준 통과
2. ✅ 성능 기준 충족
3. ✅ 에러 처리 정상 동작

**다음 단계**:
→ Task 5.2: 성능 최적화 및 메모리 관리

---

#### Task 5.2: 성능 최적화 및 메모리 관리

**목적**:
메모리 누수를 방지하고, 장시간 사용 시에도 안정적인 성능을 유지합니다.

**관련 RQ**:
- RQ-1.8: 30 FPS 유지
- RQ-6.3: 5회 이상 스캔 시 성능 유지

**구현 지침**:
1. Instruments로 메모리 프로파일링
2. 이미지 메모리 해제:
   - 스캔 완료 후 원본 이미지 해제
   - `autoreleasepool` 사용
3. 카메라 세션 최적화:
   - 백그라운드 진입 시 세션 일시 중지
   - 포그라운드 복귀 시 세션 재개
4. Vision 요청 최적화:
   - 불필요한 프레임 스킵

**파일 생성/수정**:
- `Services/CameraService.swift` (수정)
- `Services/ImageProcessingService.swift` (수정)

**완료 조건**:
1. ✅ 메모리 누수 없음
2. ✅ 30 FPS 안정적 유지
3. ✅ 연속 스캔 시 성능 저하 없음

**다음 단계**:
→ 프로젝트 완료 및 배포 준비

---

## 구현 완료 체크리스트

- [ ] Phase 0: 프로젝트 세팅
- [ ] Phase 1: 카메라 및 문서 감지 기능
- [ ] Phase 2: 이미지 보정 및 저장 기능
- [ ] Phase 3: 결과 확인 및 재촬영 기능
- [ ] Phase 4: 연속 스캔 기능
- [ ] Phase 5: 통합 및 최적화

---

## 다음 단계

Task.md 완료 후 `Task.json` 파일을 생성하여 각 Task의 상태를 추적합니다.
