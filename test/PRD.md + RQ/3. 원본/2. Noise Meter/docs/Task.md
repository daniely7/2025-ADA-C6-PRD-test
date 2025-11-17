# 소음 측정기 (Noise Meter) - 작업 명세서 (Task Specification)

## 프로젝트 개요

소음 측정기는 현재 공간의 소음 수준을 데시벨 수치와 실시간 그래프로 즉시 보여주는 iOS 앱입니다. 집중(공부), 녹음, 방송, 수면 등 조용한 환경이 필요한 사용자가 소음을 객관적으로 확인하고 기록할 수 있습니다.

## 개발 환경

- Xcode: 15.0+
- iOS Target: 17.0+
- 아키텍처: MVVM + Clean Architecture
- 데이터: Core Data
- 오디오: AVFoundation (AVAudioEngine)

---

## 구현 단계

### Phase 1: 프로젝트 세팅 + 데이터 모델링

#### Task 1.1: Xcode 프로젝트 생성 및 기본 구조 설정

**목적**:
소음 측정기 앱의 기본 프로젝트를 생성하고 폴더 구조를 설정합니다.

**구현 지침**:
1. Xcode에서 새 프로젝트 생성 (App Template, SwiftUI, Swift)
2. 프로젝트명: NoiseMeter
3. Bundle Identifier: com.example.noisemeter (또는 적절한 ID)
4. iOS Deployment Target: 17.0
5. 폴더 구조 생성:
   - Models/ (데이터 모델)
   - Views/ (UI 화면)
   - ViewModels/ (비즈니스 로직)
   - Services/ (오디오 측정, 데이터 저장)
   - Utilities/ (헬퍼, 확장)

**완료 조건**:
1. ✅ 프로젝트 생성 완료
2. ✅ 폴더 구조 설정 완료
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 1.2: Core Data 모델 정의

---

#### Task 1.2: Core Data 모델 정의 (측정 세션 Entity)

**목적**:
측정 세션 데이터를 저장하기 위한 Core Data Entity를 정의합니다.

**관련 RQ**:
- RQ-3.4: 측정 세션 저장 (시작 시간, 종료 시간, 지속시간, 최대/최소/평균 dB)
- RQ-3.5: 고유 식별자 할당

**구현 지침**:
1. NoiseMeter.xcdatamodeld 파일 생성
2. MeasurementSession Entity 정의
   - id: UUID (고유 식별자)
   - startTime: Date (측정 시작 시간)
   - endTime: Date (측정 종료 시간)
   - duration: Double (측정 지속시간, 초 단위)
   - maxDecibel: Double (최대 데시벨)
   - minDecibel: Double (최소 데시벨)
   - avgDecibel: Double (평균 데시벨)
3. Entity 관계 및 제약 조건 설정
4. Core Data Stack 초기화 코드 작성

**파일 생성/수정**:
- `NoiseMeter.xcdatamodeld` (생성)
- `Models/MeasurementSession+CoreDataClass.swift` (생성)
- `Models/MeasurementSession+CoreDataProperties.swift` (생성)

**완료 조건**:
1. ✅ MeasurementSession Entity 정의 완료
2. ✅ Core Data 파일 생성 완료
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 1.3: CoreDataManager 구현

---

#### Task 1.3: CoreDataManager 구현

**목적**:
Core Data CRUD 작업을 관리하는 서비스 클래스를 구현합니다.

**관련 RQ**:
- RQ-3.3: 측정 세션 저장 (1초 이내)
- RQ-6.3: 측정 세션 삭제 (1초 이내)
- RQ-6.5: 모든 세션 삭제

**구현 지침**:
1. `Services/CoreDataManager.swift` 생성
2. Singleton 패턴 적용 (shared instance)
3. Core Data Stack 초기화 (NSPersistentContainer)
4. CRUD 메서드 구현:
   - `func saveMeasurementSession(_ session: MeasurementSessionData) -> Bool`
   - `func fetchAllSessions() -> [MeasurementSession]`
   - `func deleteSession(_ session: MeasurementSession) -> Bool`
   - `func deleteAllSessions() -> Bool`
5. 에러 핸들링 및 로깅

**파일 생성/수정**:
- `Services/CoreDataManager.swift` (생성)

**완료 조건**:
1. ✅ CoreDataManager.swift 생성 완료
2. ✅ CRUD 메서드 구현 완료
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 2.1: 마이크 권한 처리

---

### Phase 2: 오디오 측정 기능 구현

