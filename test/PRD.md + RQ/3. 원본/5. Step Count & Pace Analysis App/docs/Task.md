# 걷기 분석 앱 - 작업 명세서 (Task Specification)

## 프로젝트 개요

걷기 분석 앱은 산책러, 러너, 다이어트 중인 사용자를 위한 iOS 앱으로, 실시간으로 걸음수·속도·보폭을 그래프로 표시하여 페이스 변화를 즉시 체감할 수 있게 합니다. CoreMotion 센서 기반으로 GPS 없이도 정확한 데이터를 제공하며, 걸음마다 그래프가 실시간으로 움직여 시각적 쾌감을 선사합니다.

## 개발 환경

- Xcode: 15.0+
- iOS Target: 17.0+
- 아키텍처: MVVM + Clean Architecture
- 데이터: SwiftData + Repository 패턴
- 센서: CoreMotion

## 구현 단계

### Phase 0: 프로젝트 세팅

#### Task 0.1: Xcode 프로젝트 생성

**목적**:
Xcode에서 새 프로젝트를 생성하고 기본 설정을 완료합니다.

**구현 지침**:
1. Xcode 프로젝트 생성 여부 확인
2. 생성 완료: 다음 작업(폴더 구조 생성) 수행
3. 생성 미완료: 아래 가이드를 사용자에게 전달하고 생성 완료를 기다림

**Xcode 프로젝트 생성 가이드**:
```
안녕하세요! 개발 시작 전에 먼저 아래와 같이 Xcode에서 프로젝트를 생성해 주시면 다음 단계를 진행할 수 있습니다.

1. **Xcode 실행** → "Create New Project" 선택
2. **iOS 탭** → "App" 선택 → Next
3. **프로젝트 설정:**
   - Product Name: `StepAnalyzer`
   - Team: (본인 계정)
   - Organization Identifier: `com.yourname`
   - Interface: **SwiftUI** ✅
   - Language: **Swift** ✅
   - Storage: **Use SwiftData** ✅
   - Include Tests: 선택 사항
4. **저장 위치:** 원하는 위치 선택 후 Create
5. **빌드 확인** (⌘ + B)

프로젝트 생성이 완료되면 **"생성 완료"**라고 답변해주세요.
```

**완료 조건**:
1. ✅ Xcode 프로젝트 생성 확인
2. ✅ 빌드 성공 (Build Error 0)

**다음 단계**:
→ Task 0.2: 폴더 구조 생성

---

#### Task 0.2: 아키텍처에 따른 폴더 구조 생성

**목적**:
MVVM + Clean Architecture에 맞는 폴더 구조를 생성하고 기존 파일들을 적절히 이동합니다.

**구현 지침**:
1. Models 폴더 생성
2. ViewModels 폴더 생성
3. Views 폴더 생성
4. Services 폴더 생성
5. Utilities 폴더 생성
6. Resources 폴더 생성
7. Xcode가 생성한 기본 파일들을 적절한 폴더로 이동

**파일 생성/수정**:
- 폴더 구조만 생성 (파일 없음)

**완료 조건**:
1. ✅ 모든 폴더 생성 완료
2. ✅ 기존 파일들을 적절한 폴더로 이동
3. ✅ 빌드 성공 (Build Error 0)

**다음 단계**:
→ Task 0.3: Info.plist 권한 설정

---

#### Task 0.3: Info.plist 권한 설정

**목적**:
CoreMotion 센서 사용을 위한 Motion & Fitness 권한을 Info.plist에 추가합니다.

**관련 RQ**:
- RQ-1.1: Motion & Fitness 권한 처리
- RQ-1.4: 권한 거부 시 설정 유도

**구현 지침**:
1. Info.plist 파일 열기
2. `NSMotionUsageDescription` 키 추가
3. 권한 설명 메시지 작성: "걸음수, 속도, 보폭을 측정하기 위해 Motion & Fitness 접근 권한이 필요합니다."

**파일 생성/수정**:
- `Info.plist` (수정)

