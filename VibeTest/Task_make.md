<!-- LOG-003: 뷰 이름 표준화 및 일관성 규칙 - 뷰명 검증 프로세스 추가 -->

# Task_make.md

Task.md 작성 가이드입니다. PRD.md와 RQ.md를 분석하여 실행 가능한 작업 목록(Task.md)을 생성하는 방법을 설명합니다.

---

## 🎯 Task.md의 목적

- **개발자용 작업 지침서**: "무엇을, 어떻게, 어떤 순서로" 만들 것인가
- **단계별 체크리스트**: 각 작업을 완료하며 하나씩 체크
- **진행 상황 추적**: Task.json과 연동하여 실시간 진행률 관리

---

## 📋 변환 프로세스

### 1단계: RQ 및 PRD 분석

#### 1.1 RQ.md 분석
```markdown
추출 항목:
- 핵심 기능 목록
- 각 기능의 요구사항 (FR-XXX)
- 각 요구사항의 수락 기준 (AC-XXX-X)
- 사용자 플로우
- UI/UX 요구사항
- 우선순위
```

**예시:**
```markdown
RQ.md에서:
FR-001: 사용자는 책을 등록할 수 있다
  - AC-001-1: 제목, 저자는 필수 입력
  - AC-001-2: ISBN은 선택 입력
  - AC-001-3: 입력 후 즉시 리스트에 표시

→ 추출:
  - 기능: 책 등록
  - 필수 데이터: title, author
  - 선택 데이터: isbn
  - UI: 입력 폼 + 리스트
```

#### 1.2 PRD.md 분석
```markdown
추출 항목:
- 핵심 기능 목록 (Core Features)
- 유저 플로우 (User Flow)
- 필요한 UI 컴포넌트
- 상태 관리 요구사항
- 데이터 모델
- 엣지 케이스 및 에러 처리
```

**예시:**
```markdown
PRD.md에서:
핵심 기능:
- Feature 1: 실시간 영역 감지
- Feature 2: 원탭 자동 스캔·보정
- Feature 3: 즉시 저장·확인

유저 플로우:
1. 앱 진입 → 카메라 화면 표시
2. 문서 비추기 → 실시간 테두리 감지
3. 자동 촬영 → 평면화·보정
4. 저장 완료 → 결과 프리뷰

→ 추출:
  - View 필요: CameraView, ResultPreviewView
  - ViewModel 필요: DocumentScannerViewModel
  - Service 필요: VisionService (문서 감지), ImageProcessingService (보정)
  - State 필요: scanState (idle/detecting/ready/processing/completed)
  - 에러 처리: 문서 감지 실패, 보정 실패, 저장 권한 거부
  - UI 컴포넌트: 실시간 테두리 오버레이, 안내 메시지, 재촬영 버튼
```

---

### 2단계: 단계 계획

#### 2.1 개발 단계 구조화

**표준 구조:**
```markdown
0. 프로젝트 세팅
   - 프로젝트 생성
   - Core Data 모델 파일 생성

1. 데이터 모델링
   - Entity 정의
   - Repository 인터페이스
   - Core Data 모델

2. 기능 구현
   - Service 구현
   - ViewModel 구현
   - 비즈니스 로직

3. UI 구현 및 기능 연결
   - View 구현
   - 네비게이션 연결
   - 데이터 바인딩
```

#### 2.2 요구사항 매핑

각 단계가 어떤 요구사항을 구현하는지 미리 파악합니다.

**예시:**
```markdown
1단계 (데이터 모델링):
- FR-001, FR-002 → Book Entity
- FR-003 → Category Entity

2단계 (기능 구현):
- FR-001 → BookService.addBook()
- FR-002 → BookService.deleteBook()

3단계 (UI):
- FR-001 → AddBookView
- FR-002, FR-003 → BookListView
```

---

### 3단계: 작업 분해

#### 3.1 Task 작성 원칙

**형식:**
```markdown
- [Task 이름]
  - [세부 항목 1]
  - [세부 항목 2]
  - [세부 항목 3]
  
  - [일반 설명/화면 설명/기능 설명]
    - 상세 설명 1
    - 상세 설명 2
  - [수정 파일]
    - `파일명1.swift`
    - `파일명2.swift`
    
  - [요구사항 연결] ⭐ 중요
    - 구현 요구사항: FR-XXX
    - 수락 기준: AC-XXX-X, AC-XXX-X
```