#### Task 2.1: 마이크 권한 처리

**목적**:
마이크 권한을 요청하고 처리하는 로직을 구현합니다.

**관련 RQ**:
- RQ-1.1: 앱 실행 시 마이크 권한 요청
- RQ-1.8: 권한 거부 시 설정 화면 링크 제공

**구현 지침**:
1. Info.plist에 NSMicrophoneUsageDescription 추가
   - 설명: "소음 수준을 측정하기 위해 마이크 접근이 필요합니다."
2. `Services/PermissionManager.swift` 생성
3. AVAudioSession.requestRecordPermission 사용
4. 권한 상태 확인 로직 (granted/denied/notDetermined)
5. 권한 거부 시 설정 화면 딥링크 (UIApplication.openSettingsURLString)
6. 비동기 처리 (async/await)

**파일 생성/수정**:
- `Info.plist` (수정)
- `Services/PermissionManager.swift` (생성)

**완료 조건**:
1. ✅ PermissionManager.swift 생성 완료
2. ✅ 권한 요청 및 처리 로직 구현 완료
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 2.2: AudioEngine 기반 실시간 데시벨 측정

---

#### Task 2.2: AudioEngine 기반 실시간 데시벨 측정

**목적**:
AVAudioEngine를 사용하여 실시간으로 마이크 입력을 캡처하고 데시벨 값을 계산합니다.

**관련 RQ**:
- RQ-1.2: 마이크 활성화 및 3초 이내 데시벨 표시
- RQ-1.3: 0.1초마다 데시벨 업데이트
- RQ-5.1: 120dB 초과 경고
- RQ-5.2: 10dB 미만 메시지

**구현 지침**:
1. `Services/AudioMeasurementService.swift` 생성
2. AVAudioEngine 초기화
3. inputNode로부터 오디오 버퍼 캡처
4. installTap(onBus:) 사용하여 0.1초마다 오디오 샘플 수집
5. RMS(Root Mean Square) 계산
6. RMS를 데시벨로 변환 (dB = 20 * log10(RMS))
7. 측정값 퍼블리싱 (Combine 또는 @Published 사용)
8. 측정 시작/중지 메서드

**파일 생성/수정**:
- `Services/AudioMeasurementService.swift` (생성)

**완료 조건**:
1. ✅ AudioMeasurementService.swift 생성 완료
2. ✅ 실시간 데시벨 측정 구현 완료
3. ✅ 0.1초마다 업데이트 확인
4. ✅ 빌드 성공
5. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 2.3: 측정 세션 관리

---

#### Task 2.3: 측정 세션 관리 (시작/중지/통계 계산)

**목적**:
측정 세션의 시작, 중지, 통계(최대/최소/평균) 계산을 관리합니다.

**관련 RQ**:
- RQ-3.1: 최대/최소/평균값 연속 계산
- RQ-3.2: 실시간 통계 표시
- RQ-4.1: 중지 버튼 제공
- RQ-4.2: 중지 시 0.5초 이내 비활성화

**구현 지침**:
1. `Services/MeasurementSessionManager.swift` 생성
2. 측정 세션 상태 관리 (idle/measuring/stopped)
3. startMeasurement() 메서드:
   - 시작 시간 기록
   - AudioMeasurementService 시작
   - 통계 초기화
4. stopMeasurement() 메서드:
   - 종료 시간 기록
   - AudioMeasurementService 중지
   - 최종 통계 계산
5. 실시간 통계 계산:
   - 최댓값 추적
   - 최솟값 추적
   - 평균값 계산 (누적 합 / 샘플 수)
6. 측정 데이터 스트림 (Combine Publisher)

**파일 생성/수정**:
- `Services/MeasurementSessionManager.swift` (생성)

**완료 조건**:
1. ✅ MeasurementSessionManager.swift 생성 완료
2. ✅ 시작/중지/통계 계산 로직 구현 완료
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 3.1: 메인 측정 화면 UI

---

### Phase 3: UI 구현

#### Task 3.1: 메인 측정 화면 UI

**목적**:
실시간 데시벨 수치를 표시하고 측정을 제어하는 메인 화면을 구현합니다.

**관련 RQ**:
- RQ-1.4: 72pt 폰트로 데시벨 표시
- RQ-1.5-1.7: 색상 코딩 (0-40: 초록, 40-70: 노랑, 70+: 빨강)
- RQ-3.2: 최대/최소/평균값 실시간 표시
- RQ-4.1: 중지 버튼 표시

