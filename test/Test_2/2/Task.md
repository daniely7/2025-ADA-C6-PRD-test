# 걷기 분석 앱 - 개발 작업 명세서

## 프로젝트 개요
- **앱명:** 걷기 분석 앱 (StepAnalysisApp)
- **목적:** 실시간 걸음수·속도·보폭 측정 및 그래프 표시
- **플랫폼:** iOS 16.0+, SwiftUI, Core Data

## 개발 순서

### 0단계: 프로젝트 세팅
#### 작업 항목
- 프로젝트 존재 확인 및 생성
  - Xcode 프로젝트 파일(.xcodeproj) 확인
  - 없을 경우 StepAnalysisApp 프로젝트 생성 (iOS 16.0+, SwiftUI)
- 표준 폴더 구조 자동 생성
  - Models/ (데이터 모델)
  - ViewModels/ (뷰모델)
  - Views/ (SwiftUI 뷰)
  - Services/ (비즈니스 로직)
  - Utilities/ (유틸리티 클래스)
  - Resources/ (리소스 파일)
- 기본 파일 이동
  - ContentView.swift → Views/
  - StepAnalysisAppApp.swift → App/
  - Assets.xcassets → Resources/
- 빌드 성공 확인
  - 폴더 이동 후 에러 없는지 검증

#### 수정 파일
- 프로젝트 구조 전체

#### 테스트 체크리스트
- [ ] 프로젝트가 에러 없이 빌드됨
- [ ] 시뮬레이터에서 기본 화면 표시됨

### 1단계: 데이터 모델링
#### 작업 항목
- WalkingSession Entity 정의 (Core Data)
  - id: UUID (Primary Key)
  - startTime: Date (시작 시간)
  - endTime: Date? (종료 시간)
  - totalSteps: Int32 (총 걸음수)
  - averageSpeed: Double (평균 속도, km/h)
  - averageStride: Double (평균 보폭, cm)
  - isActive: Bool (활성 상태)
- StepData Entity 정의 (Core Data)
  - id: UUID (Primary Key)
  - timestamp: Date (측정 시간)
  - stepCount: Int32 (누적 걸음수)
  - currentSpeed: Double (현재 속도)
  - currentStride: Double (현재 보폭)
  - session: WalkingSession (관계)
- Core Data 관계 설정
  - WalkingSession ↔ StepData (일대다 관계)
  - Delete Rule: WalkingSession → StepData (Cascade)
  - Delete Rule: StepData → WalkingSession (Nullify)
- PersistenceController 구현
  - Core Data 스택 설정
  - 에러 핸들링 및 백업 메커니즘

#### 수정 파일
- Models/WalkingSession+CoreDataClass.swift
- Models/WalkingSession+CoreDataProperties.swift
- Models/StepData+CoreDataClass.swift
- Models/StepData+CoreDataProperties.swift
- Models/PersistenceController.swift
- StepAnalysisApp.xcdatamodeld

#### 테스트 체크리스트
- [ ] Core Data 스택이 정상적으로 초기화됨
- [ ] Entity 관계가 올바르게 설정됨
- [ ] 데이터 저장 및 조회 테스트 성공

### 2단계: 핵심 서비스 구현
#### 작업 항목
- MotionService 구현 (CoreMotion)
  - CMPedometer를 이용한 걸음수 측정
  - 실시간 속도 및 보폭 계산
  - 권한 요청 및 에러 핸들링
  - 0.5초 이내 센서 활성화
- SessionService 구현
  - 세션 시작/일시정지/종료 관리
  - 실시간 데이터 업데이트
  - Core Data 자동 저장
- Repository 패턴 구현
  - WalkingSessionRepository
  - StepDataRepository
  - 데이터 CRUD 작업 캡슐화
- ValidationHelper 구현
  - 센서 데이터 검증
  - 입력값 정제
  - 에러 상태 처리

#### 수정 파일
- Services/MotionService.swift
- Services/SessionService.swift
- Services/WalkingSessionRepository.swift
- Services/StepDataRepository.swift
- Utilities/ValidationHelper.swift

