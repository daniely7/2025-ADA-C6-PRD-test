<!--
🔄 신규 문서 생성 (2025-11-13): iOS 개발 공통 이슈 해결 가이드
📌 생성 이유:
- Item 찾는 문제 등 반복 발생 이슈의 체계적 문서화
- 개발자별 해결 방식 차이로 인한 품질 편차 해소
- 트러블슈팅 시간 단축 및 표준화된 해결 방안 제공

🎯 활용 목적:
- 개발 시작 전 예방 체크리스트 활용
- 문제 발생 시 즉시 참조 가능한 해결 가이드
- 코드 리뷰 시 품질 기준 참조 문서
-->

# CommonIssues_template.md — iOS 앱 개발 공통 이슈 해결 가이드

> **목적**: iOS 앱 개발 시 반복적으로 발생하는 문제들을 사전에 예방하고 빠르게 해결하기 위한 참조 문서
> **사용 시점**: 개발 시작 전 예방 체크 및 문제 발생 시 해결 가이드 참조

---

## ⚠️ 0단계 건너뛰기 문제 <!-- LOG-007: 개발 순서 무시 문제 -->

### 문제 설명
- AI가 Task.md/Task.json 생성 없이 바로 개발 시작
- Xcode 프로젝트 파일(.xcodeproj)을 AI가 직접 생성하려 함
- 체계적인 개발 순서 무시로 인한 혼란
- CLAUDE.md 0단계 자동화 규칙 무시

### 해결 방안

#### 1. 올바른 개발 순서 강제
```markdown
// ✅ 올바른 순서
1. PRD.md 분석
2. Task.md 생성 (Task_template.md 참조)
3. Task.json 생성 (Task_json_template.md 참조)
4. .xcodeproj 파일 존재 확인
   - 없으면: 사용자에게 Xcode 프로젝트 생성 안내 후 대기
   - 있으면: 폴더 구조 생성 후 개발 시작

// ❌ 잘못된 순서
1. PRD.md 분석
2. 바로 .xcodeproj 파일 생성
3. 바로 개발 시작
```

#### 2. 필수 체크 포인트
- [ ] Task.md 파일 존재 확인
- [ ] Task.json 파일 존재 확인  
- [ ] .xcodeproj 파일 존재 확인
- [ ] 사용자가 직접 Xcode 프로젝트 생성했는지 확인

---

## 🔧 Core Data vs SwiftData 강제 적용 문제 <!-- LOG-007: 기술 스택 룰 무시 문제 -->

### 문제 설명
- CLAUDE.md에서 "Core Data(필수)" 명시했지만 AI가 SwiftData 사용
- import SwiftData, @Model, @Query 등 금지된 코드 생성
- PRD.md의 SwiftData 언급을 CLAUDE.md 룰보다 우선시
- 템플릿 룰 무시로 인한 일관성 파괴

### 해결 방안

#### 1. 강제 기술 스택 체크
```swift
// ❌ 절대 금지
import SwiftData
@Model class MyEntity { }
@Query var items: [MyEntity]
let container = ModelContainer(for: MyEntity.self)

// ✅ 반드시 사용
import CoreData
class MyEntity: NSManagedObject { }
@FetchRequest var items: FetchedResults<MyEntity>
let container = NSPersistentContainer(name: "Model")
```

#### 2. 필수 검증 체크리스트
- [ ] import SwiftData 구문 없음
- [ ] @Model, @Query, ModelContainer 사용 없음
- [ ] Core Data 기반 NSManagedObject 사용
- [ ] @FetchRequest, NSPersistentContainer 사용

---

## 🔍 Item 찾는 문제 (Core Data 관련)

### 문제 설명
- Core Data Entity 관계 설정 미흡으로 인한 데이터 조회 실패
- FetchRequest에서 올바른 predicate 적용 안됨
- 날짜 기반 조회 시 시간대 문제 발생
- 중복 검증 로직 부재

