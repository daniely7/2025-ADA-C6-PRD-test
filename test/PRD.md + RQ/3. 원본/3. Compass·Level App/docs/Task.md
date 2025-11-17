# Compass·Level - 작업 명세서 (Task Specification)

## 프로젝트 개요

**앱 이름**: Compass·Level
**플랫폼**: iOS 16.0+
**프레임워크**: SwiftUI, CoreMotion
**아키텍처**: MVVM + Clean Architecture

**핵심 기능**:
- 나침반 모드: 0~360° 방향 측정 (자기계 센서)
- 수평계 모드: ±45° 기울기 측정 (가속도계 센서)
- 각도계 모드: 0~90° 정밀 각도 측정 (자이로스코프 센서)
- 실시간 센서 피드백: 60 FPS 이상
- 햅틱 피드백: 수평/목표 각도 도달 시 진동

## 개발 환경

- **Xcode**: 15.0+
- **iOS Target**: 16.0+
- **아키텍처**: MVVM + Clean Architecture
- **데이터**: 센서 데이터 실시간 처리 (영속 저장 불필요)

---

## 구현 단계

### Phase 0: 프로젝트 세팅

#### Task 0.1: Xcode 프로젝트 생성

**목적**:
Compass·Level 앱의 개발 환경을 구축합니다.

**구현 지침**:
1. Xcode 프로젝트 생성 여부 확인
2. 생성 미완료 시, 아래 가이드를 사용자에게 전달하고 생성 완료 대기

**Xcode 프로젝트 생성 가이드**:
```
안녕하세요! 개발 시작 전에 먼저 아래와 같이 Xcode에서 프로젝트를 생성해 주시면 다음 단계를 진행할 수 있습니다.

1. **Xcode 실행** → "Create New Project" 선택
2. **iOS 탭** → "App" 선택 → Next
3. **프로젝트 설정:**
   - Product Name: `CompassLevel`
   - Team: (본인 계정)
   - Organization Identifier: `com.yourname`
   - Interface: **SwiftUI** ✅
   - Language: **Swift** ✅
   - Storage: **None** (Core Data 불필요)
   - Include Tests: 선택 사항
4. **저장 위치:** 원하는 위치 선택 후 Create
5. **빌드 확인** (⌘ + B)

프로젝트 생성이 완료되면 **"생성 완료"**라고 답변해주세요.
```

**완료 조건**:
1. ✅ Xcode 프로젝트 생성 확인
2. ✅ 빌드 성공 (Build Error 0)

**다음 단계**:
→ Task 0.2: 아키텍처에 따른 폴더 구조 생성

---

#### Task 0.2: 아키텍처에 따른 폴더 구조 생성

**목적**:
MVVM + Clean Architecture 패턴에 따른 프로젝트 폴더 구조를 생성합니다.

**구현 지침**:
1. Xcode 프로젝트 내 다음 폴더 구조 생성:
   ```
   CompassLevel/
   ├── App/
   │   └── CompassLevelApp.swift
   ├── Core/
   │   ├── Services/
   │   │   ├── SensorService.swift
   │   │   ├── CompassService.swift
   │   │   ├── LevelService.swift
   │   │   └── AngleService.swift
   │   └── Models/
   │       └── SensorData.swift
   ├── Features/
   │   ├── Compass/
   │   │   ├── ViewModels/
   │   │   │   └── CompassViewModel.swift
   │   │   └── Views/
   │   │       └── CompassView.swift
   │   ├── Level/
   │   │   ├── ViewModels/
   │   │   │   └── LevelViewModel.swift
   │   │   └── Views/
   │   │       └── LevelView.swift
   │   ├── Angle/
   │   │   ├── ViewModels/
   │   │   │   └── AngleViewModel.swift
   │   │   └── Views/
   │   │       └── AngleView.swift
   │   └── Main/
   │       └── Views/
   │           └── MainTabView.swift
   └── Utilities/
       ├── HapticFeedbackManager.swift
       └── SensorCalibrationHelper.swift
   ```
