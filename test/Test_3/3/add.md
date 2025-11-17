# 템플릿 변경 로그

> **목적**: 템플릿 파일 변경 사항을 체계적으로 추적 및 관리  
> **작성일**: 2025-11-16  
> **로그 ID 규칙**: 
> - LOG-001~099: CLAUDE.md 관련
> - LOG-100~199: Task_template.md 관련  
> - LOG-200~299: Task_json_template.md 관련
> - LOG-300~399: Task_make.md 관련
> - LOG-900~999: 통합/전체 시스템 관련

---

## [LOG-001] Core Data 강제 적용 룰 추가

**날짜**: 2025-11-16  
**분류**: CLAUDE.md 관련  
**우선순위**: 높음

### 🚨 문제 상황
- **현상**: 새 템플릿에서 SwiftData가 자동 선택됨
- **원인**: PRD.md 내용이 CLAUDE.md 고정 룰보다 우선시됨
- **영향**: CommonIssues 예방 규칙 효과 상실, 기존 템플릿과 일관성 파괴

### 🔧 변경 내용
1. **CLAUDE.md 수정**:
   - "Core Data(추천)" → "Core Data(필수)"로 변경
   - PRD.md SwiftData 언급시에도 Core Data 강제 적용 명시
   - AI 판단 우선순위 명확화: CLAUDE.md 룰 > PRD.md > 기타

2. **Task_template.md 보완**:
   - 데이터 스택 관련 주석 추가
   - Core Data 필수 사용 안내

### 📁 영향 파일
- `CLAUDE.md` - 주요 룰 변경
- `Task_template.md` - 보완 내용 추가

### ✅ 기대 효과
- SwiftData 자동 선택 문제 해결
- 템플릿 룰 일관성 확보
- CommonIssues 예방 규칙 정상 작동
- 기존 워크플로우와 호환성 유지

### 🧪 테스트 방법
1. 새로운 앱 개발 요청 시 Core Data 자동 선택 확인
2. PRD.md에 SwiftData 언급되어도 Core Data로 변경되는지 검증
3. 생성된 Task.md에서 Core Data 관련 내용 포함 확인

---

## [LOG-002] AI 판단 우선순위 체계화

**날짜**: 2025-11-16  
**분류**: CLAUDE.md 관련  
**우선순위**: 중간

### 🚨 문제 상황
- **현상**: PRD.md와 CLAUDE.md 룰 간 충돌 시 일관성 없는 판단
- **원인**: AI 판단 우선순위가 명확히 정의되지 않음
- **영향**: 템플릿 룰 무시, 예측 불가능한 결과

### 🔧 변경 내용
1. **우선순위 계층 정의**:
   ```
   1순위: CLAUDE.md 고정 룰 (기술 스택, 아키텍처 등)
   2순위: PRD.md 도메인 특화 내용
   3순위: AI 자율 판단
   ```

2. **충돌 해결 규칙 명시**:
   - 고정 룰은 절대 변경 불가
   - PRD.md는 비즈니스 로직에만 영향
   - 애매한 경우 보수적 판단

### 📁 영향 파일
- `CLAUDE.md` - 우선순위 섹션 신규 추가

### ✅ 기대 효과
- 일관된 AI 판단 보장
- 템플릿 룰 준수율 향상
- 예측 가능한 결과 생성

---

## [LOG-003] 뷰 이름 표준화 및 일관성 규칙 추가

**날짜**: 2025-11-16  
**분류**: Task_template.md 관련  
**우선순위**: 높음

### 🚨 문제 상황
- **현상**: Task.md에서 정의한 뷰명과 실제 구현된 SwiftUI 뷰명 불일치로 인한 컴파일 에러
- **원인**: Task 작성 시 SwiftUI에서 실현 불가능한 뷰명 사용 (PermissionView, HomeView, DataContainer 등)
- **영향**: 2단계 이후 "Cannot find 'ViewName' in scope" 에러 다발 발생