### 해결 방안

#### 1. Core Data 관계 설정 체크리스트
```markdown
✅ Habit Entity 설정
- habitRecords: Relationship (1:N, Delete Rule: Cascade)
- isActive: Bool (기본값: true, 인덱스 설정)

✅ HabitRecord Entity 설정  
- habit: Relationship (N:1, Delete Rule: Nullify)
- date: Date (인덱스 설정)

✅ 인덱스 최적화
- Habit.name 필드에 인덱스 추가
- HabitRecord.date 필드에 인덱스 추가
```

#### 2. FetchRequest 최적화 패턴
```swift
// ❌ 잘못된 예시
@FetchRequest(
    sortDescriptors: [NSSortDescriptor(keyPath: \Habit.name, ascending: true)]
) var habits: FetchedResults<Habit>

// ✅ 올바른 예시
@FetchRequest(
    sortDescriptors: [NSSortDescriptor(keyPath: \Habit.name, ascending: true)],
    predicate: NSPredicate(format: "isActive == true")
) var habits: FetchedResults<Habit>
```

#### 3. HabitService 필수 메서드
```swift
class HabitService {
    // ✅ 대소문자 구분 없는 중복 검증
    func isHabitNameDuplicate(_ name: String) -> Bool {
        let request: NSFetchRequest<Habit> = Habit.fetchRequest()
        request.predicate = NSPredicate(format: "name LIKE[cd] %@", 
                                       name.trimmingCharacters(in: .whitespacesAndNewlines))
        
        do {
            let count = try context.count(for: request)
            return count > 0
        } catch {
            return false
        }
    }
    
    // ✅ 활성 습관만 조회
    func getActiveHabits() -> [Habit] {
        let request: NSFetchRequest<Habit> = Habit.fetchRequest()
        request.predicate = NSPredicate(format: "isActive == true")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Habit.name, ascending: true)]
        
        return (try? context.fetch(request)) ?? []
    }
}
```

---

## 📅 날짜 처리 문제

### 문제 설명
- 자정 기준 날짜 변경 감지 오류
- 시간대 차이로 인한 날짜 불일치
- 날짜별 기록 조회 시 시간 범위 문제

### 해결 방안

#### 1. DateHelper 필수 메서드
```swift
class DateHelper {
    // ✅ 정확한 자정 시간 계산
    static func startOfDay(for date: Date = Date()) -> Date {
        let calendar = Calendar.current
        return calendar.startOfDay(for: date)
    }
    
    // ✅ 날짜 동일성 검증
    static func isSameDay(_ date1: Date, _ date2: Date) -> Bool {
        let calendar = Calendar.current
        return calendar.isDate(date1, inSameDayAs: date2)
    }
    
    // ✅ 날짜 차이 계산
    static func daysBetween(_ startDate: Date, _ endDate: Date) -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: startDate, to: endDate)
        return components.day ?? 0
    }
}
```

#### 2. HabitRecordService 올바른 구현
```swift
class HabitRecordService {
    // ✅ 특정 날짜 기록 조회
    func getRecord(for habit: Habit, on date: Date) -> HabitRecord? {
        let startOfDay = DateHelper.startOfDay(for: date)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)!
        
        let request: NSFetchRequest<HabitRecord> = HabitRecord.fetchRequest()
        request.predicate = NSPredicate(format: "habit == %@ AND date >= %@ AND date < %@", 
                                       habit, startOfDay as NSDate, endOfDay as NSDate)
        request.fetchLimit = 1
        
        return try? context.fetch(request).first
    }
    
    // ✅ 오늘 날짜 기준 기록 생성
    func createRecord(for habit: Habit, date: Date = Date()) -> HabitRecord {
        let record = HabitRecord(context: context)
        record.id = UUID()
        record.habit = habit
        record.date = DateHelper.startOfDay(for: date)
        record.isCompleted = false
        return record
    }
}
```

---