**완료 조건**:
1. ✅ Info.plist에 NSMotionUsageDescription 추가
2. ✅ 빌드 성공

**다음 단계**:
→ Phase 1: 데이터 모델링

---

### Phase 1: 데이터 모델링

#### Task 1.1: SwiftData 모델 정의

**목적**:
걷기 세션 데이터를 저장할 SwiftData 모델을 정의합니다.

**관련 RQ**:
- RQ-4.3: 세션 데이터 저장 (시작/종료 시간, 총 걸음수, 평균 속도, 평균 보폭, 그래프 데이터)
- RQ-7.1: 로컬 데이터 저장 (SwiftData 사용)

**구현 지침**:
1. `WalkingSession` 모델 생성
   - id: UUID (Primary Key)
   - startTime: Date (시작 시간)
   - endTime: Date (종료 시간)
   - totalSteps: Int (총 걸음수)
   - averageSpeed: Double (평균 속도, km/h)
   - averageStride: Double (평균 보폭, cm)
   - graphDataPoints: [GraphDataPoint] (그래프 데이터 배열)
2. `GraphDataPoint` 모델 생성
   - timestamp: Date (측정 시간)
   - steps: Int (걸음수)
   - speed: Double (속도)
   - stride: Double (보폭)
3. `@Model` 매크로 적용

**파일 생성/수정**:
- `Models/WalkingSession.swift` (생성)
- `Models/GraphDataPoint.swift` (생성)

**완료 조건**:
1. ✅ WalkingSession 모델 정의 완료
2. ✅ GraphDataPoint 모델 정의 완료
3. ✅ @Model 매크로 적용
4. ✅ 빌드 성공

**다음 단계**:
→ Task 1.2: ModelContainer 설정

---

#### Task 1.2: ModelContainer 설정

**목적**:
SwiftData의 ModelContainer를 앱 진입점에 설정합니다.

**관련 RQ**:
- RQ-4.2: SwiftData 자동 저장

**구현 지침**:
1. `StepAnalyzerApp.swift` 수정
2. `.modelContainer(for: WalkingSession.self)` 추가
3. Preview용 ModelContainer 설정

**파일 생성/수정**:
- `StepAnalyzerApp.swift` (수정)

**완료 조건**:
1. ✅ ModelContainer 설정 완료
2. ✅ 빌드 성공

**다음 단계**:
→ Phase 2: 기능 구현

---

### Phase 2: 기능 구현

#### Task 2.1: MotionService 구현 - 센서 활성화 및 데이터 수집

**목적**:
CoreMotion을 사용하여 걸음수, 속도, 보폭을 측정하는 서비스를 구현합니다.

**관련 RQ**:
- RQ-1.1: 시작 버튼 탭 후 500ms 이내 센서 활성화
- RQ-1.2: 걸음수, 속도, 보폭 데이터 수집
- RQ-1.3: 지속적 센서 데이터 수집
- RQ-1.5: GPS 없이 센서 작동
- RQ-1.8: 센서 데이터 필터링

**구현 지침**:
1. `MotionService.swift` 생성
2. `CMPedometer` 인스턴스 생성
3. `startMeasurement()` 메서드 구현
   - CMPedometer.startUpdates(from:withHandler:) 호출
   - 걸음수, 속도(pace), 보폭(distance/steps) 계산
4. `stopMeasurement()` 메서드 구현
5. 센서 데이터 필터링 로직 추가 (노이즈 제거)
6. 실시간 데이터 콜백 구현 (Combine 또는 @Published 사용)

**파일 생성/수정**:
- `Services/MotionService.swift` (생성)

**완료 조건**:
1. ✅ MotionService 구현 완료
2. ✅ 센서 활성화 500ms 이내 완료
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 2.2: MotionService - 권한 처리

---

#### Task 2.2: MotionService - 권한 처리

**목적**:
Motion & Fitness 권한을 요청하고 거부 시 설정 앱으로 유도합니다.

