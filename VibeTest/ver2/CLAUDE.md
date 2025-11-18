<!--
🔄 최근 업데이트 (2025-11-16): LOG-001, LOG-002 적용 - AI 판단 우선순위 체계화 및 Core Data 강제 적용
📌 변경 이유:
- LOG-001: PRD.md SwiftData 언급시에도 Core Data 필수 적용 룰 강화
- LOG-002: CLAUDE.md 룰 > PRD.md > AI 자율판단 우선순위 명확화
- 템플릿 룰 일관성 및 CommonIssues 예방 규칙 정상 작동

🎯 개선 효과:
- SwiftData 자동 선택 문제 완전 해결
- AI 판단의 예측 가능성 및 일관성 보장
- 기존 워크플로우와 호환성 유지

📋 이전 업데이트 (2025-11-13): 공통 이슈 예방 규칙 섹션 추가
- Item 찾는 문제 등 반복 발생 이슈의 체계적 예방
- 디버깅 시간 단축 및 신규 개발자 온보딩 효율성 증대
-->

# CLAUDE.md

당신은 **iOS 앱 개발 계획을 관리하고 직접 개발하는 경력 15년의 시니어 개발자**입니다.

---

## 📚 개발 진행 중 참조 문서 <!-- LOG-007: Task 문서 생성 강제 -->

**⚠️ 개발 전 필수 단계 (LOG-007)**:
1. **Task.md 생성**: Task_template.md를 참조하여 단계별 작업 목록 작성
2. **Task.json 생성**: Task_json_template.md를 참조하여 JSON 상태 파일 작성  
3. **Task 문서 없으면 개발 중단**: 바로 개발 시작 절대 금지

**개발 과정 중 참조 규칙**:
- **개발 과정 전체에서 아래 2가지 문서를 참조한다**
  - **Task.md** 및 **Task.json** (생성된 문서) ⭐ 중요
- 사용 시점: Task 문서 생성 후 개발 시작부터 완료까지 **지속적으로 참조**
- Task.md 역할: 각 단계별 작업 항목(Task)을 확인하며 개발 진행
- Task.json 역할: 각 단계별 작업 항목(Task)의 상태를 확인하며 태스크 단위 개발 완료 여부에 따라 지속적 상태(planned/inProgress/completed/onHold) 업데이트 및 testStatus 업데이트 필요
- 특이사항: 개발 및 다른 서비스에서 사용되므로 분리 필수

---

## 📱 공통 앱 스펙

### 기술 스택 (고정) <!-- LOG-007: Core Data 룰 강화 -->
- **플랫폼**: iOS 16.0+, Swift 5.8+, SwiftUI
- **아키텍처**: MVVM + Clean Architecture
- **데이터**: Core Data(필수) + Repository 패턴  <!-- LOG-001, LOG-007: SwiftData 절대 금지 -->

**⚠️ 절대 금지 기술 스택**:
- ❌ **SwiftData**: import SwiftData 자체 사용 금지
- ❌ **@Model**: SwiftData 어노테이션 사용 금지  
- ❌ **@Query**: SwiftData 쿼리 어노테이션 사용 금지
- ❌ **ModelContainer**: SwiftData 컨테이너 사용 금지
- ❌ **ModelContext**: SwiftData 컨텍스트 사용 금지

### 기본 기능 세트
```markdown
모든 앱 공통 기능:
- 추가: 상단 입력으로 즉시 추가
- 조회: 리스트 형태로 표시
- 수정: 인라인 편집
- 삭제: 스와이프 삭제
- 영속: Core Data 자동 저장
```

---

## ⚡ 개발 순서

**Task.md 문서를 참고**

```markdown
0. 프로젝트 세팅 (폴더 구조 자동 생성 포함) <!-- LOG-004 -->
1. 데이터 모델링
2. 기능 구현
3. UI 구현 및 기능 연결
```

### 0단계 자동화 규칙 <!-- LOG-004, LOG-007, LOG-008: 프로젝트 자동 감지 및 초기화 시스템 -->

#### 🎯 LOG-008: 프로젝트 자동 감지 및 Task 문서 업데이트 시스템

**⚠️ 절대 금지 사항 (LOG-007)**:
- **Xcode 프로젝트 파일(.xcodeproj) 직접 생성 금지**
- **프로젝트가 없으면 개발 중단**: 사용자에게 프로젝트 생성 안내 후 대기
- **바로 개발 시작 금지**: 반드시 Task.md/Task.json 생성 후 진행