#### 테스트 체크리스트
- [ ] Motion & Fitness 권한 요청이 정상 작동함
- [ ] 걸음수가 실시간으로 측정됨
- [ ] 세션 시작/중지가 정상 작동함
- [ ] 데이터가 Core Data에 자동 저장됨

### 3단계: ViewModel 구현
#### 작업 항목
- WalkingViewModel 구현
  - 세션 상태 관리 (idle, running, paused)
  - 실시간 걸음수, 속도, 보폭 상태
  - 그래프 데이터 관리
  - 에러 상태 처리
- HistoryViewModel 구현
  - 저장된 세션 목록 관리
  - 필터링 및 정렬 기능
  - 세션 삭제 기능
- ChartDataService 구현
  - 실시간 그래프 데이터 변환
  - 부드러운 애니메이션 데이터
  - 시간축 관리

#### 수정 파일
- ViewModels/WalkingViewModel.swift
- ViewModels/HistoryViewModel.swift
- Services/ChartDataService.swift

#### 테스트 체크리스트
- [ ] ViewModel 상태 변경이 UI에 반영됨
- [ ] 실시간 데이터 바인딩이 정상 작동함
- [ ] 그래프 데이터가 올바르게 생성됨

### 4단계: UI 구현 
#### 작업 항목
- ContentView 수정
  - 메인 화면 레이아웃
  - 탭 기반 네비게이션 구조
- WalkingView 구현
  - 실시간 측정 화면
  - 시작/일시정지/종료 버튼 (크기 및 위치 최적화)
  - 3대 핵심 지표 표시 (걸음수, 속도, 보폭)
  - 실시간 그래프 (부드러운 곡선, 파란색 라인)
- HistoryListView 구현
  - 세션 목록 표시
  - 스와이프 삭제 기능
  - 빈 상태 메시지
- SessionDetailView 구현
  - 세션 상세 정보
  - 그래프 표시
  - 요약 통계

#### 수정 파일
- Views/ContentView.swift
- Views/WalkingView.swift
- Views/HistoryListView.swift
- Views/SessionDetailView.swift

#### 테스트 체크리스트
- [ ] 시작 버튼 탭 시 0.5초 내 측정 시작됨
- [ ] 걸음마다 그래프가 실시간으로 업데이트됨
- [ ] 3대 지표가 큰 폰트로 명확히 표시됨
- [ ] 세션 종료 시 요약 화면이 표시됨
- [ ] 지난 기록 목록이 정상 표시됨

### 5단계: 권한 및 에러 처리
#### 작업 항목
- 권한 요청 플로우 구현
  - Motion & Fitness 권한 체크
  - 설정 앱 딥링크 제공
  - 권한 거부 시 대체 메시지
- 에러 상태 처리
  - 센서 오류 메시지
  - 저장 실패 처리
  - 백그라운드 전환 시 자동 일시정지
- 데이터 자동 삭제 기능
  - 30일 이상 데이터 정리
  - 사용자 설정 가능한 보관 기간

#### 수정 파일
- Services/PermissionService.swift
- Utilities/ErrorHandler.swift
- Services/DataCleanupService.swift

#### 테스트 체크리스트
- [ ] 권한 거부 시 설정 유도 메시지 표시됨
- [ ] 센서 오류 시 적절한 메시지 표시됨
- [ ] 백그라운드 전환 시 자동 일시정지됨
- [ ] 오래된 데이터가 자동 삭제됨

### 6단계: 최종 통합 및 테스트
#### 작업 항목
- 전체 앱 플로우 검증
  - 시작 → 측정 → 저장 → 조회 플로우
  - 에러 시나리오 테스트
  - 성능 최적화 확인
- UI/UX 최적화
  - 한 손 조작 편의성 검증
  - 큰 폰트 가독성 확인
  - 버튼 크기 및 터치 영역 최적화
- 빌드 최적화
  - 미사용 코드 제거
  - Swift 6 동시성 이슈 해결
  - 메모리 누수 검사

#### 수정 파일
- 전체 프로젝트 파일

#### 테스트 체크리스트
- [ ] 전체 플로우가 정상 작동함
- [ ] 실제 기기에서 센서 측정이 정확함
- [ ] 메모리 누수가 없음
- [ ] 배터리 소모가 적절한 수준임
- [ ] 앱이 안정적으로 동작함