### 🔧 변경 내용
1. **Task_template.md 수정**:
   - SwiftUI 표준 뷰명 규칙 가이드라인 추가
   - 실현 불가능한 뷰명 제거 및 표준명으로 대체
   - 네이밍 컨벤션 체크리스트 포함

2. **Task_make.md 보완**:
   - 뷰명 검증 단계 추가: "SwiftUI에서 실제 구현 가능한 뷰명인가?"
   - Task 작성 시 뷰명 일관성 검증 프로세스 포함

3. **CommonIssues_template.md 신규 섹션**:
   - "뷰 이름 불일치 문제 예방" 섹션 추가
   - 표준 뷰명 규칙 및 네이밍 체크리스트 제공

### 📁 영향 파일
- `Task_template.md` - 표준 뷰명 가이드라인 추가
- `Task_make.md` - 뷰명 검증 프로세스 추가
- `CommonIssues_template.md` - 예방 규칙 섹션 추가

### ✅ 기대 효과
- 2단계 이후 뷰 관련 컴파일 에러 80% 이상 감소
- Task 작성 품질 향상 및 실현 가능성 사전 검증
- 개발자별 뷰명 일관성 확보
- 디버깅 시간 단축

### 🧪 테스트 방법
1. 새로운 앱 개발 시 표준 뷰명 규칙 적용 확인
2. Task.md 생성 시 실현 불가능한 뷰명 사용 여부 검증
3. 컴파일 에러 발생률 모니터링 (이전 대비 감소 확인)

### 📋 표준 뷰명 규칙
```
✅ 올바른 뷰명:
- ContentView (메인 진입점)
- MainTabView (탭 컨테이너)
- [Entity]ListView (예: HabitListView)
- Add[Entity]View (예: AddHabitView)
- Edit[Entity]View (예: EditHabitView)
- SettingsView (설정 화면)

❌ 지양할 뷰명:
- PermissionView (권한은 시스템 처리)
- HomeView (ContentView 사용)
- DataContainer (PersistenceController 사용)
- HistoryView ([Entity]ListView 사용)
```

---

## [LOG-005] Swift 6 동시성 호환성 문제 예방 규칙 추가

**날짜**: 2025-11-16  
**분류**: Task_template.md, CommonIssues_template.md 관련  
**우선순위**: 높음

### 🚨 문제 상황
- **현상**: StepAnalysisApp 프로젝트에서 Swift 6 동시성 관련 컴파일 에러 다수 발생
- **원인**: Swift 6 언어 모드 도입으로 MainActor 격리 및 Sendable 프로토콜 요구사항 강화
- **영향**: 개발 시간 지연, 예기치 못한 컴파일 에러, 동시성 안전성 문제

### 🔧 변경 내용
1. **Task_template.md 개선**:
   - "Swift 6 동시성 호환성 체크리스트" 섹션 신규 추가
   - 필수 Import 구문 확인 가이드라인
   - Timer/NotificationCenter 클로저 동시성 규칙
   - CoreMotion 에러 처리 표준화 패턴
   - 코드 품질 검증 체크리스트

2. **CommonIssues_template.md 보강**:
   - "Swift 6 동시성 호환성 문제" 섹션 추가
   - 5가지 주요 에러 패턴별 해결 방안 제시
   - 올바른/잘못된 코드 예시 포함
   - 트러블슈팅 체크리스트에 Swift 6 관련 항목 추가
   - 예방 체크리스트에 동시성 검증 항목 포함

### 📁 영향 파일
- `Task_template.md` - Swift 6 동시성 체크리스트 추가
- `CommonIssues_template.md` - 동시성 문제 예방 섹션 추가

### ✅ 기대 효과
- Swift 6 관련 컴파일 에러 90% 이상 예방
- 동시성 코드 작성 시 표준 패턴 준수
- MainActor/Sendable 관련 문제 사전 차단
- 코드 리뷰 시 동시성 안전성 검증 체계화