2. 기존 Xcode 생성 파일(`ContentView.swift` 등)을 적절한 폴더로 이동 또는 삭제
3. Info.plist에 `Privacy - Motion Usage Description` 권한 추가

**파일 생성/수정**:
- 폴더 구조 생성 (위 구조 참조)
- `Info.plist` (Motion & Orientation 권한 설명 추가)

**완료 조건**:
1. ✅ 모든 폴더 생성 완료
2. ✅ Info.plist 권한 설정 완료
3. ✅ 빌드 성공 (Build Error 0)

**다음 단계**:
→ Phase 1: 센서 데이터 수집 및 처리

---

### Phase 1: 센서 데이터 수집 및 처리

#### Task 1.1: SensorService 기본 구현

**목적**:
CoreMotion 프레임워크를 사용하여 센서 데이터를 수집하는 기본 서비스를 구현합니다.

**관련 RQ**:
- RQ-1.1: 앱 실행 즉시 측정 화면 표시 (0.5초 이내)
- RQ-1.2: 기본 측정 모드 자동 활성화
- RQ-6.1: 60 FPS 이상 센서 데이터 수집
- RQ-6.2: 센서 데이터 계산 10ms 이내

**구현 지침**:
1. `SensorService.swift` 생성
2. `CMMotionManager` 초기화
3. `CMDeviceMotion` 업데이트 시작 (60Hz 이상)
4. 센서 데이터 수집 메서드 구현:
   - `startAccelerometerUpdates()`: 가속도계 (수평계용)
   - `startGyroUpdates()`: 자이로스코프 (각도계용)
   - `startMagnetometerUpdates()`: 자기계 (나침반용)
5. 센서 업데이트 주기 설정 (`updateInterval = 1/60`)
6. 센서 데이터 smoothing 로직 구현 (노이즈 제거)

**파일 생성/수정**:
- `Core/Services/SensorService.swift` (생성)
- `Core/Models/SensorData.swift` (생성)

**완료 조건**:
1. ✅ SensorService.swift 생성 및 CMMotionManager 초기화
2. ✅ 센서 데이터 수집 시작 (60Hz)
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 1.2: CompassService 구현

---

#### Task 1.2: CompassService 구현

**목적**:
자기계 센서 데이터를 기반으로 방향(0~360°)을 계산하는 나침반 서비스를 구현합니다.

**관련 RQ**:
- RQ-2.1: 나침반 모드 선택 시 원형 나침반 UI 표시
- RQ-2.2: 60 FPS 이상으로 나침반 회전 업데이트
- RQ-2.3: 장치 회전 시 각도 50ms 이내 표시
- RQ-2.6: 자기계 정확도 저하 시 보정 안내
- RQ-2.7: 방향 측정 정확도 ±5도 이내

**구현 지침**:
1. `CompassService.swift` 생성
2. `CMDeviceMotion.magneticField` 데이터 읽기
3. 방향 각도 계산 (0~360°):
   - `heading = atan2(y, x) * 180 / π`
   - 음수 값 처리 (`heading < 0`이면 `heading + 360`)
4. 방향 텍스트 변환 (북, 북동, 동, 남동, 남, 남서, 서, 북서)
5. 자기계 정확도(`magneticField.accuracy`) 확인
6. 정확도가 LOW인 경우 보정 필요 상태 반환

**파일 생성/수정**:
- `Core/Services/CompassService.swift` (생성)

**완료 조건**:
1. ✅ CompassService.swift 생성 및 방향 계산 로직 구현
2. ✅ 자기계 정확도 확인 로직 구현
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 1.3: LevelService 구현

---

#### Task 1.3: LevelService 구현

**목적**:
가속도계 센서 데이터를 기반으로 좌우/앞뒤 기울기(±45°)를 계산하는 수평계 서비스를 구현합니다.

