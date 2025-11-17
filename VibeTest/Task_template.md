<!-- 
🔄 최근 업데이트 (2025-11-16): LOG-001 적용 - Core Data 필수 사용 명시
📌 변경 이유:
- LOG-001: SwiftData 대신 Core Data 필수 사용 룰 강화
- 모든 Entity 정의에서 Core Data 명시적 표기
- CommonIssues 예방 규칙과 일관성 유지

🎯 개선 효과:
- SwiftData 자동 선택 문제 완전 차단
- 템플릿 룰 일관성 보장
- 데이터 스택 관련 에러 예방

📋 이전 업데이트 (2025-11-13): Item 찾는 문제 해결방안 통합
- Core Data Entity 관계 설정 미흡으로 인한 데이터 조회 실패 예방
- 표준화된 검증 및 날짜 처리 로직 적용
-->

# Task_template.md — 앱별 개발 순서 템플릿

> **AI_PRD.md 문서를 기반으로 아래 작성 방법 및 문서 형식에 맞춰 Task.md 문서를 생성합니다.**
> **사용자가 지시하지 않은 추가 기능은 임의로 구현하지 않습니다.**
> **사용 시점**: 개발 시작부터 완료까지 지속적으로 참조  
> **용도**: 전체 개발 체크리스트 / **Task.json 작성에 필요** 

## 📋 SwiftUI 뷰명 표준 규칙 <!-- LOG-003: 뷰 이름 표준화 및 일관성 규칙 -->

### ✅ 올바른 뷰명 패턴
- **ContentView**: 메인 진입점 (Xcode 기본 생성)
- **MainTabView**: 탭 컨테이너 
- **[Entity]ListView**: 목록 화면 (예: HabitListView, SketchListView)
- **Add[Entity]View**: 추가 화면 (예: AddHabitView, AddSketchView)
- **Edit[Entity]View**: 편집 화면 (예: EditHabitView, EditSketchView)
- **[Entity]DetailView**: 상세 화면 (예: HabitDetailView)
- **SettingsView**: 설정 화면

### ❌ 지양할 뷰명 (컴파일 에러 원인)
- ~~PermissionView~~ → 시스템 권한 요청 사용
- ~~HomeView~~ → ContentView 사용
- ~~DataContainer~~ → PersistenceController 사용  
- ~~HistoryView~~ → [Entity]ListView 사용
- ~~DashboardView~~ → MainTabView 또는 ContentView 사용

### 🔍 뷰명 검증 체크리스트
Task 작성 시 반드시 확인:
- [ ] SwiftUI에서 실제 구현 가능한 뷰명인가?
- [ ] Xcode 프로젝트 구조와 일치하는가?
- [ ] 표준 네이밍 컨벤션을 따르는가?
- [ ] 다른 프레임워크 용어와 혼동되지 않는가?

## 📱 Swift 6 동시성 호환성 체크리스트 <!-- LOG-005: Swift 6 동시성 문제 예방 -->

### ✅ 필수 Import 구문 확인
각 파일 생성 시 반드시 확인:
- [ ] UIApplication 사용 시: `import UIKit` 추가
- [ ] Core Motion 사용 시: `import CoreMotion` 추가
- [ ] Combine Publisher 사용 시: `import Combine` 추가
- [ ] SwiftData 사용 시: `import SwiftData` 추가

### ✅ 동시성 코드 작성 규칙
Timer 및 비동기 작업 시:
- [ ] Timer 클로저에서 MainActor 메서드 호출 시 `Task { @MainActor in }` 래핑
- [ ] NotificationCenter 클로저에서 UI 업데이트 시 MainActor Task 래핑
- [ ] DispatchQueue.main.asyncAfter 내부도 MainActor Task 적용

### ✅ 에러 처리 표준화
CoreMotion 에러 처리 시:
- [ ] CMError 직접 캐스팅 대신 NSError + CMErrorCode 패턴 사용
- [ ] 모든 에러 케이스에 대한 사용자 친화적 메시지 제공
- [ ] nil 처리 및 기본 에러 메시지 제공