### 🧪 검증 방법
1. 새 프로젝트 생성 시 Swift 6 체크리스트 적용 확인
2. Timer/NotificationCenter 사용 시 표준 패턴 준수 여부 검증
3. CoreMotion 사용 프로젝트에서 에러 처리 패턴 적용 확인
4. 컴파일 에러 발생률 모니터링 (이전 대비 감소 확인)

### 📋 해결한 주요 에러 패턴
```
1. UIApplication scope 에러 → import UIKit 가이드라인
2. Timer 클로저 동시성 에러 → Task { @MainActor in } 패턴
3. NotificationCenter Sendable 에러 → MainActor Task 래핑
4. CMError 캐스팅 에러 → NSError + CMErrorCode 패턴
5. 미사용 변수 경고 → _ 사용법 표준화
```

---

## [LOG-006] 데이터 스택 선택 충돌 문제 해결

**날짜**: 2025-11-16  
**분류**: Task_template.md, CommonIssues_template.md 관련  
**우선순위**: 높음

### 🚨 문제 상황
- **현상**: PRD.md에서 "SwiftData" 명시되어도 AI가 Task.md 생성 시 CLAUDE.md "Core Data(필수)" 룰을 무시
- **원인**: AI 판단 우선순위가 불명확하여 PRD.md 내용을 우선시하는 경향
- **영향**: Task.md에서 SwiftData 선택 시 MainActor 관련 컴파일 에러 및 템플릿 룰 무시

### 🔧 변경 내용
1. **Task_template.md 강화**:
   - "데이터 스택 선택 원칙" 섹션 신규 추가
   - CLAUDE.md 룰 > PRD.md > AI 자율판단 우선순위 명시
   - Task 작성 시 Core Data 강제 적용 체크리스트
   - SwiftData 관련 구문 사용 금지 가이드라인

2. **CommonIssues_template.md 보강**:
   - "데이터 스택 선택 충돌" 섹션 추가
   - Task.md 생성 시 CLAUDE.md 룰 우선 적용 원칙
   - PRD.md SwiftData 언급시에도 Core Data 강제 적용 가이드
   - AI 판단 우선순위 체계 재확인

### 📁 영향 파일
- `Task_template.md` - 데이터 스택 선택 원칙 추가
- `CommonIssues_template.md` - 충돌 해결 섹션 추가

### ✅ 기대 효과
- 데이터 스택 충돌 문제 100% 해결
- CLAUDE.md 룰 우선순위 명확화
- SwiftData 관련 에러 원천 차단
- Task.md 생성 시 일관된 Core Data 적용
- 개발자 혼란 최소화

### 🧪 검증 방법
1. PRD.md에서 SwiftData 언급된 프로젝트의 Task.md 생성 확인
2. Task.md에서 Core Data 명시 및 SwiftData 구문 부재 확인
3. SwiftData MainActor 에러 발생률 모니터링 (0% 목표)
4. AI 판단 시 CLAUDE.md 룰 우선 적용 여부 검증

### 📋 해결한 주요 문제점
```
1. AI 판단 우선순위 불명확 → CLAUDE.md 룰 > PRD.md 체계 확립
2. Task.md 생성 시 데이터 스택 혼란 → Core Data 강제 적용 원칙
3. SwiftData MainActor 에러 → PRD.md 언급과 무관하게 Core Data 적용
4. AI 판단 불일치 → 명확한 가이드라인으로 예측 가능한 결과
```

---

## [LOG-004] 폴더 구조 자동 생성 시스템 구축

**날짜**: 2025-11-16  
**분류**: Task_template.md 관련  
**우선순위**: 중간

### 🚨 문제 상황
- **현상**: 0단계 프로젝트 세팅 시 사용자에게 수동으로 MVVM + Clean Architecture 폴더 구조를 만들도록 안내
- **원인**: AI 자동화가 아닌 사용자 의존적 프로세스 설계
- **영향**: 개발 시작 지연, 폴더 구조 불일치, 수동 작업으로 인한 실수 가능성

