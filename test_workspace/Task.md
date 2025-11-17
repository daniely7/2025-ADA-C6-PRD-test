# Simple Habit Tracker - 개발 작업 명세서

## 프로젝트 개요
- **앱명:** Simple Habit Tracker
- **목적:** 간단한 습관 추적 기능을 가진 iOS 앱
- **플랫폼:** iOS 16.0+, SwiftUI, Core Data (CLAUDE.md 룰 우선 적용)
- **아키텍처:** MVVM + Clean Architecture

## 📊 데이터 스택 선택 원칙 <!-- LOG-006: 데이터 스택 충돌 문제 해결 -->

**우선순위 적용:**
1순위: CLAUDE.md 고정 룰 (Core Data 필수)
2순위: PRD.md 도메인 특화 내용
3순위: AI 자율판단

- PRD.md에서 **SwiftData** 언급되어도 → **Core Data(필수)** 적용
- CLAUDE.md 룰이 절대 우선순위를 가짐

### ✅ Task 작성 시 데이터 스택 체크리스트
- [x] **데이터 스택을 Core Data로 명시**
- [x] **SwiftData 관련 import 구문 사용 금지** (import SwiftData ❌)
- [x] **SwiftData @Model 어노테이션 대신 Core Data Entity 사용**
- [x] **PersistenceController 및 Repository 패턴 적용**

## 개발 순서

### 0단계: 프로젝트 세팅

#### 작업 항목 (Task Breakdown) <!-- LOG-004: 폴더 구조 자동 생성 시스템 -->

**⚠️ 절대 금지 사항 (LOG-007)**:
- **Xcode 프로젝트 파일(.xcodeproj) 직접 생성 금지**
- **프로젝트가 없으면 개발 중단**: 사용자에게 프로젝트 생성 안내 후 대기
- **바로 개발 시작 금지**: 반드시 Task.md/Task.json 생성 후 진행

**필수 수행 사항**:
1. **프로젝트 존재 확인**: .xcodeproj 파일 존재 여부 체크
   - ❌ **프로젝트 없으면**: 즉시 개발 중단, 사용자에게 Xcode에서 프로젝트 생성 안내
   - ✅ **프로젝트 있으면**: 2단계로 진행
2. **표준 폴더 구조 생성**: Models, ViewModels, Views, Services, Utilities, Resources
3. **기본 파일 자동 이동**: 
   - ContentView.swift → Views/
   - [프로젝트명]App.swift → App/
   - Assets.xcassets → Resources/
4. **빌드 성공 확인**: 폴더 이동 후 빌드 에러 없는지 검증

#### Xcode 프로젝트 생성 가이드 (프로젝트 없을 경우)

1. **Xcode 실행** → "Create a new Xcode project" 선택
2. **iOS 탭** → "App" 선택 → Next
3. **프로젝트 설정 (원하는 이름으로 입력):**
   - **Product Name**: `[원하는 프로젝트명]` (예: SimpleHabitTracker, HabitApp 등)
   - **Team**: (본인 Apple Developer 계정)
   - **Organization Identifier**: `com.yourname.[프로젝트명소문자]`
   - **Bundle Identifier**: 자동 생성됨
   - **Language**: `Swift`
   - **Interface**: `SwiftUI`
   - **Use Core Data**: ✅ **반드시 체크** (필수)
   - **Include Tests**: ✅ 체크 (권장)
4. **저장 위치**: 원하는 위치 선택 후 "Create" 클릭
5. **빌드 테스트**: ⌘ + B 눌러서 빌드 성공 확인

**프로젝트 생성 완료 후 "생성 완료"라고 답변해주세요.**
**→ 이후 Task.md와 Task.json의 모든 프로젝트명이 자동으로 업데이트됩니다.**

#### 완료 기준
- Xcode 프로젝트 존재 확인 
- MVVM + Clean Architecture 표준 폴더 구조 생성 완료
- 기존 파일들의 적절한 폴더 자동 이동 완료
- 빌드 성공 확인 (Build Error 0개)

---

### 1단계: 데이터 모델링

#### Core Data Entity 정의 (CLAUDE.md 룰 우선 적용)

**Habit Entity** (Core Data 필수):
- 속성:
  - `name`: String (습관 이름)
  - `createdDate`: Date (생성일)
  - `isActive`: Bool (활성 상태, 기본값: true)
  - `id`: UUID (고유 식별자)
- 관계:
  - `habitRecords`: To-Many → HabitRecord (Cascade 삭제)

**HabitRecord Entity** (Core Data 필수):
- 속성:
  - `date`: Date (기록 날짜)
  - `isCompleted`: Bool (완료 여부)
  - `id`: UUID (고유 식별자)
- 관계:
  - `habit`: To-One → Habit (Nullify 삭제)

#### Repository 패턴 구현
**HabitRepository.swift**:
- Core Data 기반 CRUD 연산
- FetchRequest 최적화 (isActive == true predicate 사용)
- 중복 검증 로직 (LIKE[cd] predicate 사용)

**HabitRecordRepository.swift**:
- 날짜 기반 기록 조회 (DateHelper startOfDay 활용)
- 통계 계산 로직 (연속 달성일수, 달성률)

#### Core Data Stack 설정
**Persistence.swift** (PersistenceController):
- NSPersistentContainer 설정
- Preview용 인메모리 컨테이너
- CloudKit 동기화 설정 (선택사항)

#### 완료 기준
- .xcdatamodeld 파일 생성 및 Entity 정의 완료
- Repository 클래스 구현 완료
- PersistenceController 구현 완료
- 빌드 에러 없음