**원칙:**
1. **구체적**: "구현한다" ❌ → "addBook() 메서드 구현" ✅
2. **실행 가능**: 개발자가 바로 코딩 시작 가능
3. **순서 지킴**: 의존성 순서대로 배치
4. **파일명 명시**: 어떤 파일을 수정하는지 명확히
5. **요구사항 연결**: 어떤 FR/AC를 구현하는지 명시 ⭐
6. **SwiftUI 뷰명 검증**: 실제 구현 가능한 뷰명인지 확인 <!-- LOG-003: 뷰명 실현 가능성 검증 -->

#### 3.2 세부 항목 작성

**좋은 예:**
```markdown
- Book Entity 정의
  - title: String (필수) - 책 제목
  - author: String (필수) - 저자명
  - isbn: String? (선택) - ISBN 번호
  - coverImage: Data? (선택) - 표지 이미지
  - createdAt: Date - 등록 일시
```

**나쁜 예:**
```markdown
- Book Entity 정의
  - 필요한 속성들 정의
  - 관계 설정
```

#### 3.3 수락 기준을 구현 방법에 반영

RQ.md의 수락 기준을 Task의 세부 항목으로 구체화합니다.

**예시:**
```markdown
RQ.md:
AC-001-1: 제목, 저자는 필수 입력

↓ Task.md 반영

- BookService 로직 구현
  - addBook() 메서드
    - title이 비어있으면 에러 반환 ← AC-001-1 반영
    - author가 비어있으면 에러 반환 ← AC-001-1 반영
    - 유효성 검증 통과 시 Repository에 저장
```

---

### 4단계: 검증 및 보완

> **중요:** Task.md 초안이 완성되면 반드시 아래 프로세스를 수행합니다.

#### 4.1 요구사항 커버리지 검증

**목적:**
RQ.md의 모든 요구사항과 수락 기준이 Task.md에 반영되었는지 확인합니다.

**절차:**

1. **RQ.md 전체 읽기**
   - 모든 기능 요구사항 목록화 (FR-XXX)
   - 각 요구사항의 수락 기준 확인 (AC-XXX-X)

2. **Task.md와 매핑**
   - 각 요구사항이 어느 태스크에서 구현되는지 확인
   - 매핑 결과 문서화 (요구사항 ID → Task ID)

3. **누락 확인**
   - 매핑되지 않은 요구사항이 있는가?
   - 있다면 해당 태스크 추가
   - 수락 기준이 구현 방법에 반영되었는가?

**매핑 예시:**

```markdown
RQ.md:
- FR-001: 사용자는 책을 등록할 수 있다
  - AC-001-1: 제목, 저자는 필수 입력
  - AC-001-2: ISBN은 선택 입력
  - AC-001-3: 표지 이미지는 선택 입력

Task.md 확인:
✅ Task 1.1 "Book Entity 정의" → FR-001 반영
   - title: String (필수) → AC-001-1 ✓
   - author: String (필수) → AC-001-1 ✓
   - isbn: String? (선택) → AC-001-2 ✓
   - coverImage: Data? (선택) → AC-001-3 ✓
   
✅ Task 2.1 "BookService 로직 구현" → FR-001 반영
   - 필수 필드 검증 → AC-001-1 ✓
   
✅ Task 3.3 "AddBookView 개발" → FR-001 반영
   - 입력 폼 구현 → AC-001-1, AC-001-2, AC-001-3 ✓
```

**체크리스트:**
- [ ] 모든 FR-XXX가 Task에 매핑됨
- [ ] 모든 AC-XXX-X가 구현 방법에 반영됨
- [ ] 매핑되지 않은 요구사항 없음

#### 4.2 뷰명 실현 가능성 검증 <!-- LOG-003: 뷰명 검증 단계 추가 -->

**목적:**
Task.md에서 정의한 모든 SwiftUI 뷰명이 실제로 구현 가능한지 확인합니다.

**절차:**

1. **뷰명 목록 추출**
   - Task.md에서 모든 View 관련 Task 확인
   - 각 Task에서 언급된 뷰명 목록화
   - 파일명과 클래스명 구분하여 정리