### 🔧 변경 내용
1. **Task_template.md 수정**:
   - 사용자 가이드 제거: "프로젝트 생성 완료를 기다린다" 삭제
   - AI 자동 생성 로직 추가: "폴더 구조 자동 생성 및 기본 파일 이동"
   - 표준 폴더 구조 명시: Models, ViewModels, Views, Services, Utilities, Resources

2. **CLAUDE.md 보완**:
   - 0단계 자동화 규칙 추가
   - 폴더 생성 및 파일 이동 프로세스 정의
   - 빌드 성공 확인 절차 포함

3. **CommonIssues_template.md 신규 섹션**:
   - "폴더 구조 자동 생성 문제" 예방 가이드
   - Xcode 프로젝트 참조 에러 해결 방법

### 📁 영향 파일
- `Task_template.md` - 사용자 대기 프로세스 → AI 자동 생성으로 변경
- `CLAUDE.md` - 0단계 자동화 규칙 추가
- `CommonIssues_template.md` - 폴더 구조 관련 이슈 예방

### ✅ 기대 효과
- 개발 시작 시간 50% 단축 (폴더 생성 자동화)
- 폴더 구조 일관성 100% 보장 (표준 패턴 강제 적용)
- 사용자 개입 최소화 (수동 작업 제거)
- 실수로 인한 구조 오류 완전 제거

### 🧪 테스트 방법
1. 새로운 앱 개발 시 0단계에서 자동 폴더 생성 확인
2. 생성된 폴더 구조가 MVVM + Clean Architecture 표준과 일치하는지 검증
3. 기본 파일들이 적절한 위치로 자동 이동되는지 확인
4. 빌드 성공 여부 및 에러 발생률 모니터링

### 📋 표준 폴더 구조
```
[ProjectName]/
├── App/
│   └── [ProjectName]App.swift
├── Models/
│   └── (Core Data/SwiftData 모델)
├── ViewModels/
│   └── (MVVM 뷰모델)
├── Views/
│   ├── ContentView.swift
│   └── (기타 SwiftUI 뷰)
├── Services/
│   └── (비즈니스 로직 서비스)
├── Utilities/
│   └── (헬퍼 클래스, 익스텐션)
└── Resources/
    └── (이미지, 폰트 등)
```

---

## [LOG-007] 개발 워크플로우 순서 강제 및 Core Data 룰 강화

**날짜**: 2025-11-17  
**분류**: CLAUDE.md, CommonIssues_template.md 관련  
**우선순위**: 높음

### 🚨 문제 상황
- **현상**: AI가 "개발 진행해"라는 요청에 Task.md/Task.json 생성 없이 바로 개발 시작
- **세부 문제**:
  1. Xcode 프로젝트 파일(.xcodeproj)을 AI가 직접 생성하려 함
  2. SwiftData 사용 (CLAUDE.md Core Data 필수 룰 무시)
  3. 체계적인 개발 순서 완전 무시
- **영향**: 사용자 혼란, 템플릿 룰 무력화, 예측 불가능한 워크플로우

### 🔧 변경 내용
1. **CLAUDE.md 0단계 자동화 규칙 강화**:
   - "절대 금지 사항" 섹션 추가: Xcode 프로젝트 직접 생성 금지
   - 프로젝트 존재 확인 → 없으면 개발 중단하고 사용자 안내
   - Task.md/Task.json 생성 확인 → 없으면 개발 중단

2. **CLAUDE.md 기술 스택 룰 강화**:
   - "절대 금지 기술 스택" 섹션 추가
   - SwiftData 관련 모든 구문 명시적 금지 (import SwiftData, @Model, @Query, ModelContainer, ModelContext)
   - Core Data 강제 적용 규칙 강화

3. **CLAUDE.md 개발 참조 문서 섹션 강화**:
   - "개발 전 필수 단계" 추가
   - Task 문서 생성을 개발의 전제 조건으로 명시
   - Task 문서 없으면 개발 중단 규칙 추가