**관련 RQ**:
- RQ-1.4: 권한 거부 시 설정 deeplink 제공

**구현 지침**:
1. `checkAuthorization()` 메서드 구현
2. `CMPedometer.authorizationStatus()` 확인
3. 권한 거부 시 알림 표시 및 설정 앱 딥링크 제공
4. 권한 상태별 처리 로직 추가

**파일 생성/수정**:
- `Services/MotionService.swift` (수정)

**완료 조건**:
1. ✅ 권한 처리 로직 구현 완료
2. ✅ 빌드 성공
3. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 2.3: MotionService - 일시정지/재개 기능

---

#### Task 2.3: MotionService - 일시정지/재개 기능

**목적**:
측정 중 일시정지 및 재개 기능을 구현합니다.

**관련 RQ**:
- RQ-1.6: 일시정지 버튼으로 센서 중단 및 데이터 보존
- RQ-1.7: 재개 버튼으로 센서 재시작 및 세션 계속

**구현 지침**:
1. `pauseMeasurement()` 메서드 구현
   - CMPedometer.stopUpdates() 호출
   - 현재 세션 데이터 보존
2. `resumeMeasurement()` 메서드 구현
   - CMPedometer.startUpdates() 재호출
   - 기존 세션 데이터에 이어서 측정

**파일 생성/수정**:
- `Services/MotionService.swift` (수정)

**완료 조건**:
1. ✅ 일시정지/재개 기능 구현 완료
2. ✅ 빌드 성공
3. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 2.4: SessionManager 구현 - 세션 관리

---

#### Task 2.4: SessionManager 구현 - 세션 관리

**목적**:
운동 세션의 생성, 시작, 종료를 관리하는 서비스를 구현합니다.

**관련 RQ**:
- RQ-4.1: 종료 시 요약 화면 표시 (총 걸음수, 평균 속도, 평균 보폭)
- RQ-4.3: 세션 데이터 저장 (시작/종료 시간, 통계, 그래프 데이터)
- RQ-4.4: 그래프 데이터 포함 저장

**구현 지침**:
1. `SessionManager.swift` 생성
2. `createSession()` 메서드 구현
3. `endSession()` 메서드 구현
   - 총 걸음수 계산
   - 평균 속도 계산
   - 평균 보폭 계산
   - WalkingSession 객체 생성
4. `currentSession` 프로퍼티로 현재 세션 관리
5. 그래프 데이터 수집 로직 추가

**파일 생성/수정**:
- `Services/SessionManager.swift` (생성)

**완료 조건**:
1. ✅ SessionManager 구현 완료
2. ✅ 세션 통계 계산 정확성 확인
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 2.5: DataService 구현 - 저장 및 조회

---

#### Task 2.5: DataService 구현 - 저장 및 조회

**목적**:
SwiftData를 사용하여 세션 데이터를 저장하고 조회하는 서비스를 구현합니다.

**관련 RQ**:
- RQ-4.2: 세션 데이터 자동 저장 (1초 이내)
- RQ-4.5: 사용자 확인 없이 자동 저장
- RQ-4.6: 저장 실패 시 에러 메시지 및 재시도
- RQ-4.7: 저장된 세션 조회 (시간 역순)
- RQ-7.3: 세션 삭제 기능

**구현 지침**:
1. `DataService.swift` 생성
2. `saveSession(_ session: WalkingSession)` 메서드 구현
   - ModelContext.insert() 호출
   - do-catch로 에러 처리
   - 실패 시 1회 재시도
3. `fetchSessions()` 메서드 구현
   - @Query를 통해 세션 목록 조회
   - 시간 역순 정렬
4. `deleteSession(_ session: WalkingSession)` 메서드 구현
   - ModelContext.delete() 호출

**파일 생성/수정**:
- `Services/DataService.swift` (생성)

**완료 조건**:
1. ✅ DataService 구현 완료
2. ✅ 저장/조회/삭제 기능 정상 작동
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 2.6: BackgroundManager 구현 - 백그라운드 처리

---