**구현 지침**:
1. `Views/MeasurementView.swift` 생성
2. VStack 레이아웃:
   - 상단: 현재 데시벨 수치 (72pt, 색상 코딩)
   - 중단: 실시간 그래프 (Task 3.2에서 구현)
   - 하단: 통계 표시 (최대/최소/평균)
3. 중지 버튼 (큰 원형 버튼)
4. 권한 거부 시 설정 화면 링크 표시
5. 극단값 경고 메시지 (120dB+, <10dB)
6. @StateObject로 ViewModel 연결

**파일 생성/수정**:
- `Views/MeasurementView.swift` (생성)

**완료 조건**:
1. ✅ MeasurementView.swift 생성 완료
2. ✅ 데시벨 수치 및 통계 UI 구현 완료
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 3.2: 실시간 그래프 컴포넌트

---

#### Task 3.2: 실시간 그래프 컴포넌트

**목적**:
최근 10초간의 데시벨 변화를 실시간으로 보여주는 라인 차트를 구현합니다.

**관련 RQ**:
- RQ-2.1: 측정 시작 시 그래프 표시
- RQ-2.2: 0.1초마다 그래프 업데이트
- RQ-2.3: 최근 10초 데이터만 표시
- RQ-2.4: FIFO 방식으로 데이터 추가/제거
- RQ-2.5: Y축 0-120dB
- RQ-2.6: 오른쪽에서 왼쪽으로 스크롤

**구현 지침**:
1. `Views/RealtimeChartView.swift` 생성
2. SwiftUI Charts 프레임워크 사용 (iOS 17+)
3. LineChart 구현:
   - X축: 시간 (0-10초)
   - Y축: 데시벨 (0-120dB)
4. 데이터 포인트 배열 (최대 100개, 10초 / 0.1초)
5. FIFO 큐 방식으로 오래된 데이터 제거
6. 애니메이션 효과 (부드러운 업데이트)
7. 그리드 라인 표시

**파일 생성/수정**:
- `Views/RealtimeChartView.swift` (생성)

**완료 조건**:
1. ✅ RealtimeChartView.swift 생성 완료
2. ✅ 실시간 그래프 구현 완료
3. ✅ 10초 윈도우 및 FIFO 로직 확인
4. ✅ 빌드 성공
5. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 3.3: 히스토리 화면 UI

---

#### Task 3.3: 히스토리 화면 UI

**목적**:
과거 측정 세션 기록을 조회하고 관리하는 화면을 구현합니다.

**관련 RQ**:
- RQ-3.6: 히스토리 화면에서 과거 세션 조회
- RQ-3.7: 날짜순 정렬 (최신순)
- RQ-6.1-6.2: 스와이프 삭제
- RQ-6.4-6.5: 전체 삭제
- RQ-6.7: 빈 상태 메시지

**구현 지침**:
1. `Views/HistoryView.swift` 생성
2. List 또는 ScrollView로 세션 목록 표시
3. 각 세션 항목:
   - 날짜 및 시간
   - 지속시간
   - 최대/최소/평균 dB
4. 스와이프 삭제 (swipeActions 또는 onDelete)
5. 상단 툴바에 "전체 삭제" 버튼
6. 삭제 확인 Alert
7. 빈 상태 UI ("측정 기록이 없습니다")
8. @StateObject로 ViewModel 연결

**파일 생성/수정**:
- `Views/HistoryView.swift` (생성)

**완료 조건**:
1. ✅ HistoryView.swift 생성 완료
2. ✅ 세션 목록 및 삭제 기능 구현 완료
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 4.1: ViewModel 연결 및 상태 관리

---

### Phase 4: 기능 연결 및 테스트

#### Task 4.1: ViewModel 연결 및 상태 관리

**목적**:
View와 Service 레이어를 연결하는 ViewModel을 구현하고 상태를 관리합니다.

**관련 RQ**:
- 모든 RQ (View와 비즈니스 로직 연결)

**구현 지침**:
1. `ViewModels/MeasurementViewModel.swift` 생성
   - @Published 속성: currentDecibel, maxDecibel, minDecibel, avgDecibel
   - @Published 속성: isMeasuring, chartData
   - startMeasurement() 메서드
   - stopMeasurement() 메서드
   - saveMeasurement() 메서드
   - AudioMeasurementService 및 MeasurementSessionManager 의존성 주입