---

### 2단계: 비즈니스 로직 구현

#### HabitService.swift 구현
- 습관 추가/수정/삭제 비즈니스 로직
- 중복 검증 로직 (대소문자 무관 검증)
- ValidationHelper와 연동

#### HabitRecordService.swift 구현
- 일별 체크/언체크 기능
- 연속 달성일수 계산 알고리즘
- 오늘 달성률 계산 로직

#### DateHelper.swift 유틸리티 <!-- CommonIssues 예방 규칙 적용 -->
```swift
static func startOfDay(for date: Date) -> Date
static func isSameDay(_ date1: Date, _ date2: Date) -> Bool
static func daysBetween(_ date1: Date, _ date2: Date) -> Int
```

#### ValidationHelper.swift 유틸리티
```swift
static func validateHabitName(_ name: String) -> Bool
static func sanitizeInput(_ input: String) -> String
```

#### 완료 기준
- 모든 Service 클래스 구현 완료
- Helper 클래스 구현 완료
- 비즈니스 로직 테스트 통과

---

### 3단계: UI 구현 및 기능 연결

#### 📱 SwiftUI 뷰명 표준 규칙 적용 <!-- LOG-003: 뷰 이름 표준화 -->

**✅ 구현할 뷰 (표준 명명 규칙 적용)**:
- **ContentView.swift**: 메인 진입점 (PRD의 HomeView 대신 사용)
- **HabitListView.swift**: 습관 목록 화면 (등록된 습관들 표시)
- **AddHabitView.swift**: 습관 추가 화면
- **HabitDetailView.swift**: 습관 상세 및 통계 화면

**❌ PRD에서 언급된 잘못된 뷰명 수정**:
- ~~HomeView~~ → **ContentView** 사용
- ~~PermissionView~~ → 시스템 알림 사용

#### ViewModel 구현 (MVVM 패턴)

**HabitListViewModel.swift**:
- @Published var habits: [Habit]
- @FetchRequest 기반 습관 목록 관리
- 습관 추가/삭제 액션 처리

**HabitDetailViewModel.swift**:
- 선택된 습관의 상세 정보 관리
- 통계 데이터 계산 및 표시 (오늘 달성률, 연속 달성일수)
- 일별 체크/언체크 처리

#### SwiftUI Views 구현

**ContentView.swift**:
```swift
// 탭 기반 메인 화면 또는 단일 화면 네비게이션
TabView {
    HabitListView()
        .tabItem { Label("습관", systemImage: "list.bullet") }
    
    // 통계 탭 (필요시)
}
```

**HabitListView.swift**:
- 습관 목록 표시 (ForEach + FetchRequest)
- 스와이프 삭제 기능
- FloatingActionButton으로 습관 추가

**AddHabitView.swift**:
- 습관 이름 입력 폼
- 실시간 검증 (중복, 길이 체크)
- 저장/취소 버튼

**HabitDetailView.swift**:
- 습관 정보 표시
- 오늘 달성률, 연속 달성일수 표시
- 일별 체크 기능 (토글 버튼)

#### Core Data 통합
- @Environment(\.managedObjectContext) 활용
- @FetchRequest를 통한 실시간 데이터 바인딩
- Repository 패턴을 통한 데이터 액세스

#### 완료 기준
- 모든 화면 구현 및 네비게이션 완료
- MVVM 패턴 적용 완료
- Core Data 실시간 바인딩 완료
- UI/UX 반응성 테스트 통과

---

## 📋 Swift 6 동시성 호환성 체크리스트 <!-- LOG-005: Swift 6 동시성 문제 예방 -->

### 필수 Import 구문
- [ ] `import UIKit` (UIApplication scope 에러 해결)
- [ ] `import SwiftUI`
- [ ] `import CoreData`

### Timer/NotificationCenter 동시성 처리
- [ ] Timer 클로저에 `Task { @MainActor in }` 패턴 사용
- [ ] NotificationCenter observer를 MainActor Task로 래핑

### CoreData 관련 동시성 
- [ ] `@MainActor` 어노테이션을 ViewModel에 적용
- [ ] NSManagedObjectContext 메인 큐 사용

### 미사용 변수 처리
- [ ] 사용하지 않는 변수는 `_`로 처리
- [ ] Sendable 관련 경고 모두 제거

## 전체 개발 완료 기준

### 기능적 요구사항 (PRD.md 기반)
- [x] 습관 추가/수정/삭제 기능 구현
- [x] 습관별 일별 체크 기능 구현  
- [x] 오늘 달성률 계산 및 표시
- [x] 연속 달성 일수 계산 및 표시
- [x] Core Data 기반 영구 저장

### 기술적 요구사항 (CLAUDE.md 기반)
- [x] iOS 16.0+ 호환성
- [x] SwiftUI 기반 UI 구현
- [x] Core Data 영속 저장 (SwiftData 사용 금지 ✅)
- [x] MVVM + Clean Architecture 패턴
- [x] Repository 패턴 적용
- [x] Swift 6 동시성 호환성

### 품질 기준
- [ ] 빌드 에러 0개
- [ ] 컴파일 경고 최소화
- [ ] UI 반응성 테스트 통과
- [ ] 메모리 누수 없음

---

**개발 시작 전 체크리스트**:
- [x] Task.md 파일 생성 완료
- [x] Task.json 파일 생성 완료 (다음 단계)
- [ ] .xcodeproj 파일 존재 확인
- [ ] CLAUDE.md 가이드라인 숙지
- [ ] CommonIssues_template.md 예방 규칙 확인