4. **CommonIssues_template.md 신규 섹션 추가**:
   - "0단계 건너뛰기 문제" 섹션: 올바른 개발 순서 가이드
   - "Core Data vs SwiftData 강제 적용 문제" 섹션: 기술 스택 룰 강화

### 📁 영향 파일
- `CLAUDE.md` - 3개 섹션 강화 (0단계, 기술 스택, 참조 문서)
- `CommonIssues_template.md` - 2개 신규 섹션 추가

### ✅ 기대 효과
- 개발 워크플로우 순서 100% 준수
- SwiftData 사용 완전 차단 (Core Data 강제 적용)
- Task 문서 생성 없는 개발 시작 차단
- 사용자에게 일관된 경험 제공
- AI 판단의 예측 가능성 확보

### 🧪 검증 방법
1. "개발 진행해" 요청 시 Task.md 생성부터 시작하는지 확인
2. 프로젝트 파일 없을 때 개발 중단하고 안내하는지 확인
3. SwiftData 관련 코드 일절 생성하지 않는지 확인
4. Core Data 기반 코드만 생성하는지 확인

### 📋 해결한 주요 문제점
```
1. 개발 순서 무시 → Task 문서 생성 강제로 순서 준수
2. 프로젝트 파일 AI 생성 → 사용자 생성 후 진행하도록 변경
3. SwiftData 사용 → Core Data 강제 적용으로 차단
4. 템플릿 룰 무시 → 강력한 금지 규칙으로 강제 준수
```

---

## 🚨 필수 프로세스: 템플릿 변경 시 반드시 따라야 할 단계

> **중요**: 모든 템플릿 변경은 이 프로세스를 **의무적으로** 따라야 합니다. 예외 없음.

### Step 1: 문제 발견 및 분석 (필수)
- [ ] **구체적인 문제 상황 문서화** - 에러 메시지, 발생 빈도, 영향도 포함
- [ ] **영향 범위 분석** - 어떤 파일들이 영향받는지 명확히 파악
- [ ] **우선순위 결정** - 높음(즉시 수정)/중간(계획 수정)/낮음(추후 수정)
- [ ] **기존 LOG와 중복 확인** - 이미 해결된 문제인지 검토

### Step 2: LOG 번호 할당 및 계획 수립 (필수)
- [ ] **LOG-XXX 형식으로 번호 할당** - 분류별 번호 체계 준수
- [ ] **add.md에 새 LOG 섹션 생성** - 템플릿 양식 사용
- [ ] **변경 계획 상세 작성** - 무엇을, 왜, 어떻게 변경할지 명시
- [ ] **기대 효과 및 검증 방법 정의**

### Step 3: 템플릿 파일 수정 (필수)
- [ ] **관련 파일에 <!-- LOG-XXX --> 주석 추가** - 모든 변경 지점 표시
- [ ] **실제 내용 변경** - 계획된 내용 정확히 반영
- [ ] **변경 이유 인라인 주석 추가** - 왜 이렇게 변경했는지 명시
- [ ] **영향받는 모든 파일 동시 업데이트**

### Step 4: 검증 및 문서화 (필수)
- [ ] **변경 사항 테스트** - 예상대로 작동하는지 검증
- [ ] **기존 기능 영향도 확인** - 다른 부분에 문제 없는지 점검  
- [ ] **add.md 통계 업데이트** - 변경 건수 및 분류별 현황 갱신
- [ ] **후속 모니터링 계획 수립**

### Step 5: 완료 및 공유 (필수)
- [ ] **모든 관련 파일 동기화 확인**
- [ ] **변경 로그 완성도 검토** - 누락된 내용 없는지 재확인
- [ ] **팀 공유 및 피드백 수집**

## 📋 LOG 번호 체계 (엄격 준수)

### 분류별 번호 할당
```
LOG-001~099: CLAUDE.md 관련
LOG-100~199: Task_template.md 관련  
LOG-200~299: Task_json_template.md 관련
LOG-300~399: Task_make.md 관련
LOG-400~499: CommonIssues_template.md 관련
LOG-500~599: 통합 템플릿 시스템 관련
LOG-900~999: 긴급/핫픽스 관련
```