## 🔒 입력 검증 문제

### 문제 설명
- 사용자 입력값 공백 처리 미흡
- 길이 제한 검증 누락
- 특수문자 처리 오류

### 해결 방안

#### 1. ValidationHelper 강화
```swift
enum ValidationResult {
    case success
    case failure(String)
}

class ValidationHelper {
    // ✅ 종합 이름 검증
    static func validateHabitName(_ name: String) -> ValidationResult {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedName.isEmpty {
            return .failure("습관 이름을 입력해주세요")
        }
        
        if trimmedName.count > 30 {
            return .failure("습관 이름은 30자 이내로 입력해주세요")
        }
        
        if trimmedName.count < 1 {
            return .failure("습관 이름은 최소 1자 이상 입력해주세요")
        }
        
        return .success
    }
    
    // ✅ 입력값 정제
    static func sanitizeInput(_ input: String) -> String {
        return input
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
    }
}
```

---

## 📄 Task.json 동기화 문제

### 문제 설명
- JSON 파일 업데이트 실패 시 상태 불일치
- 동시 접근으로 인한 파일 손상
- 백업 메커니즘 부재

### 해결 방안

#### 1. TaskManager 안전한 구현
```swift
class TaskManager {
    private static let lockQueue = DispatchQueue(label: "task.json.lock", qos: .utility)
    private static let backupFileName = "Task_backup.json"
    
    // ✅ 안전한 Task 상태 업데이트
    static func updateTaskStatus(taskId: Int, status: TaskStatus) {
        lockQueue.sync {
            do {
                // 백업 생성
                try createBackup()
                
                // JSON 읽기
                var taskData = try loadTaskJSON()
                
                // 상태 업데이트
                updateTaskInData(&taskData, taskId: taskId, status: status)
                
                // JSON 저장
                try saveTaskJSON(taskData)
                
            } catch {
                print("Task 상태 업데이트 실패: \\(error)")
                // 백업에서 복원 시도
                try? restoreFromBackup()
            }
        }
    }
    
    // ✅ 백업 생성
    private static func createBackup() throws {
        let originalURL = getTaskJSONURL()
        let backupURL = getBackupURL()
        
        if FileManager.default.fileExists(atPath: originalURL.path) {
            try FileManager.default.copyItem(at: originalURL, to: backupURL)
        }
    }
    
    // ✅ 백업에서 복원
    private static func restoreFromBackup() throws {
        let originalURL = getTaskJSONURL()
        let backupURL = getBackupURL()
        
        if FileManager.default.fileExists(atPath: backupURL.path) {
            try FileManager.default.copyItem(at: backupURL, to: originalURL)
        }
    }
}
```

---

## 🔤 뷰 이름 불일치 문제 <!-- LOG-003: 뷰 이름 표준화 및 일관성 규칙 -->

### 문제 설명
- Task.md에서 정의한 뷰명과 실제 SwiftUI 구현 불일치로 인한 컴파일 에러
- 실현 불가능한 뷰명 사용으로 인한 "Cannot find 'ViewName' in scope" 에러
- 개발자별 뷰명 패턴 차이로 인한 일관성 부족

### 해결 방안

#### 1. SwiftUI 표준 뷰명 규칙
```markdown
✅ 올바른 뷰명 패턴:
- ContentView: 메인 진입점 (Xcode 기본 생성)
- MainTabView: 탭 컨테이너  
- [Entity]ListView: 목록 화면 (예: BookListView, HabitListView)
- Add[Entity]View: 추가 화면 (예: AddBookView, AddHabitView)
- Edit[Entity]View: 편집 화면 (예: EditBookView, EditHabitView)
- [Entity]DetailView: 상세 화면 (예: BookDetailView, HabitDetailView)
- SettingsView: 설정 화면

❌ 지양할 뷰명 (컴파일 에러 원인):
- PermissionView → 시스템 권한 요청 API 사용
- HomeView → ContentView 사용
- DataContainer → PersistenceController 사용
- HistoryView → [Entity]ListView 사용  
- DashboardView → MainTabView 또는 ContentView 사용
```