**관련 RQ**:
- RQ-3.1: 수평계 모드 선택 시 기포관 시각화 표시
- RQ-3.2: 100ms마다 기포 위치 업데이트
- RQ-3.3: 기울기 각도 0.1도 정밀도로 표시
- RQ-3.4: 수평 도달 상태(±0.5°) 시 UI 색상 변경 및 햅틱 피드백 (200ms 이내)
- RQ-3.7: 수평 측정 정확도 ±0.5도 이내

**구현 지침**:
1. `LevelService.swift` 생성
2. `CMDeviceMotion.attitude` 데이터 읽기
3. Roll(좌우 기울기) 계산:
   - `roll = attitude.roll * 180 / π`
   - 범위 제한 (±45°)
4. Pitch(앞뒤 기울기) 계산:
   - `pitch = attitude.pitch * 180 / π`
   - 범위 제한 (±45°)
5. 수평 도달 판단 로직:
   - `isLevel = abs(roll) < 0.5 && abs(pitch) < 0.5`
6. 기울기 방향 안내 문자열 생성:
   - 예: "왼쪽으로 1.2°", "오른쪽으로 2.5°"

**파일 생성/수정**:
- `Core/Services/LevelService.swift` (생성)

**완료 조건**:
1. ✅ LevelService.swift 생성 및 기울기 계산 로직 구현
2. ✅ 수평 도달 판단 로직 구현
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 1.4: AngleService 구현

---

#### Task 1.4: AngleService 구현

**목적**:
자이로스코프 센서 데이터를 기반으로 정밀 각도(0~90°)를 계산하는 각도계 서비스를 구현합니다.

**관련 RQ**:
- RQ-4.1: 각도계 모드 선택 시 가이드라인 마커 표시 (15°/30°/45°/60°/90°)
- RQ-4.2: 실시간 각도선 회전 (장치 기울기 동기화)
- RQ-4.3: 현재 각도 0.1도 정밀도로 표시
- RQ-4.4: 목표 각도 비교 활성화 시 오차 표시
- RQ-4.5: 목표 각도 도달(±1.0°) 시 색상 변경 및 햅틱 피드백 (200ms 이내)
- RQ-4.6: 각도 측정 정확도 0.1도 이내

**구현 지침**:
1. `AngleService.swift` 생성
2. `CMDeviceMotion.attitude` 데이터 읽기
3. 기울기 각도 계산:
   - `angle = abs(attitude.pitch) * 180 / π`
   - 범위 제한 (0~90°)
4. 목표 각도 비교 기능:
   - 사용자 설정 목표 각도 저장 (`targetAngle`)
   - 오차 계산 (`error = currentAngle - targetAngle`)
   - 목표 도달 판단 (`isTargetReached = abs(error) < 1.0`)
5. 각도 문자열 포맷 (소수점 1자리): `String(format: "%.1f°", angle)`

**파일 생성/수정**:
- `Core/Services/AngleService.swift` (생성)

**완료 조건**:
1. ✅ AngleService.swift 생성 및 각도 계산 로직 구현
2. ✅ 목표 각도 비교 로직 구현
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 1.5: HapticFeedbackManager 구현

---

#### Task 1.5: HapticFeedbackManager 구현

**목적**:
수평/목표 각도 도달 시 햅틱 피드백을 제공하는 유틸리티를 구현합니다.

**관련 RQ**:
- RQ-3.4: 수평 도달 시 햅틱 피드백 (200ms 이내)
- RQ-4.5: 목표 각도 도달 시 햅틱 피드백 (200ms 이내)

**구현 지침**:
1. `HapticFeedbackManager.swift` 생성
2. `UIImpactFeedbackGenerator` 사용
3. `triggerSuccess()` 메서드 구현:
   - `UIImpactFeedbackGenerator(style: .medium).impactOccurred()`
4. 중복 호출 방지 로직 (200ms 쿨다운)

**파일 생성/수정**:
- `Utilities/HapticFeedbackManager.swift` (생성)