### 번호 할당 규칙
- **순차적 할당**: 각 분류 내에서 순서대로 할당
- **예약 불가**: 한 번 사용된 번호는 재사용 금지
- **건너뛰기 금지**: 중간 번호를 임의로 건너뛸 수 없음
- **분류 준수**: 내용에 맞는 분류에만 할당

## ⚠️ 위반 시 조치사항

### 프로세스 미준수 시
1. **즉시 작업 중단** - 모든 변경사항 롤백
2. **재작업 요구** - 올바른 프로세스로 다시 진행
3. **문서화 강화** - 추가 검토 단계 적용

### 품질 기준
- **완성도 90% 이상**: 모든 체크리스트 항목 완료
- **일관성 100%**: 기존 LOG 패턴과 동일한 형식
- **추적 가능성**: 변경 이유와 과정이 명확히 기록

---

## 📋 기존 변경 관리 프로세스 (참고용)

### 1. 변경 제안 단계
- [ ] 문제 상황 명확히 정의
- [ ] 영향 범위 분석
- [ ] 해결 방안 설계

### 2. 로그 생성 단계  
- [ ] add.md에 LOG-XXX 형식으로 기록
- [ ] 날짜, 분류, 우선순위 명시
- [ ] 문제→변경→효과 구조로 작성

### 3. 템플릿 수정 단계
- [ ] 관련 파일에 주석으로 LOG-XXX 표기
- [ ] 실제 내용 변경
- [ ] 변경 이유 인라인 주석 추가

### 4. 검증 단계
- [ ] 변경 사항 테스트
- [ ] 기존 기능 영향도 확인  
- [ ] 문서 업데이트

### 5. 배포 단계
- [ ] 팀 공유
- [ ] 관련 문서 동기화
- [ ] 후속 모니터링

---

## 📊 변경 통계

### 전체 현황
- **총 변경 건수**: 7건
- **CLAUDE.md**: 4건 (LOG-001, LOG-002, LOG-004, LOG-007)
- **Task_template.md**: 5건 (LOG-001, LOG-003, LOG-004, LOG-005, LOG-006)
- **Task_make.md**: 1건 (LOG-003)
- **CommonIssues_template.md**: 6건 (LOG-003, LOG-004, LOG-005, LOG-006, LOG-007)
- **템플릿 시스템**: 1건 (LOG-006 - 변경 관리 프로세스 의무화)
- **마지막 업데이트**: 2025-11-17

### 분류별 현황
| 분류 | 건수 | 최근 변경 |
|------|------|-----------|
| CLAUDE.md | 4 | LOG-007 |
| Task_template.md | 5 | LOG-006 |
| Task_json_template.md | 0 | - |
| Task_make.md | 1 | LOG-003 |
| CommonIssues_template.md | 6 | LOG-007 |
| 통합/시스템 | 1 | LOG-006 |

### 주요 개선 영역별 현황
| 영역 | LOG 건수 | 효과 |
|------|-----------|------|
| 기술 스택 일관성 | 4건 | Core Data 강제 적용, 데이터 스택 충돌 해결, SwiftData 완전 차단 |
| 동시성 안전성 | 1건 | Swift 6 호환성 확보 |
| 코드 품질 | 2건 | 뷰명 표준화, 폴더 구조 자동화 |
| 프로세스 개선 | 2건 | 변경 관리 체계화, 개발 워크플로우 순서 강제 |

---

## 🔄 향후 변경 예정 사항

### 계획된 개선
- [ ] **LOG-100**: Task_template.md 변수화 개선
- [ ] **LOG-200**: Task_json_template.md UX Writing 강화
- [ ] **LOG-900**: 에이전틱 AI 통합 대응

### 모니터링 필요 영역
- Core Data 강제 적용 효과성
- AI 우선순위 준수율
- 새로운 충돌 상황 발생

---

*이 로그는 템플릿 변경 시마다 실시간 업데이트됩니다.*