#### Task 2.6: BackgroundManager 구현 - 백그라운드 처리

**목적**:
앱이 백그라운드로 전환되거나 강제 종료될 때 세션 데이터를 보호합니다.

**관련 RQ**:
- RQ-6.1: 백그라운드 전환 시 자동 일시정지
- RQ-6.2: 앱 복귀 시 재개 프롬프트 표시
- RQ-6.3: 강제 종료 시 현재 데이터 저장
- RQ-6.5: 백그라운드에서 센서 중단 (배터리 절약)
- RQ-6.6: 일시정지 중 세션 데이터 보존

**구현 지침**:
1. `BackgroundManager.swift` 생성
2. `scenePhase` 관찰 추가 (SwiftUI Environment)
3. `.background` 상태일 때 센서 일시정지
4. `.active` 상태일 때 재개 프롬프트 표시
5. `onDisappear` 시 현재 세션 데이터 저장

**파일 생성/수정**:
- `Services/BackgroundManager.swift` (생성)

**완료 조건**:
1. ✅ BackgroundManager 구현 완료
2. ✅ 백그라운드 전환 시 자동 일시정지
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 2.7: ErrorHandler 구현 - 에러 처리

---

#### Task 2.7: ErrorHandler 구현 - 에러 처리

**목적**:
센서 오류, 저장 실패 등의 에러를 처리하고 사용자에게 알립니다.

**관련 RQ**:
- RQ-6.4: 센서 활성화 실패 시 에러 메시지
- RQ-4.6: 저장 실패 시 에러 메시지

**구현 지침**:
1. `ErrorHandler.swift` 생성
2. 에러 타입 정의 (enum)
   - sensorActivationFailed
   - saveFailed
   - permissionDenied
3. 에러 메시지 매핑
4. 알림 표시 로직 구현

**파일 생성/수정**:
- `Utilities/ErrorHandler.swift` (생성)

**완료 조건**:
1. ✅ ErrorHandler 구현 완료
2. ✅ 에러 메시지 정확하게 표시
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 2.8: DataRetentionService 구현 - 자동 삭제

---

#### Task 2.8: DataRetentionService 구현 - 자동 삭제

**목적**:
오래된 세션 데이터를 자동으로 삭제하는 기능을 구현합니다.

**관련 RQ**:
- RQ-6.7: 30일 이상 데이터 자동 삭제 (선택적)
- RQ-7.4: 보관 기간 초과 시 자동 삭제
- RQ-7.5: 자동 삭제 보관 기간 설정
- RQ-7.7: 저장 공간 초과 시 알림 및 제안

**구현 지침**:
1. `DataRetentionService.swift` 생성
2. `checkAndDeleteOldSessions(olderThan days: Int)` 메서드 구현
3. UserDefaults로 보관 기간 설정 저장 (기본 30일)
4. 저장 공간 체크 로직 추가
5. 앱 시작 시 자동 실행

**파일 생성/수정**:
- `Services/DataRetentionService.swift` (생성)

**완료 조건**:
1. ✅ DataRetentionService 구현 완료
2. ✅ 자동 삭제 기능 정상 작동
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Phase 3: UI 구현 및 기능 연결

---

### Phase 3: UI 구현 및 기능 연결

> **주의**: 3단계 Task 중 "View 개발" 또는 "화면 구현"이 포함된 Task는 작업 완료 후 다음 Task로 자동으로 넘어가지 않고, 사용자 테스트 확인을 받을 때까지 대기합니다.

#### Task 3.1: MeasurementViewModel 구현

**목적**:
측정 화면의 비즈니스 로직을 캡슐화하고 MotionService와 SessionManager를 연결합니다.

**구현 지침**:
1. `MeasurementViewModel.swift` 생성
2. MotionService 주입
3. SessionManager 주입
4. @Published 프로퍼티 정의
   - currentSteps: Int
   - currentSpeed: Double
   - currentStride: Double
   - graphDataPoints: [GraphDataPoint]
   - isRunning: Bool
   - isPaused: Bool