#### 2. Task 작성 시 뷰명 검증 프로세스
```swift
// ✅ 올바른 Task 작성 예시
Task 3.1: "HabitListView 개발"
- 수정 파일: `HabitListView.swift`
- 클래스명: HabitListView
- 기능: 습관 목록 표시

// ❌ 잘못된 Task 작성 예시
Task 3.1: "HomeView 개발"  // HomeView는 SwiftUI 표준이 아님
Task 3.2: "PermissionView 개발"  // 권한은 시스템 API 사용
Task 3.3: "DataContainer 구현"  // View가 아님
```

#### 3. 프로젝트별 뷰명 체크리스트
```markdown
✅ 뷰명 검증 체크리스트:
- [ ] 모든 뷰명이 SwiftUI 명명 규칙 준수
- [ ] Entity명이 명확히 포함되어 있는가?
- [ ] Xcode 프로젝트 구조와 호환되는가?
- [ ] 다른 프레임워크 용어와 혼동되지 않는가?
- [ ] 파일명과 클래스명이 일치하는가?

예시 검증:
Book 앱의 경우:
✓ BookListView (올바름)
✓ AddBookView (올바름)
✓ EditBookView (올바름)
✗ HomeView (ContentView 사용)
✗ LibraryView (BookListView 사용)
```

#### 4. 컴파일 에러 해결 패턴
```swift
// 에러: Cannot find 'HomeView' in scope
// 해결: ContentView로 변경

// 에러: Cannot find 'PermissionView' in scope  
// 해결: 시스템 권한 요청 API 사용
import AVFoundation
AVCaptureDevice.requestAccess(for: .video) { granted in
    // 권한 처리
}

// 에러: Cannot find 'DataContainer' in scope
// 해결: PersistenceController 사용
@Environment(\.managedObjectContext) private var viewContext
```

---

## 📁 프로젝트 폴더 구조 문제 <!-- LOG-004: 폴더 구조 자동 생성 시스템 -->

### 문제 설명
- MVVM + Clean Architecture 폴더 구조 미적용으로 인한 코드 관리 어려움
- 수동 폴더 생성 시 일관성 부족 및 실수 발생
- 파일 이동 시 Xcode 프로젝트 참조 에러 

### 해결 방안

#### 1. 표준 MVVM + Clean Architecture 폴더 구조
```
[ProjectName]/
├── App/
│   └── [ProjectName]App.swift
├── Models/
│   ├── CoreData 모델 파일들
│   └── 데이터 구조체
├── ViewModels/
│   └── MVVM 패턴의 ViewModel들
├── Views/
│   ├── ContentView.swift
│   ├── 메인 화면들
│   └── 공통 컴포넌트들
├── Services/
│   ├── 비즈니스 로직
│   ├── API 클라이언트
│   └── 데이터 관리 서비스
├── Utilities/
│   ├── Extensions
│   ├── Helpers
│   └── Constants
└── Resources/
    ├── Assets.xcassets
    ├── Preview Content
    └── 기타 리소스 파일
```

#### 2. 자동 폴더 생성 프로세스
```swift
// ✅ 올바른 자동화 단계
1. 프로젝트 존재 확인 (.xcodeproj 파일)
2. 표준 폴더 구조 생성
3. 기존 파일 자동 이동:
   - ContentView.swift → Views/
   - [ProjectName]App.swift → App/
   - Assets.xcassets → Resources/
4. Xcode 프로젝트 참조 업데이트
5. 빌드 성공 확인

// ❌ 잘못된 수동 프로세스  
1. 사용자에게 폴더 생성 요청
2. 수동으로 파일 이동
3. 참조 에러 발생 가능
4. 일관성 없는 구조
```