2. **표준 뷰명 규칙 대조**
   ```markdown
   ✅ 올바른 뷰명 (SwiftUI 표준):
   - ContentView (Xcode 기본 생성)
   - MainTabView (탭 컨테이너)
   - [Entity]ListView (예: BookListView)
   - Add[Entity]View (예: AddBookView)
   - Edit[Entity]View (예: EditBookView)
   - [Entity]DetailView (예: BookDetailView)
   - SettingsView (설정 화면)
   
   ❌ 지양할 뷰명 (컴파일 에러 원인):
   - PermissionView → 시스템 권한 요청 사용
   - HomeView → ContentView 사용
   - DataContainer → PersistenceController 사용
   - HistoryView → [Entity]ListView 사용
   - DashboardView → MainTabView 사용
   ```

3. **문제적 뷰명 수정**
   - 표준 규칙에 맞지 않는 뷰명 식별
   - 올바른 뷰명으로 변경
   - 해당 Task의 파일명도 함께 수정

**검증 체크리스트:**
- [ ] 모든 뷰명이 SwiftUI 표준 규칙 준수
- [ ] 실현 불가능한 뷰명 없음 (PermissionView, DataContainer 등)
- [ ] 파일명과 클래스명 일치성 확인
- [ ] Xcode 프로젝트 구조와 호환성 확인

#### 4.3 완료 체크리스트 <!-- LOG-003: 뷰명 검증 항목 추가 -->

Task.md 검증 및 보완이 완료되었는지 확인:

**커버리지 검증:**
- [ ] RQ.md의 모든 기능 요구사항이 Task.md에 매핑됨
- [ ] 모든 수락 기준이 구현 방법에 반영됨
- [ ] 매핑되지 않은 요구사항이 없음

**뷰명 검증:** <!-- LOG-003 -->
- [ ] 모든 뷰명이 SwiftUI 표준 규칙 준수
- [ ] 실현 불가능한 뷰명 제거됨
- [ ] 파일명과 클래스명 일치성 확인

**문서 품질:**
- [ ] 모든 Task가 구체적이고 실행 가능함
- [ ] 파일명이 명확히 명시됨
- [ ] 의존성 순서가 올바름

---

## 🎯 Task.md 작성 체크리스트

작성 전:
- [ ] RQ.md 전체 읽음
- [ ] PRD.md 전체 읽음
- [ ] 핵심 기능 목록 추출
- [ ] 요구사항 및 수락 기준 정리
- [ ] 데이터 구조 파악
- [ ] 필요한 컴포넌트 정리

작성 중:
- [ ] 0~3단계 구조 유지
- [ ] 각 Task가 구체적이고 실행 가능함
- [ ] 의존성 순서 준수
- [ ] 파일명 명시
- [ ] 요구사항 연결 (FR-XXX, AC-XXX-X)

작성 후:
- [ ] 요구사항 커버리지 검증 (4.1)
- [ ] 뷰명 실현 가능성 검증 (4.2) <!-- LOG-003 -->
- [ ] 완료 체크리스트 점검 (4.3)
- [ ] Task.json 생성 (Task_json_template.md 참조)

---

## 💡 팁

### 좋은 Task의 특징
- ✅ 1-2시간 안에 완료 가능한 크기
- ✅ 명확한 완료 기준
- ✅ 구체적인 파일명과 메서드명
- ✅ 의존성이 명확함
- ✅ 테스트 가능함

### 나쁜 Task의 특징
- ❌ "데이터베이스 구현" (너무 큼)
- ❌ "뷰 만들기" (불명확)
- ❌ "필요한 것들 추가" (모호함)
- ❌ 파일명 없음
- ❌ 순서가 뒤바뀜

### 자주하는 실수
1. **요구사항 누락**: RQ.md를 꼼꼼히 확인 안 함
2. **순서 오류**: Entity 없이 Service 먼저 만들려고 함
3. **너무 큰 Task**: 한 Task가 하루 이상 걸림

---

## 📚 참고 문서

작성 시 함께 참조:
- `Task_template.md` - Task.md 템플릿
- `Task_json_template.md` - Task.json 템플릿
- `RQ.md` - 기능 요구사항 및 수락 기준
- `PRD.md` - 전반적인 앱 요구사항 문서
- `CLAUDE.md` - AI가 Task를 실행할 때의 가이드

---