**완료 조건**:
1. ✅ HapticFeedbackManager.swift 생성
2. ✅ 햅틱 피드백 트리거 로직 구현
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 1.6: SensorCalibrationHelper 구현

---

#### Task 1.6: SensorCalibrationHelper 구현

**목적**:
센서 오류 및 보정 관련 유틸리티를 구현합니다.

**관련 RQ**:
- RQ-7.1: Motion & Orientation 권한 거부 시 안내 메시지 표시
- RQ-7.2: 센서 데이터 미수신 시 에러 메시지 표시
- RQ-7.3: 자기계 정확도 LOW 시 보정 안내 표시
- RQ-7.4: 센서 보정 시 8자 모션 애니메이션 표시
- RQ-7.5: 90도 초과 기울임 시 측정 일시 중지 및 안내

**구현 지침**:
1. `SensorCalibrationHelper.swift` 생성
2. Motion 권한 확인 메서드:
   - `checkMotionPermission() -> Bool`
3. 센서 데이터 유효성 확인:
   - `isSensorDataAvailable() -> Bool`
4. 보정 필요 여부 판단:
   - `isCalibrationNeeded(accuracy: CMMagneticFieldCalibrationAccuracy) -> Bool`
5. 과도한 기울기 감지:
   - `isExcessiveTilt(pitch: Double, roll: Double) -> Bool`

**파일 생성/수정**:
- `Utilities/SensorCalibrationHelper.swift` (생성)

**완료 조건**:
1. ✅ SensorCalibrationHelper.swift 생성
2. ✅ 권한 확인 및 센서 검증 로직 구현
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Phase 2: ViewModel 구현

---

### Phase 2: ViewModel 구현

#### Task 2.1: CompassViewModel 구현

**목적**:
나침반 화면의 비즈니스 로직 및 상태 관리를 담당하는 ViewModel을 구현합니다.

**관련 RQ**:
- RQ-2.1 ~ RQ-2.7 (나침반 모드 전체 요구사항)

**구현 지침**:
1. `CompassViewModel.swift` 생성
2. `@Published` 속성 정의:
   - `currentHeading: Double` (0~360°)
   - `directionText: String` (북, 북동 등)
   - `isCalibrationNeeded: Bool`
3. `CompassService` 의존성 주입
4. 센서 데이터 구독 및 상태 업데이트
5. 뷰 라이프사이클 메서드:
   - `startUpdates()`: 센서 데이터 수신 시작
   - `stopUpdates()`: 센서 데이터 수신 중지

**파일 생성/수정**:
- `Features/Compass/ViewModels/CompassViewModel.swift` (생성)

**완료 조건**:
1. ✅ CompassViewModel.swift 생성
2. ✅ 센서 데이터 구독 및 상태 업데이트 로직 구현
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 2.2: LevelViewModel 구현

---

#### Task 2.2: LevelViewModel 구현

**목적**:
수평계 화면의 비즈니스 로직 및 상태 관리를 담당하는 ViewModel을 구현합니다.

**관련 RQ**:
- RQ-3.1 ~ RQ-3.7 (수평계 모드 전체 요구사항)

**구현 지침**:
1. `LevelViewModel.swift` 생성
2. `@Published` 속성 정의:
   - `roll: Double` (좌우 기울기 ±45°)
   - `pitch: Double` (앞뒤 기울기 ±45°)
   - `isLevel: Bool` (수평 도달 상태)
   - `guidanceText: String` (예: "왼쪽으로 1.2°")
3. `LevelService` 의존성 주입
4. 센서 데이터 구독 및 상태 업데이트
5. 수평 도달 시 `HapticFeedbackManager` 호출
6. 뷰 라이프사이클 메서드:
   - `startUpdates()`
   - `stopUpdates()`

**파일 생성/수정**:
- `Features/Level/ViewModels/LevelViewModel.swift` (생성)

**완료 조건**:
1. ✅ LevelViewModel.swift 생성
2. ✅ 센서 데이터 구독 및 햅틱 피드백 연동
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 2.3: AngleViewModel 구현