#### 3. Xcode 프로젝트 참조 에러 해결
```swift
// 에러: 파일 경로 참조 실패
// 원인: 파일을 물리적으로만 이동, Xcode 프로젝트에서 참조 미업데이트

// 해결 방법:
1. Xcode에서 파일을 그룹으로 이동 (Drag & Drop)
2. "Move to Folder" 옵션 선택
3. 빌드 후 에러 확인
4. 필요시 Build Settings > Search Paths 업데이트
```

#### 4. 폴더 구조 검증 체크리스트
```markdown
✅ 폴더 구조 검증:
- [ ] 모든 표준 폴더가 생성되었는가?
- [ ] 파일들이 올바른 폴더에 위치하는가?
- [ ] Xcode 프로젝트에서 파일 참조가 정상인가?
- [ ] 빌드 에러가 없는가?
- [ ] 아키텍처 패턴(MVVM)을 따르는가?

❌ 문제 상황:
- 파일이 루트에 모두 위치
- 폴더명이 표준과 다름 (예: View 대신 Views)
- 파일 참조 에러로 빌드 실패
- 일관성 없는 구조
```

---

## 🔄 Swift 6 동시성 호환성 문제 <!-- LOG-005: Swift 6 동시성 문제 예방 -->

### 문제 설명
- Swift 6 언어 모드에서 발생하는 동시성 관련 컴파일 에러
- MainActor 격리 메서드/프로퍼티의 Sendable 클로저 내 접근 문제
- Timer 및 NotificationCenter 클로저의 동시성 위반
- 프레임워크별 에러 처리 패턴 불일치

### 해결 방안

#### 1. UIApplication 스코프 에러
```swift
// ❌ 잘못된 예시
import Foundation
import Combine
// UIApplication 사용하지만 UIKit import 없음

// ✅ 올바른 예시  
import Foundation
import Combine
import UIKit // UIApplication 사용 시 필수

NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)
```

#### 2. Timer 클로저 동시성 에러
```swift
// ❌ 잘못된 예시
Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
    self?.collectDataPoint() // MainActor 메서드 동기 호출 에러
}

// ✅ 올바른 예시
Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
    Task { @MainActor in
        self?.collectDataPoint()
    }
}
```

#### 3. NotificationCenter Sendable 클로저 에러  
```swift
// ❌ 잘못된 예시
NotificationCenter.default.addObserver(
    forName: UIApplication.willResignActiveNotification,
    object: nil,
    queue: .main
) { [weak self] _ in
    self?.backgroundStatus = .background // MainActor 프로퍼티 변경 에러
}

// ✅ 올바른 예시
NotificationCenter.default.addObserver(
    forName: UIApplication.willResignActiveNotification,
    object: nil,
    queue: .main
) { [weak self] _ in
    Task { @MainActor in
        self?.backgroundStatus = .background
    }
}
```

#### 4. CoreMotion 에러 처리 표준화
```swift
// ❌ 잘못된 예시
if let cmError = error as? CMError {
    switch cmError.code { // CMError에 .code 프로퍼티 없음
        // ...
    }
}

// ✅ 올바른 예시
if let nsError = error as NSError? {
    if nsError.domain == CMErrorDomain {
        switch CMErrorCode(rawValue: nsError.code) {
        case .motionActivityNotAuthorized:
            return "Motion & Fitness 권한이 필요합니다."
        case .motionActivityNotAvailable:
            return "이 기기에서는 걸음 측정이 지원되지 않습니다."
        default:
            return "CoreMotion 오류가 발생했습니다: \(nsError.localizedDescription)"
        }
    }
}
```

#### 5. 미사용 변수 경고 제거
```swift
// ❌ 잘못된 예시
let (canStart, reason) = validationService.canStartMeasurement()
// reason 변수를 사용하지 않음

guard let session = sessionProgress.currentSession else { return }
// session 변수를 실제로는 사용하지 않음

// ✅ 올바른 예시
let (canStart, _) = validationService.canStartMeasurement()

guard sessionProgress.currentSession != nil else { return }
```