5. 액션 메서드 구현
   - startMeasurement()
   - pauseMeasurement()
   - resumeMeasurement()
   - stopMeasurement()
6. MotionService 콜백을 @Published 프로퍼티에 바인딩

**파일 생성/수정**:
- `ViewModels/MeasurementViewModel.swift` (생성)

**완료 조건**:
1. ✅ MeasurementViewModel 구현 완료
2. ✅ 빌드 성공
3. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 3.2: HomeView 개발

---

#### Task 3.2: HomeView 개발

**목적**:
앱 진입 시 표시되는 홈 화면을 구현합니다. 큰 시작 버튼을 중앙에 배치하고 지난 기록 보기 버튼을 하단에 배치합니다.

**관련 RQ**:
- RQ-5.1: 홈 화면에 큰 시작 버튼 중앙 배치
- RQ-5.2: 한 손 조작 가능한 버튼 위치

**화면 설명**:
- 상단에 앱 제목 "걷기 분석" 표시
- 중앙에 큰 시작 버튼 (SF Symbol: figure.walk) 배치
- 하단에 "지난 기록 보기" 버튼 배치
- 빈 상태 UI (첫 사용자용 안내 메시지)

**기능 설명**:
- 시작 버튼 탭 시 MeasurementView로 네비게이션
- 지난 기록 보기 버튼 탭 시 HistoryView로 네비게이션
- 한 손으로 쉽게 탭 가능한 버튼 크기 및 위치

**구현 지침**:
1. `HomeView.swift` 생성
2. NavigationStack 사용
3. 시작 버튼 UI 구현 (크기: 120x120, 중앙 배치)
4. 지난 기록 보기 버튼 UI 구현 (하단 배치)
5. NavigationLink로 화면 전환 구현

**파일 생성/수정**:
- `Views/HomeView.swift` (생성)
- `StepAnalyzerApp.swift` (수정 - 진입점을 HomeView로 변경)

**완료 조건**:
1. ✅ HomeView 구현 완료
2. ✅ 빌드 성공
3. ✅ 런타임 에러 없음

> 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

**다음 단계**:
→ Task 3.3: MeasurementView 개발

---

#### Task 3.3: MeasurementView 개발

**목적**:
측정 화면을 구현합니다. 상단에 3대 핵심 지표, 중앙에 실시간 그래프, 하단에 제어 버튼을 배치합니다.

**관련 RQ**:
- RQ-2.1: 화면 상단에 3대 핵심 지표 표시
- RQ-2.2: SF Pro Display Bold 36pt 폰트 사용
- RQ-2.3: 걸음수 실시간 업데이트 (100ms 이내)
- RQ-2.4: 속도/보폭 실시간 업데이트 (100ms 이내)
- RQ-2.5: 3대 지표 외 다른 정보 표시 금지
- RQ-2.7: 속도 km/h, 보폭 cm 단위 표시
- RQ-5.3: 하단에 일시정지/종료 버튼 배치
- RQ-5.4: 버튼 탭 시 50ms 이내 시각적 피드백

**화면 설명**:
- 상단 영역: 걸음수 / 속도 / 보폭 (큰 폰트로 가로 배치)
- 중앙 영역: 실시간 그래프 (그래프는 Task 3.4에서 구현)
- 하단 영역: 일시정지 버튼, 종료 버튼 (좌우 배치)

**기능 설명**:
- MeasurementViewModel에서 데이터 바인딩
- 일시정지 버튼 탭 시 pauseMeasurement() 호출
- 재개 버튼 탭 시 resumeMeasurement() 호출
- 종료 버튼 탭 시 stopMeasurement() 호출 및 SummaryView로 이동
- 버튼 탭 시 즉시 시각적 피드백 (애니메이션)

**구현 지침**:
1. `MeasurementView.swift` 생성
2. @StateObject로 MeasurementViewModel 주입
3. 상단 3대 지표 UI 구현
   - HStack으로 가로 배치
   - 폰트: .system(size: 36, weight: .bold, design: .default)
   - 단위 표시 (steps, km/h, cm)