---

#### Task 2.3: AngleViewModel 구현

**목적**:
각도계 화면의 비즈니스 로직 및 상태 관리를 담당하는 ViewModel을 구현합니다.

**관련 RQ**:
- RQ-4.1 ~ RQ-4.6 (각도계 모드 전체 요구사항)

**구현 지침**:
1. `AngleViewModel.swift` 생성
2. `@Published` 속성 정의:
   - `currentAngle: Double` (0~90°)
   - `targetAngle: Double?` (선택적)
   - `angleError: Double?` (목표 각도 비교 활성화 시)
   - `isTargetReached: Bool`
3. `AngleService` 의존성 주입
4. 센서 데이터 구독 및 상태 업데이트
5. 목표 각도 설정 메서드: `setTargetAngle(_ angle: Double)`
6. 목표 도달 시 `HapticFeedbackManager` 호출
7. 뷰 라이프사이클 메서드:
   - `startUpdates()`
   - `stopUpdates()`

**파일 생성/수정**:
- `Features/Angle/ViewModels/AngleViewModel.swift` (생성)

**완료 조건**:
1. ✅ AngleViewModel.swift 생성
2. ✅ 센서 데이터 구독 및 목표 각도 비교 로직 구현
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Phase 3: UI 구현 및 기능 연결

---

### Phase 3: UI 구현 및 기능 연결

#### Task 3.1: MainTabView 개발

**목적**:
나침반, 수평계, 각도계 3개 모드를 전환할 수 있는 메인 탭 뷰를 구현합니다.

**관련 RQ**:
- RQ-5.1: 좌우 스와이프로 모드 전환 (200ms 이내)
- RQ-5.2: 탭 버튼으로 모드 즉시 전환
- RQ-5.3: 모드 전환 시 센서 데이터 수집 유지
- RQ-5.4: 새 모드 UI 및 측정값 100ms 이내 표시
- RQ-5.5: 화면 켜짐 유지 설정 보존

**구현 지침**:
1. `MainTabView.swift` 생성
2. `TabView` 구조 구현:
   - `CompassView` 탭 (아이콘: 나침반)
   - `LevelView` 탭 (아이콘: 수평계)
   - `AngleView` 탭 (아이콘: 각도계)
3. `.tabViewStyle(.page)` 적용 (스와이프 제스처)
4. 각 탭 레이블 및 아이콘 설정
5. `@AppStorage("keepScreenOn")` 설정 바인딩
6. `UIApplication.shared.isIdleTimerDisabled` 제어

**파일 생성/수정**:
- `Features/Main/Views/MainTabView.swift` (생성)

**완료 조건**:
1. ✅ MainTabView.swift 생성 및 탭 구조 구현
2. ✅ 스와이프 및 탭 전환 기능 구현
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 3.2: CompassView 개발

> 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

---

#### Task 3.2: CompassView 개발

**목적**:
나침반 모드 화면을 구현하고 CompassViewModel과 연동합니다.

**관련 RQ**:
- RQ-2.1: 원형 나침반 UI 표시
- RQ-2.2: 60 FPS 나침반 회전 업데이트
- RQ-2.3: 각도 50ms 이내 표시
- RQ-2.4: 북(N) 빨간색, 현재 방향 파란색 강조
- RQ-2.5: 방향 텍스트 표시 (북, 북동 등)
- RQ-2.6: 자기계 정확도 LOW 시 보정 안내

**구현 지침**:
1. `CompassView.swift` 생성
2. `@StateObject var viewModel = CompassViewModel()` 선언
3. 원형 나침반 UI 구현:
   - `ZStack` 기반 레이아웃
   - 360도 눈금선 (30도 간격)
   - N/E/S/W 방향 레이블 (N은 빨간색)
   - 현재 방향 화살표 (파란색)
4. 각도 텍스트 표시 (중앙 하단):
   - `Text("\(viewModel.currentHeading, specifier: "%.0f")°")`
   - `Text(viewModel.directionText)`