### 🔧 코드 품질 검증
구현 완료 후:
- [ ] 미사용 변수를 `_`로 교체
- [ ] Boolean 체크만 필요한 경우 변수 할당 방식 개선
- [ ] 모든 Swift 6 관련 경고 및 에러 제거

## 📊 데이터 스택 선택 원칙 <!-- LOG-006: 데이터 스택 충돌 문제 해결 -->

### ⚠️ 중요: CLAUDE.md 룰 우선 적용
**문서 간 충돌 시 우선순위**:
```
1순위: CLAUDE.md 고정 룰 (Core Data 필수)
2순위: PRD.md 도메인 특화 내용  
3순위: AI 자율 판단
```

**핵심 원칙**:
- PRD.md에서 **SwiftData** 언급되어도 → **Core Data(필수)** 적용
- 기술 스택은 절대 변경 불가
- 애매한 경우 보수적 판단 (기존 템플릿 패턴 유지)

### ✅ Task 작성 시 데이터 스택 체크리스트
- [ ] **데이터 스택을 Core Data로 명시**
- [ ] **SwiftData 관련 import 구문 사용 금지** (import SwiftData ❌)
- [ ] **PersistenceController 패턴 적용** 
- [ ] **Repository 패턴 구현 명시**
- [ ] **@Environment(\.managedObjectContext) 사용**
- [ ] **SwiftData @Model 어노테이션 대신 Core Data Entity 사용**

### 🚫 금지 사항
- SwiftData 관련 모든 구문 사용 금지
- @Model, @Query, ModelContainer 등 SwiftData 전용 어노테이션
- SwiftData 기반 템플릿 참조

### 🔄 변경 가이드
PRD.md에서 SwiftData 언급된 경우 Task.md 작성 시:
```markdown
# ❌ PRD.md 원본
- SwiftData (데이터 저장)

# ✅ Task.md 변경
- Core Data Entity 정의 (CLAUDE.md 룰 우선 적용)
- PersistenceController 구현  
- Repository 패턴 적용
``` 