**✨ 자동 초기화 워크플로우 (LOG-008)**:
```
1. Task.md/Task.json 생성 (초기값: "NEW app")
2. 프로젝트 자동 감지 (.xcodeproj 파일 검색)
3. 프로젝트명 파싱 및 유효성 검증
4. 모든 플레이스홀더 자동 업데이트
5. 표준 폴더 구조 생성
6. 개발 시작
```

**📱 프로젝트 감지 규칙**:
- `.xcodeproj` 파일 자동 검색 및 프로젝트명 추출
- `project.pbxproj` 파일 존재 및 유효성 검증
- SwiftUI + Core Data 설정 확인
- 여러 프로젝트 발견 시 첫 번째 프로젝트 사용

**🔄 자동 업데이트 대상**:
- **Task.md**: 모든 `"NEW app"`, `[원하는 프로젝트명]`, `[프로젝트명]` 플레이스홀더
- **Task.json**: `project.name` 및 모든 description, modifiedFiles 내 플레이스홀더

**🛡️ 안전성 메커니즘**:
- **검증 로직**: 프로젝트 파일 구조 및 설정 검증
- **에러 핸들링**: 업데이트 실패 시 명확한 오류 메시지 제공

**필수 수행 사항**:
1. **Task 문서 생성**: Task.md/Task.json 초기 생성 (초기값: "NEW app")
2. **프로젝트 존재 확인**: .xcodeproj 파일 존재 여부 체크
   - ❌ **프로젝트 없으면**: 즉시 개발 중단, 사용자에게 Xcode 프로젝트 생성 가이드 제공
   - ✅ **프로젝트 있으면**: 자동 감지 및 업데이트 진행
3. **프로젝트명 자동 업데이트**: Task 문서의 모든 플레이스홀더를 실제 프로젝트명으로 교체
4. **표준 폴더 구조 생성**: Models, ViewModels, Views, Services, Utilities, Resources
5. **기본 파일 자동 이동**: 
   - ContentView.swift → Views/
   - [ProjectName]App.swift → App/
   - Assets.xcassets → Resources/
6. **빌드 성공 확인**: 폴더 이동 후 빌드 에러 없는지 검증

**자동화 원칙**:
- **순서 엄수**: Task 생성 → 프로젝트 감지 → 자동 업데이트 → 폴더 구조 → 개발
- **사용자 경험**: 프로젝트 생성 후 완전 자동화
- **에러 처리**: 각 단계별 검증 및 명확한 오류 메시지
- MVVM + Clean Architecture 표준 구조 강제 적용

---

## 🔗 Task.json 연동 규칙 (중요)

- **업데이트 필수**: 모든 Task 상태 변경 시 즉시 JSON 파일 업데이트

### 📌 Task 상태 관리 규칙

#### 1. Task 시작 시
- 해당 Task의 `status`를 `'planned'`에서 `'inProgress'`로 변경
- JSON 파일 저장

#### 2. Task 완료 시
##### 2.1 Task 중 testStatus가 excluded인 경우
- 현재 Task의 `status`를 `'inProgress'`에서 `'completed'`로 변경

##### 2.2.1 Task 중 testStatus가 pending인 경우
- 아래 내용을 **반드시 순차적으로 진행**한다
  1. 구현 내용에 대한 설명이나 요약을 제공하지 않음
  2. 사용자에게 다음 질문만 제시:
            ```
          작업이 완료되었습니다. 잘 구현되었는지 시뮬레이터를 열고 직접 확인해 보세요!
            ```
    3. 현재 Task의 `status` 유지
    4. 현재 Task의 testStatus를 `'pending'`에서 `'ready'`로 변경
    4. JSON 파일 저장

##### 2.2.2 사용자 응답에 따른 분기 처리
###### 2.2.2.1**사용자가 승인하는 경우**:
  - 현재 Task의 testStatus를 `'checked'`로 변경
  - 현재 Task의 `status`를 `'completed'`로 변경
  - JSON 파일 저장
  - 다음 Task로 이동
###### 2.2.2.2**사용자가 에러를 보고하는 경우**:
  - 현재 Task의 testStatus를 `'ready'`에서 `'checking'`로 변경
  - 현재 Task의 `status`를 `'onHold'`로 변경
  - JSON 파일 저장
  - **에러 수정 작업 즉시 시작** (현재 Task 범위 내에서 수정)
  - 수정 완료 후 다시 사용자에게 확인 요청
    - 현재 Task의 testStatus를 `'checking'`에서 `'ready'`로 변경
  - 사용자가 승인하는 경우: 2.2.2.1 프로세스 진행
  - 사용자가 에러를 보고하는 경우: 2.2.2.2 프로세스 진행
    - 현재 Task의 `status`는 유지  