5. 보정 안내 메시지 (조건부 표시):
   - `if viewModel.isCalibrationNeeded { ... }`
6. `.onAppear { viewModel.startUpdates() }`
7. `.onDisappear { viewModel.stopUpdates() }`

**파일 생성/수정**:
- `Features/Compass/Views/CompassView.swift` (생성)

**완료 조건**:
1. ✅ CompassView.swift 생성 및 원형 나침반 UI 구현
2. ✅ CompassViewModel 연동 및 실시간 업데이트
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 3.3: LevelView 개발

> 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

---

#### Task 3.3: LevelView 개발

**목적**:
수평계 모드 화면을 구현하고 LevelViewModel과 연동합니다.

**관련 RQ**:
- RQ-3.1: 기포관 시각화 및 중앙 십자선 표시
- RQ-3.2: 100ms마다 기포 위치 업데이트
- RQ-3.3: 기울기 각도 0.1도 정밀도로 표시
- RQ-3.4: 수평 도달 시 UI 색상 녹색 변경 및 햅틱 피드백
- RQ-3.5: 수평 도달 상태 텍스트 표시 ("거의 수평" 또는 "수평")
- RQ-3.6: 기울기 방향 안내 텍스트 (예: "왼쪽으로 1.2°")

**구현 지침**:
1. `LevelView.swift` 생성
2. `@StateObject var viewModel = LevelViewModel()` 선언
3. 기포관 시각화 UI 구현:
   - `ZStack` 기반 레이아웃
   - 중앙 십자선 (수평/수직 라인)
   - 흰색 원(기포) - 위치는 `viewModel.roll`/`viewModel.pitch`에 따라 이동
   - 배경색: 수평 도달 시 녹색, 아니면 회색
4. 기울기 각도 텍스트 표시:
   - 좌우: `Text("좌우: \(viewModel.roll, specifier: "%.1f")°")`
   - 앞뒤: `Text("앞뒤: \(viewModel.pitch, specifier: "%.1f")°")`
5. 상태 텍스트 표시:
   - `if viewModel.isLevel { Text("수평") } else { Text(viewModel.guidanceText) }`
6. `.onAppear { viewModel.startUpdates() }`
7. `.onDisappear { viewModel.stopUpdates() }`

**파일 생성/수정**:
- `Features/Level/Views/LevelView.swift` (생성)

**완료 조건**:
1. ✅ LevelView.swift 생성 및 기포관 UI 구현
2. ✅ LevelViewModel 연동 및 실시간 업데이트
3. ✅ 수평 도달 시 색상 변경 및 햅틱 피드백 확인
4. ✅ 빌드 성공
5. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 3.4: AngleView 개발

> 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

---

#### Task 3.4: AngleView 개발

**목적**:
각도계 모드 화면을 구현하고 AngleViewModel과 연동합니다.

**관련 RQ**:
- RQ-4.1: 가이드라인 마커 표시 (15°/30°/45°/60°/90°)
- RQ-4.2: 실시간 각도선 회전 (장치 기울기 동기화)
- RQ-4.3: 현재 각도 0.1도 정밀도로 표시
- RQ-4.4: 목표 각도 비교 활성화 시 오차 표시
- RQ-4.5: 목표 각도 도달 시 색상 녹색 변경 및 햅틱 피드백

**구현 지침**:
1. `AngleView.swift` 생성
2. `@StateObject var viewModel = AngleViewModel()` 선언
3. 각도계 UI 구현:
   - `ZStack` 기반 레이아웃
   - 가이드라인 마커 (15°, 30°, 45°, 60°, 90°) - 회색 점선
   - 현재 각도선 - `viewModel.currentAngle`에 따라 회전
   - 배경색: 목표 도달 시 녹색, 아니면 회색
4. 현재 각도 텍스트 표시:
   - `Text("\(viewModel.currentAngle, specifier: "%.1f")°")`