---

## 📊 데이터 스택 선택 충돌 문제 <!-- LOG-006: 데이터 스택 충돌 문제 해결 -->

### 문제 설명
- PRD.md와 CLAUDE.md 간 데이터 스택 지정 충돌 (SwiftData vs Core Data)
- AI 판단 우선순위 불명확으로 인한 일관성 없는 구현
- SwiftData 사용 시 MainActor 관련 컴파일 에러 발생
- Task.md 생성 시 개발자 혼란 야기

### 해결 방안

#### 1. 우선순위 체계 적용
```markdown
// ✅ 올바른 우선순위
1순위: CLAUDE.md 고정 룰 (Core Data 필수)
2순위: PRD.md 도메인 특화 내용
3순위: AI 자율 판단

// ❌ 잘못된 판단
PRD.md에서 SwiftData 언급 → SwiftData 사용
CLAUDE.md 룰 무시 → 템플릿 일관성 파괴
```

#### 2. Task.md 작성 시 변경 패턴
```swift
// ❌ PRD.md 원본 내용 그대로 사용
**플랫폼:**
- SwiftData (데이터 저장)

**Task 구성:**
- SwiftData Entity 정의
- @Model 어노테이션 사용
- ModelContainer 설정

// ✅ CLAUDE.md 룰 우선 적용
**플랫폼:**
- Core Data (데이터 저장) // CLAUDE.md 룰 우선 적용

**Task 구성:**
- Core Data Entity 정의 (CLAUDE.md 룰 우선 적용)
- PersistenceController 구현
- Repository 패턴 적용
```

#### 3. SwiftData → Core Data 마이그레이션 가이드
```swift
// SwiftData 구조를 Core Data로 변경하는 패턴

// ❌ SwiftData 패턴
import SwiftData

@Model
class WalkingSession {
    var id: UUID
    var startTime: Date
}

// ✅ Core Data 패턴
import CoreData

@objc(WalkingSession)
public class WalkingSession: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var startTime: Date
}
```

#### 4. MainActor 에러 예방
```swift
// ❌ SwiftData MainActor 에러 발생 패턴
static let preview: ModelContainer = {
    container.mainContext // 에러 발생
}()

// ✅ Core Data 안전한 패턴  
static let preview: NSPersistentContainer = {
    let container = PersistentContainer()
    container.viewContext // 안전함
    return container
}()
```

#### 5. AI 판단 기준 명확화
```markdown
충돌 상황별 해결 원칙:

1. 기술 스택 충돌 시:
   - CLAUDE.md 룰 절대 우선
   - PRD.md 내용 무시
   - 변경 이유 주석 추가

2. 비즈니스 로직 충돌 시:
   - PRD.md 내용 우선
   - CLAUDE.md는 기술적 제약만 적용

3. 애매한 경우:
   - 보수적 판단 (기존 패턴 유지)
   - CLAUDE.md 룰 우선 적용
```

---

## 🔧 트러블슈팅 체크리스트

### Core Data 관련
- [ ] Entity 관계 설정 확인 (Delete Rule)
- [ ] 인덱스 설정 확인
- [ ] FetchRequest predicate 확인
- [ ] Context 저장 에러 핸들링 확인

### 날짜 처리 관련  
- [ ] DateHelper.startOfDay 사용 확인
- [ ] 시간대 설정 확인
- [ ] 날짜 비교 로직 확인
- [ ] Calendar.current 일관성 확인

### 입력 검증 관련
- [ ] 공백 제거 처리 확인
- [ ] 길이 제한 검증 확인
- [ ] 중복 검증 로직 확인
- [ ] 에러 메시지 사용자 친화성 확인

### JSON 동기화 관련
- [ ] 파일 잠금 메커니즘 확인
- [ ] 백업 생성 확인
- [ ] 원자적 업데이트 확인
- [ ] 복구 절차 확인