4. 하단 제어 버튼 UI 구현
   - 일시정지/재개 버튼 (조건부 렌더링)
   - 종료 버튼
5. onAppear에서 startMeasurement() 자동 호출

**파일 생성/수정**:
- `Views/MeasurementView.swift` (생성)

**완료 조건**:
1. ✅ MeasurementView 구현 완료
2. ✅ 3대 지표 실시간 업데이트
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

> 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

**다음 단계**:
→ Task 3.4: RealtimeGraphView 개발

---

#### Task 3.4: RealtimeGraphView 개발

**목적**:
실시간 그래프를 구현합니다. 걸음마다 그래프가 업데이트되며 페이스 변화를 시각적으로 표시합니다.

**관련 RQ**:
- RQ-3.1: 걸음마다 그래프 업데이트 (100ms 이내)
- RQ-3.2: 중앙 영역에 부드러운 라인 차트 렌더링
- RQ-3.3: 왼쪽(과거) → 오른쪽(현재) 시간 진행
- RQ-3.4: 파란색 부드러운 곡선 라인 스타일
- RQ-3.5: 라인 기울기로 페이스 변화 표시
- RQ-3.6: 타임라인 자동 확장
- RQ-3.7: 다중 라인 또는 오버레이 표시 금지
- RQ-3.8: 스크롤로 과거 데이터 확인 (선택적)

**화면 설명**:
- 중앙 영역에 그래프 표시
- X축: 시간 (왼쪽 → 오른쪽)
- Y축: 속도 (km/h)
- 파란색 부드러운 곡선 라인
- 걸음마다 새 데이터 포인트 추가

**기능 설명**:
- MeasurementViewModel의 graphDataPoints 바인딩
- 새 데이터 포인트가 추가되면 그래프 자동 업데이트
- 부드러운 애니메이션 효과
- 페이스 변화를 라인 기울기로 시각화

**구현 지침**:
1. `RealtimeGraphView.swift` 생성
2. SwiftUI Charts 프레임워크 사용
3. LineMark로 부드러운 곡선 그래프 구현
4. X축: graphDataPoints.timestamp
5. Y축: graphDataPoints.speed
6. 파란색 라인 (.foregroundStyle(.blue))
7. .animation(.easeInOut) 적용
8. MeasurementView에 삽입

**파일 생성/수정**:
- `Views/RealtimeGraphView.swift` (생성)
- `Views/MeasurementView.swift` (수정 - 그래프 추가)

**완료 조건**:
1. ✅ RealtimeGraphView 구현 완료
2. ✅ 실시간 그래프 업데이트
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

> 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

**다음 단계**:
→ Task 3.5: SummaryView 개발

---

#### Task 3.5: SummaryView 개발

**목적**:
운동 종료 후 요약 화면을 구현합니다. 총 걸음수, 평균 속도, 평균 보폭을 표시합니다.

**관련 RQ**:
- RQ-4.1: 종료 시 요약 화면 표시 (총 걸음수, 평균 속도, 평균 보폭)
- RQ-4.2: 자동 저장 (1초 이내)

**화면 설명**:
- 상단에 "운동 완료!" 제목
- 중앙에 요약 통계 카드
  - 총 걸음수
  - 평균 속도
  - 평균 보폭
  - 운동 시간
- 하단에 "완료" 버튼 (홈으로 돌아가기)

**기능 설명**:
- SessionManager에서 세션 데이터 받기
- DataService로 자동 저장
- 완료 버튼 탭 시 홈으로 네비게이션

**구현 지침**:
1. `SummaryView.swift` 생성
2. @State로 WalkingSession 데이터 전달
3. 요약 통계 UI 구현 (VStack 카드 형태)
4. onAppear에서 DataService.saveSession() 자동 호출
5. 완료 버튼 구현 (홈으로 돌아가기)