```
# 데일리 습관 트래커 개발 명세서

## 0단계: 프로젝트 세팅

### 작업 항목 (Task Breakdown) <!-- LOG-004: 폴더 구조 자동 생성 시스템 -->

- MVVM + Clean Architecture 프로젝트 구조 자동 생성
  - Xcode 프로젝트가 이미 존재하는지 확인
  - 표준 폴더 구조 생성 (Models, ViewModels, Views, Services, Utilities, Resources)
  - 기존 파일들을 적절한 폴더로 자동 이동
  - 빌드 성공 확인

#### 프로젝트 구조 자동 생성 프로세스 <!-- LOG-004 -->

**1단계: 프로젝트 존재 여부 확인**
- 현재 디렉토리에 .xcodeproj 파일이 있는지 확인
- 없으면 사용자에게 Xcode 프로젝트 생성 안내

**2단계: 표준 폴더 구조 생성**
```
[ProjectName]/
├── App/
├── Models/
├── ViewModels/  
├── Views/
├── Services/
├── Utilities/
└── Resources/
```

**3단계: 기본 파일 자동 이동**
- ContentView.swift → Views/
- [ProjectName]App.swift → App/
- Assets.xcassets → Resources/
- Preview Content → Resources/

#### Xcode 프로젝트 생성 가이드 (프로젝트 없을 경우)

1. **Xcode 실행** → "Create New Project" 선택
2. **iOS 탭** → "App" 선택 → Next
3. **프로젝트 설정:**
   - Product Name: `[앱명에 맞게 수정]`
   - Team: (본인 계정)
   - Organization Identifier: `com.yourname`
   - Interface: **SwiftUI** ✅
   - Language: **Swift** ✅
   - Storage: **Core Data(필수)** ✅ <!-- LOG-001: Core Data 필수 사용 강제 -->
   - Include Tests: 선택 사항
4. **저장 위치:** 원하는 위치 선택 후 Create
5. **빌드 확인** (⌘ + B)

프로젝트 생성이 완료되면 **"생성 완료"**라고 답변해주세요.

### 완료 기준 <!-- LOG-004: 자동화된 완료 기준 -->
- Xcode 프로젝트 존재 확인 
- MVVM + Clean Architecture 표준 폴더 구조 생성 완료
- 기존 파일들의 적절한 폴더 자동 이동 완료
- 빌드 성공 확인 (Build Error 0)

---

## 1단계: 데이터 모델링

### 작업 항목 (Task Breakdown)
- Habit Entity 정의 (Core Data 필수) <!-- LOG-001: SwiftData 대신 Core Data 강제 적용 -->
  - id: UUID (Primary Key)
  - name: String (습관 이름)
  - emoji: String? (이모지, 선택 사항)
  - frequency: String (매일/주중/주말/주N회)
  - isActive: Bool (활성 상태, 기본값 true)
  - createdAt: Date (생성 날짜)
  - updatedAt: Date (수정 날짜)
  - habitRecords: Relationship (1:N, HabitRecord와 관계, Delete Rule: Cascade)
  - **수정 파일**:
    - `DailyHabitTracker.xcdatamodeld`
    - `Habit+CoreDataClass.swift`
    - `Habit+CoreDataProperties.swift`
  
- HabitRecord Entity 정의 (Core Data 필수) <!-- LOG-001: SwiftData 대신 Core Data 강제 적용 -->
  - id: UUID (Primary Key)
  - date: Date (기록 날짜)
  - isCompleted: Bool (완료 여부)
  - habit: Relationship (N:1, Habit과 관계, Delete Rule: Nullify)
  - **수정 파일**:
    - `DailyHabitTracker.xcdatamodeld`
    - `HabitRecord+CoreDataClass.swift`
    - `HabitRecord+CoreDataProperties.swift`

- PersistenceController 구현
  - Core Data Stack 초기화
  - Preview용 In-Memory Store
  - 에러 핸들링
  - **수정 파일**:
    - `PersistenceController.swift`

- 데이터 검증 규칙 정의
  - 습관 이름 길이 제한 (1-30자)
  - 중복 이름 검증 (대소문자 구분 없음, 공백 제거)
  - 날짜 유효성 검증
  - **수정 파일**:
    - `ValidationHelper.swift`

- Core Data 인덱스 및 최적화 설정
  - Habit.name 필드에 인덱스 추가
  - HabitRecord.date 필드에 인덱스 추가
  - FetchRequest 최적화를 위한 predicate 가이드라인
  - **수정 파일**:
    - `DailyHabitTracker.xcdatamodeld` (Index 설정)

### 완료 기준 (Definition of Done)
- Habit, HabitRecord Entity 정의 완료
- Entity 속성 및 관계 설정 완료
- PersistenceController 구현 완료
- 데이터 무결성 규칙 정의 완료
- Core Data 모델 버전 관리 설정
- Preview용 샘플 데이터 생성 함수 구현

---

## 2단계: 기능 구현

### 작업 항목 (Task Breakdown)
- HabitService 로직 구현
  - 습관 추가 로직 (context의 insert 메서드)
  - 습관 수정 로직
  - 습관 삭제 로직 (context의 delete 메서드)
  - 습관 목록 조회 로직 (isActive = true 필터링)
  - 중복 검증 로직 (LIKE[cd] predicate 사용, 공백 제거)
  - **필수 구현 메서드**:
    - `isHabitNameDuplicate(_:)` - 대소문자 무관 중복 검증
    - `getActiveHabits()` - 활성 습관만 조회
  - **수정 파일**:
    - `HabitService.swift`

- HabitRecordService 로직 구현
  - 오늘 날짜 체크 생성 로직
  - 체크 상태 토글 로직
  - 특정 날짜 기록 조회 로직 (DateHelper.startOfDay 활용)
  - 날짜별 완료율 계산 로직
  - **필수 구현 메서드**:
    - `getRecord(for:on:)` - 정확한 날짜 범위로 조회
    - `createRecord(for:date:)` - startOfDay 기준 생성
  - **수정 파일**:
    - `HabitRecordService.swift`

- 통계 계산 로직
  - 연속 달성 일수 계산
  - 최고 연속 기록 계산
  - 전체/주간/월간 달성률 계산
  - TOP 3 습관 계산 (연속 일수, 달성률 기준)
  - 오늘 달성률 계산
  - **수정 파일**:
    - `StatisticsService.swift`

- 캘린더 데이터 로직
  - 월간 달성 현황 계산
  - 날짜별 완료 습관 수 계산
  - 완벽한 날 판단 로직
  - **수정 파일**:
    - `CalendarService.swift`

- 날짜 관리 로직
  - 오늘 날짜 판단 (Calendar의 isDateInToday 메서드)
  - 자정 기준 날짜 변경 감지
  - 날짜 비교 및 차이 계산
  - **필수 구현 메서드**:
    - `startOfDay(for:)` - 정확한 자정 시간 계산
    - `isSameDay(_:_:)` - 날짜 동일성 검증
    - `daysBetween(_:_:)` - 날짜 차이 계산
  - **수정 파일**:
    - `DateHelper.swift`

- 입력 검증 로직
  - 습관 이름 유효성 검증 (1-30자)
  - 중복 이름 검증
  - 빈 값 검증 (공백 제거 후 검증)
  - **필수 구현 메서드**:
    - `validateHabitName(_:)` - 종합 이름 검증
    - `sanitizeInput(_:)` - 입력값 정제
  - **수정 파일**:
    - `ValidationHelper.swift`

- 데이터 저장 로직
  - Context 저장 (context의 save 메서드)
  - 에러 핸들링
  - 자동 저장 트리거
  - **수정 파일**:
    - `DataManager.swift`

- Task 상태 동기화 로직
  - Task.json 파일 읽기/쓰기
  - Task 상태 업데이트 (planned/inProgress/completed/onHold)
  - testStatus 동기화 (pending/ready/checking/checked/excluded)
  - 동기화 실패 시 복구 메커니즘
  - **필수 구현 메서드**:
    - `updateTaskStatus(taskId:status:)` - Task 상태 업데이트
    - `updateTestStatus(taskId:testStatus:)` - Test 상태 업데이트
    - `syncTaskJSON()` - JSON 파일 동기화
  - **수정 파일**:
    - `TaskManager.swift` (신규 생성)

### 완료 기준 (Definition of Done)
- 모든 CRUD 기능 구현 완료
- 통계 계산 로직 정확성 검증
- 연속 일수 계산 로직 검증
- 달성률 계산 로직 검증
- 입력 검증 로직 완성
- 데이터 저장/로딩 기능 완성
- 날짜 처리 로직 정확성 검증
- 단위 테스트 작성

---

## 3단계: UI 구현 및 기능 연결
> 3단계 Task 중 **아래 설정 규칙에 해당하는 Task는 작업 완료 후 다음 Task로 자동으로 넘어가지 않고, 사용자 테스트 확인을 받을 때까지 대기한다**

> **설정 규칙:**
- **UI 구현 단계 (milestone.type === "uiImplementation")** + **"View 개발" 또는 "화면 구현" 포함**
- 위 규칙에 포함되지 않는 Task는 사용자 테스트 확인 제외

> **테스트 체크리스트 작성 방법**
- 각 항목은 앱을 처음 실행하거나 최소한의 데이터만으로 즉시 확인 가능해야 함
- O/X로 답변이 가능한 질문이어야 함
- 전문 용어의 경우 일반 사용자가 이해할 수 있는 단어를 사용하여 표현할 것
  - 예시: 주간 습관 히트맵 -> 일주일 동안의 습관 달성 현황
- 구체적이고 명확한 표현을 사용할 것
- 첫번째 체크리스트는 "시뮬레이터 빌드가 잘 되나요?" 문장으로 고정

### 작업 항목 (Task Breakdown)
- MainTabView 개발
  - TabView 구조 구현
  - 습관 목록 탭
  - 통계 탭
  - 캘린더 탭
  - 탭 아이콘 및 레이블 설정
  - **수정 파일**:
    - `MainTabView.swift`
    - `DailyHabitTrackerApp.swift`
  - **테스트 체크리스트**:
    - 시뮬레이터 빌드가 잘 되나요?
    - 탭을 눌렀을 때 해당 화면으로 전환되나요?
    - 각 탭에 올바른 아이콘과 이름이 표시되나요?
    > 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

- HabitListView 개발
  - FetchRequest로 습관 목록 자동 바인딩 (isActive = true 필터링)
  - Environment의 managedObjectContext로 컨텍스트 주입
  - 오늘 날짜 표시
  - 습관 리스트 표시 및 정렬
  - 각 습관 행 UI (체크박스, 이름, 연속일수, 달성률)
  - 체크박스 탭 기능 연동 및 HabitRecordService 호출
  - 스와이프 삭제 제스처 및 삭제 기능 연동
  - 플러스 버튼 및 추가 화면 네비게이션
  - 빈 상태 UI (습관이 없을 때)
  - **필수 FetchRequest 설정**:
    ```swift
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Habit.name, ascending: true)],
        predicate: NSPredicate(format: "isActive == true")
    ) var habits: FetchedResults<Habit>
    ```
  - **수정 파일**:
    - `HabitListView.swift`
    - `HabitRowView.swift`
  - **테스트 체크리스트**:
    - 시뮬레이터 빌드가 잘 되나요?
    - 오늘 날짜가 정확하게 표시되나요?
    - 습관 목록이 제대로 보이나요?
    - 체크박스를 누르면 체크 상태가 변경되나요?
    - 스와이프로 습관을 삭제할 수 있나요?
    > 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

- HabitRowView 개발
  - 체크박스 UI 및 체크 상태 표시
  - 습관 이름 및 이모지 표시
  - 연속 달성 일수 표시 (🔥 아이콘 포함)
  - 달성률 표시 및 색상 구분
  - 탭 제스처로 상세/수정 화면 연동
  - 완료 상태에 따른 시각적 변화
  - **수정 파일**:
    - `HabitRowView.swift`
  - **테스트 체크리스트**:
    - 시뮬레이터 빌드가 잘 되나요?
    - 체크박스가 정상적으로 표시되나요?
    - 체크 여부에 따라 습관이 구분되어 보이나요?
    - 습관 이름과 이모지가 보이나요?
    > 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

- AddHabitView 개발
  - 습관 이름 입력 필드 및 검증 로직 연동
  - 이모지 선택 UI
  - 목표 빈도 선택 Picker
  - 저장 버튼 및 HabitService의 create 메서드 호출
  - 취소 버튼
  - 입력 검증 에러 메시지 표시
  - **수정 파일**:
    - `AddHabitView.swift`
    - `HabitService.swift`
  - **테스트 체크리스트**:
    - 시뮬레이터 빌드가 잘 되나요?
    - 습관 이름을 입력할 수 있나요?
    - 이모지를 선택할 수 있나요?
    - 목표 빈도를 선택할 수 있나요?
    - 저장 버튼을 누르면 새 습관이 추가되나요?
    > 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

- EditHabitView 개발
  - 기존 습관 데이터 로딩
  - 수정 가능 필드 표시
  - 저장 버튼 및 HabitService의 update 메서드 호출
  - 취소 버튼
  - 삭제 버튼 및 확인 알림
  - **수정 파일**:
    - `EditHabitView.swift`
    - `HabitService.swift`
  - **테스트 체크리스트**:
    - 시뮬레이터 빌드가 잘 되나요?
    - 기존 습관 정보가 제대로 표시되나요?
    - 정보를 수정할 수 있나요?
    - 저장 버튼을 누르면 변경사항이 저장되나요?
    - 삭제 버튼을 누르면 확인 알림이 나타나나요?
    > 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

- StatisticsView 개발
  - 전체 통계 카드 표시
  - 오늘 달성률 표시 및 계산 로직 연동
  - 주간 달성률 표시 및 계산 로직 연동
  - 월간 달성률 표시 및 계산 로직 연동
  - TOP 3 연속 기록 표시 및 계산 로직 연동
  - TOP 3 달성률 표시 및 계산 로직 연동
  - 주간 히트맵 표시
  - **수정 파일**:
    - `StatisticsView.swift`
    - `StatisticsService.swift`
  - **테스트 체크리스트**:
    - 시뮬레이터 빌드가 잘 되나요?
    - 오늘/주간/월간 달성률 영역이 표시되나요?
    - 연속 기록 영역이 표시되나요?
    - 일주일 동안의 습관 달성 현황이 보이나요?
    > 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

- CalendarView 개발
  - 월간 캘린더 그리드 구현
  - 각 날짜에 달성 현황 표시 및 계산 로직 연동
  - 날짜별 색상 구분 (완벽/부분/미달성)
  - 날짜 탭 기능 및 상세 기록 연동
  - 월 이동 버튼 (이전/다음)
  - **수정 파일**:
    - `CalendarView.swift`
    - `CalendarService.swift`
  - **테스트 체크리스트**:
    - 시뮬레이터 빌드가 잘 되나요?
    - 월간 캘린더가 제대로 표시되나요?
    - 날짜별로 달성 현황이 보이나요?
    - 날짜를 탭하면 상세 정보가 나타나나요?
    - 이전/다음 버튼으로 월을 이동할 수 있나요?
    > 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

- DayDetailView 개발
  - 선택한 날짜 표시
  - 해당 날짜의 습관 체크 현황 표시
  - 완료/미완료 습관 리스트
  - **수정 파일**:
    - `DayDetailView.swift`
  - **테스트 체크리스트**:
    - 시뮬레이터 빌드가 잘 되나요?
    - 선택한 날짜가 정확하게 표시되나요?
    - 해당 날짜의 습관 현황이 보이나요?
    - 완료/미완료 습관이 구분되어 표시되나요?
    > 🛑 **중단점**: 작업 완료 후 사용자 테스트 확인 대기

- HabitViewModel 구현
  - 습관 관련 비즈니스 로직 캡슐화
  - 통계 계산 로직 호출
  - 사용자 액션 처리
  - 데이터 저장 트리거
  - **수정 파일**:
    - `HabitViewModel.swift`

- 애니메이션 적용
  - 체크박스 토글 애니메이션
  - 습관 추가/삭제 애니메이션
  - 달성률 변경 애니메이션
  - 연속 일수 증가 애니메이션
  - **수정 파일**:
    - `AnimationHelper.swift`

### 완료 기준 (Definition of Done)
- 사후 검증 규칙(아래 명시) 통과
  - 2단계(기능 구현)에서 개발된 모든 로직이 3단계(UI 구현 및 기능 연결)에서 실제로 연동되는지 확인
  - 누락된 UI 연동이 있다면 3단계에 추가
  - 검증 방법: 2단계의 각 로직마다 "이 기능을 호출하는 UI 컴포넌트가 3단계에 명시되어 있는가?" 확인
- 모든 사용자 플로우 구현 완료
- 습관 CRUD 기능 정상 작동
- 체크 기능 정상 작동 및 실시간 반영
- 통계 계산 정확도 검증
- 캘린더 표시 정확도 검증
- 입력 검증 정상 작동
- 데이터 바인딩 정상 작동
- 애니메이션 자연스럽게 작동
- 색상 코드 정확하게 표시
- 사용성 테스트 통과

```