### 뷰 이름 관련 <!-- LOG-003: 뷰명 검증 항목 추가 -->
- [ ] 모든 뷰명이 SwiftUI 표준 규칙 준수
- [ ] 실현 불가능한 뷰명 제거됨 (PermissionView, DataContainer 등)
- [ ] 파일명과 클래스명 일치성 확인
- [ ] Entity명 기반 명명 규칙 적용

### 폴더 구조 관련 <!-- LOG-004: 폴더 구조 자동 생성 검증 항목 -->
- [ ] MVVM + Clean Architecture 표준 구조 적용
- [ ] 모든 필수 폴더 생성됨 (Models, ViewModels, Views, Services, Utilities, Resources)
- [ ] 기본 파일들이 올바른 폴더로 이동됨
- [ ] Xcode 프로젝트 참조 정상 작동
- [ ] 빌드 에러 없음

### Swift 6 동시성 관련 <!-- LOG-005: Swift 6 동시성 호환성 검증 항목 -->
- [ ] 모든 필수 프레임워크 import 확인 (UIKit, CoreMotion, Combine 등)
- [ ] Timer 클로저에 MainActor Task 래핑 적용
- [ ] NotificationCenter 클로저에 MainActor Task 래핑 적용
- [ ] CoreMotion 에러를 NSError + CMErrorCode 패턴으로 처리
- [ ] 미사용 변수를 _ 또는 Boolean 체크로 교체
- [ ] Swift 6 언어 모드에서 컴파일 에러 없음
- [ ] Sendable 관련 경고 모두 제거

### 데이터 스택 선택 관련 <!-- LOG-006: 데이터 스택 충돌 문제 검증 항목 -->
- [ ] CLAUDE.md 룰 우선순위 적용 (Core Data 필수)
- [ ] PRD.md의 SwiftData 언급 무시하고 Core Data 사용
- [ ] SwiftData 관련 import 구문 제거 (import SwiftData 금지)
- [ ] @Model, @Query 등 SwiftData 어노테이션 사용 금지
- [ ] PersistenceController 패턴 적용
- [ ] @Environment(\.managedObjectContext) 사용
- [ ] Core Data Entity 기반 구현 확인

---

## 📞 긴급 복구 가이드

### 1. Core Data 스키마 손상 시
```swift
// 1단계: 기존 데이터베이스 삭제
// 2단계: 새 스키마로 재생성  
// 3단계: 샘플 데이터 복원
```

### 2. Task.json 파일 손상 시
```bash
# 1단계: 백업 파일 확인
ls Task_backup.json

# 2단계: 백업에서 복원
cp Task_backup.json Task.json

# 3단계: 기본 템플릿으로 초기화 (백업 없는 경우)
cp Task_json_template.json Task.json
```

### 3. 날짜 데이터 불일치 시
```swift
// 1단계: 모든 날짜 데이터를 startOfDay 기준으로 정규화
// 2단계: 중복 레코드 제거
// 3단계: 일관성 검증
```

---

## 📋 예방 체크리스트

### 개발 시작 전
- [ ] CommonIssues_template.md 숙지
- [ ] Core Data 스키마 설계 검토
- [ ] 필수 Helper 클래스 구현 확인
- [ ] 테스트 케이스 준비

### 코드 리뷰 시  
- [ ] Item 찾는 문제 예방 코드 확인
- [ ] 날짜 처리 로직 검증
- [ ] 입력 검증 로직 확인
- [ ] JSON 동기화 안전성 확인
- [ ] 뷰명 표준 규칙 준수 여부 확인 <!-- LOG-003 -->
- [ ] 폴더 구조 표준 준수 여부 확인 <!-- LOG-004 -->
- [ ] Swift 6 동시성 호환성 확인 <!-- LOG-005 -->
- [ ] 필수 프레임워크 import 확인
- [ ] MainActor 격리 코드 검증
- [ ] 데이터 스택 일관성 확인 <!-- LOG-006 -->
- [ ] CLAUDE.md 룰 우선순위 준수 여부
- [ ] SwiftData 관련 구문 제거 확인
- [ ] 프로젝트명 자동 감지 및 동기화 확인 <!-- LOG-008 -->
- [ ] Task 문서 플레이스홀더 교체 완료 확인