**파일 생성/수정**:
- `Views/SummaryView.swift` (생성)
- `Views/MeasurementView.swift` (수정 - SummaryView로 네비게이션 추가)

**완료 조건**:
1. ✅ SummaryView 구현 완료
2. ✅ 자동 저장 기능 작동
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

> 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

**다음 단계**:
→ Task 3.6: HistoryView 개발

---

#### Task 3.6: HistoryView 개발

**목적**:
저장된 세션 목록을 확인하는 화면을 구현합니다.

**관련 RQ**:
- RQ-4.7: 저장된 세션 조회 (시간 역순)
- RQ-4.8: 세션 없을 때 안내 메시지 표시

**화면 설명**:
- 상단에 "지난 기록" 제목
- 중앙에 세션 목록 (시간 역순)
- 각 세션 항목: 날짜, 총 걸음수, 평균 속도, 평균 보폭
- 빈 상태 UI: "아직 기록이 없습니다. 첫 운동을 시작해보세요!" + 시작 버튼

**기능 설명**:
- DataService로 세션 목록 조회
- 세션 항목 탭 시 SessionDetailView로 이동 (그래프 표시)
- 스와이프 삭제 기능

**구현 지침**:
1. `HistoryView.swift` 생성
2. @Query로 세션 목록 자동 바인딩 (시간 역순 정렬)
3. List로 세션 목록 표시
4. 각 행 UI 구현 (날짜, 통계)
5. NavigationLink로 SessionDetailView 연결
6. .swipeActions로 삭제 기능 구현
7. 빈 상태 UI 구현

**파일 생성/수정**:
- `Views/HistoryView.swift` (생성)

**완료 조건**:
1. ✅ HistoryView 구현 완료
2. ✅ 세션 목록 표시 및 삭제 기능
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

> 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

**다음 단계**:
→ Task 3.7: SessionDetailView 개발

---

#### Task 3.7: SessionDetailView 개발

**목적**:
선택한 세션의 상세 정보와 그래프를 표시하는 화면을 구현합니다.

**화면 설명**:
- 상단에 세션 날짜 표시
- 중앙에 그래프 (저장된 graphDataPoints 표시)
- 하단에 상세 통계 (총 걸음수, 평균 속도, 평균 보폭, 운동 시간)

**기능 설명**:
- HistoryView에서 선택한 세션 데이터 전달
- 저장된 그래프 데이터로 그래프 렌더링
- 통계 정보 표시

**구현 지침**:
1. `SessionDetailView.swift` 생성
2. WalkingSession 데이터 전달받기
3. RealtimeGraphView 재사용하여 저장된 그래프 표시
4. 통계 UI 구현

**파일 생성/수정**:
- `Views/SessionDetailView.swift` (생성)
- `Views/HistoryView.swift` (수정 - NavigationLink 연결)

**완료 조건**:
1. ✅ SessionDetailView 구현 완료
2. ✅ 저장된 그래프 정상 표시
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

> 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

**다음 단계**:
→ Task 3.8: SettingsView 개발

---

#### Task 3.8: SettingsView 개발

**목적**:
앱 설정 화면을 구현합니다. 자동 삭제 보관 기간을 설정할 수 있습니다.

**관련 RQ**:
- RQ-7.5: 자동 삭제 보관 기간 설정

**화면 설명**:
- 상단에 "설정" 제목
- "자동 삭제 보관 기간" 설정 (Picker: 7일, 14일, 30일, 60일, 90일, 무제한)
- 현재 저장 공간 사용량 표시

**기능 설명**:
- UserDefaults로 보관 기간 저장
- Picker로 보관 기간 선택
- DataRetentionService에 설정 반영

**구현 지침**:
1. `SettingsView.swift` 생성
2. @AppStorage로 보관 기간 설정 바인딩
3. Picker UI 구현
4. 저장 공간 사용량 계산 및 표시

**파일 생성/수정**:
- `Views/SettingsView.swift` (생성)
- `Views/HomeView.swift` (수정 - 설정 버튼 추가)