2. `ViewModels/HistoryViewModel.swift` 생성
   - @Published 속성: sessions
   - fetchSessions() 메서드
   - deleteSession() 메서드
   - deleteAllSessions() 메서드
   - CoreDataManager 의존성 주입
3. Combine을 사용한 데이터 스트림 연결
4. 에러 핸들링 및 로딩 상태 관리

**파일 생성/수정**:
- `ViewModels/MeasurementViewModel.swift` (생성)
- `ViewModels/HistoryViewModel.swift` (생성)
- `Views/MeasurementView.swift` (수정)
- `Views/HistoryView.swift` (수정)

**완료 조건**:
1. ✅ ViewModel 파일 생성 완료
2. ✅ View-ViewModel 연결 완료
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 4.2: 엣지 케이스 처리

---

#### Task 4.2: 엣지 케이스 처리

**목적**:
PRD에 정의된 엣지 케이스와 에러 상태를 처리합니다.

**관련 RQ**:
- RQ-1.8: 마이크 권한 거부 처리
- RQ-5.1: 120dB 초과 경고
- RQ-5.2: 10dB 미만 메시지
- RQ-4.4: 세션 저장/삭제 선택

**구현 지침**:
1. 마이크 권한 거부 시:
   - 설정 화면 딥링크 제공
   - 안내 메시지 표시
2. 극단값 처리:
   - 120dB 초과 시 경고 배너 표시
   - 10dB 미만 시 안내 메시지 표시
   - 측정은 계속 진행
3. 측정 중지 시 Alert:
   - "저장" 또는 "취소" 옵션
   - 저장 시 Core Data에 저장
   - 취소 시 세션 데이터 폐기
4. 히스토리 삭제 확인 Alert
5. Core Data 저장/삭제 실패 시 에러 메시지

**파일 생성/수정**:
- `ViewModels/MeasurementViewModel.swift` (수정)
- `ViewModels/HistoryViewModel.swift` (수정)
- `Views/MeasurementView.swift` (수정)
- `Views/HistoryView.swift` (수정)

**완료 조건**:
1. ✅ 모든 엣지 케이스 처리 완료
2. ✅ Alert 및 에러 메시지 구현 완료
3. ✅ 빌드 성공
4. ✅ 런타임 에러 없음

**다음 단계**:
→ Task 4.3: 전체 통합 테스트

---

#### Task 4.3: 전체 통합 테스트

**목적**:
앱의 전체 기능을 통합 테스트하고 최종 검증합니다.

**관련 RQ**:
- 모든 RQ (전체 기능 검증)

**구현 지침**:
1. 시뮬레이터 및 실제 디바이스에서 테스트
2. 주요 시나리오 검증:
   - 앱 실행 → 마이크 권한 → 즉시 측정 시작
   - 실시간 데시벨 표시 및 그래프 업데이트
   - 측정 중지 → 저장 → 히스토리 확인
   - 히스토리에서 세션 삭제
3. 엣지 케이스 검증:
   - 권한 거부 시나리오
   - 극단값 (120dB+, <10dB) 시나리오
   - 빈 히스토리 상태
4. 성능 검증:
   - 3초 이내 데시벨 표시 (RQ-1.2)
   - 0.1초마다 업데이트 (RQ-1.3, RQ-2.2)
   - 1초 이내 저장/삭제 (RQ-3.3, RQ-6.3)
5. UI/UX 검증:
   - 72pt 폰트 가독성
   - 색상 코딩 정확성
   - 그래프 부드러움
6. 버그 수정 및 리팩토링

**파일 생성/수정**:
- 필요 시 모든 파일 수정 가능

**완료 조건**:
1. ✅ 모든 주요 시나리오 테스트 통과
2. ✅ 모든 엣지 케이스 테스트 통과
3. ✅ 성능 요구사항 충족
4. ✅ UI/UX 품질 검증 완료
5. ✅ 빌드 성공
6. ✅ 런타임 에러 없음

**다음 단계**:
→ 개발 완료, 배포 준비

---

## 개발 완료 기준

모든 Phase의 Task가 완료되고 다음 조건을 만족하면 개발이 완료됩니다:

1. ✅ 모든 RQ 요구사항 구현 완료
2. ✅ 모든 빌드 에러 해결
3. ✅ 모든 런타임 에러 해결
4. ✅ 시뮬레이터 및 실제 디바이스에서 정상 작동
5. ✅ 성능 요구사항 충족 (3초 이내 표시, 0.1초 업데이트, 1초 저장/삭제)
6. ✅ UI/UX 가이드라인 준수