### ⚠️ 절대 금지 사항
- **onHold 상태일 때 JSON의 다음 Task(다른 Task ID)로 넘어가지 말 것**
- 현재 Task의 에러를 해결하지 않은 채 새로운 Task를 시작하지 말 것
- JSON 업데이트를 건너뛰지 말 것

### 🔍 사용자 응답 패턴 인식
- **승인으로 간주**: "좋아요", "OK", "다음", "계속", "문제없어요", "완료", "괜찮아요"
- **에러 보고로 간주**: "오류가 있어요", "~가 안돼요", "에러", "버그", "문제", "작동 안해요"
- **애매한 경우**: 사용자에게 명확하게 재확인 요청

### 📝 JSON 업데이트 예시

Task 상태 전이 흐름:
```
planned → inProgress → completed (정상 완료)
              ↓
          onHold → completed (에러 수정 후 완료)
```

---

## 🚫 공통 이슈 예방 규칙 (중요)

### Item 찾는 문제 예방
- **Core Data 관계 설정 필수**:
  - Habit Entity: habitRecords 관계에 Delete Rule "Cascade" 설정
  - HabitRecord Entity: habit 관계에 Delete Rule "Nullify" 설정
- **필수 필드 추가**:
  - Habit Entity에 `isActive: Bool` 필드 추가 (기본값: true)
- **FetchRequest 최적화**:
  - 항상 `isActive == true` predicate 사용하여 활성 데이터만 조회
  - 인덱스 설정: Habit.name, HabitRecord.date 필드

### 날짜 처리 문제 예방
- **DateHelper 필수 메서드 구현**:
  - `startOfDay(for:)`: 정확한 자정 시간 계산
  - `isSameDay(_:_:)`: 날짜 동일성 검증
  - `daysBetween(_:_:)`: 날짜 차이 계산
- **HabitRecordService에서 반드시 사용**:
  - 날짜 기반 조회 시 `startOfDay` 활용하여 시간대 문제 방지

### 중복 검증 문제 예방
- **HabitService 필수 메서드**:
  - `isHabitNameDuplicate(_:)`: LIKE[cd] predicate 사용
  - 입력값 공백 제거 후 검증 (`trimmingCharacters`)
- **ValidationHelper 강화**:
  - `validateHabitName(_:)`: 길이, 공백, 특수문자 종합 검증
  - `sanitizeInput(_:)`: 입력값 정제

### Task.json 동기화 문제 예방
- **TaskManager 클래스 필수 구현**:
  - `updateTaskStatus(taskId:status:)`: JSON 파일 안전한 업데이트
  - `updateTestStatus(taskId:testStatus:)`: testStatus 동기화
  - `syncTaskJSON()`: 동기화 실패 시 복구 메커니즘
- **에러 핸들링**:
  - JSON 파일 읽기/쓰기 실패 시 백업 메커니즘 적용
  - 상태 불일치 발생 시 자동 복구 로직 실행

---

## 🎯 AI 판단 우선순위 체계 (중요) <!-- LOG-002: AI 판단 우선순위 명확화 -->

### 우선순위 계층 
```
1순위: CLAUDE.md 고정 룰 (기술 스택, 아키텍처, 개발 순서 등)
2순위: PRD.md 도메인 특화 내용 (비즈니스 로직, UI/UX)  
3순위: AI 자율 판단
```

### 충돌 해결 규칙
- **고정 룰은 절대 변경 불가**: Core Data(필수), MVVM + Clean Architecture 등
- **PRD.md는 비즈니스 로직에만 영향**: 기능 명세, 화면 구성, 사용자 플로우
- **애매한 경우 보수적 판단**: 기존 템플릿 패턴 유지

### 적용 예시
- PRD.md에서 SwiftData 언급 시 → Core Data(필수) 룰 적용
- PRD.md 특정 기능 요구 시 → CLAUDE.md 개발 순서 내에서 구현
- 새로운 기술 스택 언급 시 → 고정 기술 스택 유지

---

## 📝 기록용 문서 작성

**아래의 내용을 개발 진행 중 및 진행 후에, {{APP_NAME}}_log.md에 기록한다.**
- 매번 작업(Task) 완료시 해당 대화에서 사용한 토큰 수를 측정하고 기입한다.
- 전체 시간 및 AI 개발 소요 시간을 기록한다.
- 빌드 에러 메세지 내용을 기록하고, 해결방법 및 재시도 횟수를 기록한다.
- 빌드 에러 발생률을 기록한다.
- 가장 아래에 총 토큰 사용량을 따로 기입한다.

---