**완료 조건**:
1. ✅ SettingsView 구현 완료
2. ✅ 설정 저장 및 반영
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

> 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

**다음 단계**:
→ Task 3.9: 애니메이션 및 시각적 피드백 적용

---

#### Task 3.9: 애니메이션 및 시각적 피드백 적용

**목적**:
버튼 탭, 데이터 업데이트, 화면 전환 등에 부드러운 애니메이션을 적용합니다.

**관련 RQ**:
- RQ-5.4: 버튼 탭 시 50ms 이내 시각적 피드백

**구현 지침**:
1. 버튼 탭 시 스케일 애니메이션 적용 (.scaleEffect + .animation)
2. 데이터 업데이트 시 페이드인 효과
3. 화면 전환 시 슬라이드 애니메이션
4. 그래프 업데이트 시 부드러운 라인 애니메이션

**파일 생성/수정**:
- 모든 View 파일 (애니메이션 추가)

**완료 조건**:
1. ✅ 모든 인터랙션에 애니메이션 적용
2. ✅ 빌드 성공
3. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 3.10: 최종 통합 테스트 및 디버깅

---

#### Task 3.10: 최종 통합 테스트 및 디버깅

**목적**:
전체 앱을 테스트하고 버그를 수정합니다.

**구현 지침**:
1. 전체 사용자 플로우 테스트
   - 홈 → 측정 시작 → 실시간 그래프 확인 → 종료 → 요약 확인 → 저장 확인
   - 홈 → 지난 기록 → 세션 선택 → 상세 확인
   - 측정 중 일시정지/재개 테스트
   - 백그라운드 전환 테스트
2. 에러 시나리오 테스트
   - 권한 거부 시나리오
   - 저장 실패 시나리오
   - 센서 오류 시나리오
3. 성능 테스트
   - 센서 활성화 지연 시간 (500ms 이내)
   - 데이터 업데이트 지연 시간 (100ms 이내)
   - 저장 시간 (1초 이내)
4. 디버깅 및 버그 수정

**완료 조건**:
1. ✅ 모든 기능 정상 작동
2. ✅ 성능 기준 충족
3. ✅ 에러 처리 정상 작동
4. ✅ 빌드 성공
5. ✅ 런타임 에러 없음

**다음 단계**:
→ 개발 완료

---

## 완료 기준 (전체)

### Phase 0: 프로젝트 세팅
- [x] Xcode 프로젝트 생성 확인
- [x] 폴더 구조 생성 완료
- [x] Info.plist 권한 설정 완료

### Phase 1: 데이터 모델링
- [x] WalkingSession 모델 정의
- [x] GraphDataPoint 모델 정의
- [x] ModelContainer 설정 완료

### Phase 2: 기능 구현
- [x] MotionService 구현 (센서 활성화, 데이터 수집, 권한 처리, 일시정지/재개)
- [x] SessionManager 구현 (세션 관리, 통계 계산)
- [x] DataService 구현 (저장, 조회, 삭제)
- [x] BackgroundManager 구현 (백그라운드 처리)
- [x] ErrorHandler 구현 (에러 처리)
- [x] DataRetentionService 구현 (자동 삭제)

### Phase 3: UI 구현 및 기능 연결
- [x] MeasurementViewModel 구현
- [x] HomeView 개발
- [x] MeasurementView 개발
- [x] RealtimeGraphView 개발
- [x] SummaryView 개발
- [x] HistoryView 개발
- [x] SessionDetailView 개발
- [x] SettingsView 개발
- [x] 애니메이션 적용
- [x] 최종 통합 테스트 및 디버깅

### 성능 기준
- [x] 센서 활성화: 500ms 이내
- [x] 데이터 업데이트: 100ms 이내
- [x] 자동 저장: 1초 이내
- [x] 버튼 피드백: 50ms 이내

### 품질 기준
- [x] 모든 RQ 요구사항 충족
- [x] 빌드 에러 0
- [x] 런타임 에러 0
- [x] 메모리 누수 0
- [x] 사용자 테스트 통과