5. 목표 각도 비교 UI (선택적):
   - 목표 각도 입력 필드
   - 오차 표시: `Text("오차: \(viewModel.angleError ?? 0, specifier: "%+.1f")°")`
6. `.onAppear { viewModel.startUpdates() }`
7. `.onDisappear { viewModel.stopUpdates() }`

**파일 생성/수정**:
- `Features/Angle/Views/AngleView.swift` (생성)

**완료 조건**:
1. ✅ AngleView.swift 생성 및 각도계 UI 구현
2. ✅ AngleViewModel 연동 및 실시간 업데이트
3. ✅ 목표 각도 도달 시 색상 변경 및 햅틱 피드백 확인
4. ✅ 빌드 성공
5. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 3.5: 권한 요청 및 에러 처리 UI

> 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

---

#### Task 3.5: 권한 요청 및 에러 처리 UI

**목적**:
Motion & Orientation 권한 요청 및 센서 오류 시 안내 메시지를 표시합니다.

**관련 RQ**:
- RQ-1.5: Motion 권한 거부 시 권한 요청 얼럿 표시
- RQ-7.1: 권한 거부 시 설정 딥링크 버튼 포함
- RQ-7.2: 센서 데이터 미수신 시 에러 메시지 표시
- RQ-7.3: 자기계 정확도 LOW 시 보정 안내 표시
- RQ-7.4: 보정 시 8자 모션 애니메이션 표시
- RQ-7.5: 90도 초과 기울임 시 측정 일시 중지 및 안내

**구현 지침**:
1. `CompassLevelApp.swift` 수정
2. 앱 실행 시 Motion 권한 요청 로직 추가:
   - `CMMotionManager.isDeviceMotionAvailable` 확인
   - 권한 거부 시 `.alert()` 표시
   - 설정 딥링크 버튼: `UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)`
3. 센서 데이터 미수신 시 에러 얼럿:
   - "센서 데이터를 받아올 수 없습니다" + 재시작 버튼
4. 보정 안내 UI (CompassView에 추가):
   - "센서 정확도가 낮습니다. 주변 금속 물체를 멀리하고 보정을 진행해주세요"
   - 8자 모션 애니메이션 (Lottie 또는 SF Symbols 사용)
5. 과도한 기울김 감지 (LevelView/AngleView에 추가):
   - "휴대폰을 평평하게 들어주세요" 안내 메시지

**파일 생성/수정**:
- `App/CompassLevelApp.swift` (수정)
- `Features/Compass/Views/CompassView.swift` (수정)
- `Features/Level/Views/LevelView.swift` (수정)
- `Features/Angle/Views/AngleView.swift` (수정)

**완료 조건**:
1. ✅ Motion 권한 요청 및 에러 처리 로직 구현
2. ✅ 보정 안내 UI 추가
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 3.6: 화면 켜짐 유지 옵션 구현

> 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

---

#### Task 3.6: 화면 켜짐 유지 옵션 구현

**목적**:
장시간 측정 중 화면이 자동으로 꺼지지 않도록 옵션을 제공합니다.

**관련 RQ**:
- RQ-8.1: 화면 켜짐 유지 옵션 ON 시 자동 잠금 방지
- RQ-8.2: 화면 켜짐 유지 활성화 시 포그라운드에서만 유지
- RQ-8.3: 옵션 OFF 시 기본 자동 잠금 복원
- RQ-8.4: 앱 백그라운드 진입 시 화면 잠금 해제
- RQ-8.5: 설정을 UserDefaults에 영속 저장

**구현 지침**:
1. `MainTabView.swift` 수정
2. 상단 툴바에 화면 켜짐 유지 토글 버튼 추가:
   - `@AppStorage("keepScreenOn") var keepScreenOn = false`
   - `Toggle("화면 켜짐 유지", isOn: $keepScreenOn)`
3. `keepScreenOn` 변경 시 `UIApplication.shared.isIdleTimerDisabled` 업데이트
4. `.onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification))` 사용하여 백그라운드 진입 시 화면 잠금 해제