### 배포 전
- [ ] 전체 기능 통합 테스트
- [ ] 에지 케이스 시나리오 테스트
- [ ] 백업 및 복구 테스트
- [ ] 성능 최적화 검증

## 🎯 프로젝트명 불일치 및 초기화 문제 <!-- LOG-008: 프로젝트 자동 감지 시스템 예방 규칙 -->

### 문제 유형: Task 문서와 실제 프로젝트명 불일치

#### ❌ 잘못된 예시 (기존 방식)
```
1. 사용자가 "MyHabitApp" 프로젝트 생성
2. Task.md에는 여전히 "NEW app" 또는 다른 플레이스홀더 남아있음
3. Task.json의 project.name이 실제 프로젝트명과 다름
4. 개발 중 혼란 발생 및 파일명 불일치
```

#### ✅ 올바른 예시 (LOG-008 적용)
```
1. 사용자가 "MyHabitApp" 프로젝트 생성
2. 프로젝트 자동 감지 시스템 실행
3. 모든 플레이스홀더를 "MyHabitApp"으로 자동 교체
4. 일관된 프로젝트명으로 개발 시작
```

### 예방 코드 패턴

#### 1. 프로젝트 감지 실패 처리
```python
# ❌ 잘못된 예시
def check_project():
    if not find_xcodeproj():
        return False  # 조용히 실패
        
# ✅ 올바른 예시  
def check_project():
    if not find_xcodeproj():
        print_user_guide()  # 명확한 사용자 안내
        return False
```

#### 2. 플레이스홀더 교체 검증
```python
# ❌ 잘못된 예시
def update_task_files(project_name):
    content = content.replace("NEW app", project_name)
    # 교체 결과 검증 없음
    
# ✅ 올바른 예시
def update_task_files(project_name):
    old_content = content
    content = content.replace("NEW app", project_name)
    if old_content == content:
        print("⚠️ 교체할 플레이스홀더를 찾을 수 없습니다")
    return content != old_content
```

#### 3. 원자적 업데이트 보장
```python
# ❌ 잘못된 예시
def update_files(project_name):
    update_task_md(project_name)  # 여기서 실패하면?
    update_task_json(project_name)  # 불일치 상태 발생
    
# ✅ 올바른 예시
def update_files(project_name):
    try:
        md_success = update_task_md(project_name)
        json_success = update_task_json(project_name)
        if not (md_success and json_success):
            raise Exception("부분 업데이트 실패")
        return True
    except Exception as e:
        print(f"❌ 업데이트 실패: {e}")
        return False
```

### 체크리스트

#### 프로젝트 초기화 시
- [ ] .xcodeproj 파일 존재 확인
- [ ] project.pbxproj 파일 유효성 검증
- [ ] SwiftUI + Core Data 설정 확인
- [ ] 모든 플레이스홀더 교체 완료
- [ ] 교체 결과 검증 통과
- [ ] 파일 무결성 확인

#### 개발 진행 중
- [ ] Task 문서와 실제 프로젝트명 일치 확인
- [ ] 프로젝트 구조 표준 준수
- [ ] 모든 참조가 올바른 프로젝트명 사용

### 문제 발생 시 해결 방법
1. **1차**: 템플릿에서 Task 문서 재생성
2. **2차**: 프로젝트명 수동 확인 후 재적용
3. **3차**: 프로젝트 재생성 가이드 제공

---

이 문서를 참조하여 일반적인 iOS 개발 이슈를 사전에 예방하고 빠르게 해결하세요.