**파일 생성/수정**:
- `Features/Main/Views/MainTabView.swift` (수정)

**완료 조건**:
1. ✅ 화면 켜짐 유지 토글 버튼 추가
2. ✅ 옵션 동작 확인 (ON/OFF)
3. ✅ UserDefaults 영속 저장 확인
4. ✅ 빌드 성공
5. ✅ 런타임 에러 없음

**다음 단계**:
→ 전체 통합 테스트 및 최적화

> 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

---

### Phase 4: 통합 테스트 및 최적화

#### Task 4.1: 성능 최적화 및 통합 테스트

**목적**:
전체 앱의 성능을 최적화하고 모든 요구사항이 충족되었는지 검증합니다.

**관련 RQ**:
- 전체 RQ (RQ-1 ~ RQ-8)

**구현 지침**:
1. 센서 데이터 수집 주기 확인 (60 FPS 이상)
2. UI 업데이트 지연 시간 측정 (100ms 이내)
3. 햅틱 피드백 응답 시간 측정 (200ms 이내)
4. 메모리 사용량 모니터링 (Instruments 사용)
5. 배터리 소모 최적화 (백그라운드 시 센서 중지)
6. 전체 사용자 플로우 테스트:
   - 앱 실행 → 나침반 → 수평계 → 각도계 → 모드 전환
   - 수평 도달 → 햅틱 피드백 확인
   - 목표 각도 설정 → 목표 도달 → 햅틱 피드백 확인
   - 보정 안내 → 보정 실행
   - 화면 켜짐 유지 ON/OFF

**완료 조건**:
1. ✅ 모든 RQ 요구사항 충족 확인
2. ✅ 성능 최적화 완료 (60 FPS, 100ms 응답 시간)
3. ✅ 메모리 누수 없음
4. ✅ 빌드 성공
5. ✅ 런타임 에러 없음

**프로젝트 완료!**

---

## 개발 완료 체크리스트

### Phase 0: 프로젝트 세팅
- [ ] Xcode 프로젝트 생성
- [ ] 폴더 구조 생성
- [ ] Info.plist 권한 설정

### Phase 1: 센서 데이터 수집 및 처리
- [ ] SensorService 기본 구현
- [ ] CompassService 구현
- [ ] LevelService 구현
- [ ] AngleService 구현
- [ ] HapticFeedbackManager 구현
- [ ] SensorCalibrationHelper 구현

### Phase 2: ViewModel 구현
- [ ] CompassViewModel 구현
- [ ] LevelViewModel 구현
- [ ] AngleViewModel 구현

### Phase 3: UI 구현 및 기능 연결
- [ ] MainTabView 개발
- [ ] CompassView 개발
- [ ] LevelView 개발
- [ ] AngleView 개발
- [ ] 권한 요청 및 에러 처리 UI
- [ ] 화면 켜짐 유지 옵션 구현

### Phase 4: 통합 테스트 및 최적화
- [ ] 성능 최적화 및 통합 테스트

---

## 주의사항

1. **센서 업데이트 주기**: 60 FPS 이상 유지 (`updateInterval = 1/60`)
2. **UI 응답 시간**: 센서 데이터 → UI 업데이트 100ms 이내
3. **햅틱 피드백 응답 시간**: 수평/목표 도달 → 햅틱 200ms 이내
4. **정확도**: 방향 ±5°, 수평 ±0.5°, 각도 0.1° 이내
5. **백그라운드 처리**: 앱 백그라운드 진입 시 센서 데이터 수집 중지
6. **메모리 관리**: `CMMotionManager` 싱글톤 사용, 뷰 소멸 시 센서 중지

---

**작업 순서**: Phase 0 → Phase 1 → Phase 2 → Phase 3 → Phase 4
**예상 개발 기간**: 2-3주
**우선순위**: 모든 Task는 순차적으로 진행 (의존성 존재)
