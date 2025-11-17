# 테스트 플로우 가이드

> **목적**: 새 템플릿을 test 폴더에서 3개씩 그룹으로 복사하여 체계적으로 테스트하는 프로세스  
> **대상**: Sketch Notes 앱 기반 템플릿 검증  
> **방식**: 단계적 문서 복사 + 즉시 적용 + 검증  
> **작성일**: 2025-11-16

---

## 📁 복사 대상 문서 목록

### test 폴더 경로
```
/Users/yeogangsu/Desktop/wwai-prd_test/test/
├── Task 관련 문서(TRD 없는 버전)/
│   ├── CLAUDE.md
│   ├── Task_make.md  
│   ├── Task_template.md
│   └── Task_json_template.md
│
└── PRD.md + RQ/2. Task + json포함/4. Sketch Notes_docs 복사본/
    ├── PRD.md
    ├── RQ.md
    ├── Task.md (참조용)
    └── Task.json (참조용)
```

### VibeTest 폴더 목표 구조
```
/Users/yeogangsu/Desktop/wwai-prd_test/VibeTest/
├── [기존 파일들...]
├── NewTemplate/
│   ├── CLAUDE.md (새 버전)
│   ├── Task_make.md
│   ├── Task_template.md  
│   ├── Task_json_template.md
│   ├── PRD.md (Sketch Notes)
│   ├── RQ.md (Sketch Notes)
│   ├── Task.md (생성 예정)
│   └── Task.json (생성 예정)
└── Implementation_Plan.md
└── Test_Flow.md (현재 파일)
```

---

## 🔄 3단계 그룹별 진행 방식

### **Group 1: 기본 템플릿 시스템** (Day 1)
**목표**: 새로운 템플릿 구조와 룰 이해

#### 복사할 문서 (3개)
1. **CLAUDE.md** - 전체 개발 진행 룰과 워크플로우
2. **Task_make.md** - Task.md 작성 가이드  
3. **Task_template.md** - Task 구조 템플릿

#### 진행 방식
```
Step 1-1: 문서 복사 및 비교 분석
- test 폴더 → VibeTest/NewTemplate/ 복사
- 기존 VibeTest/CLAUDE.md와 차이점 분석
- 새 룰 이해 및 정리

Step 1-2: 핵심 변경사항 파악
- AI 자율 판단 원칙 이해
- RQ.md/PRD.md 기반 워크플로우 습득  
- 요구사항 연결 (FR-XXX, AC-XXX-X) 규칙 숙지

Step 1-3: 검증 및 피드백
- 새 룰이 명확히 이해되었는가?
- 기존 방식 대비 개선점 식별
- 다음 그룹 진행 준비
```

#### 완료 조건
- [ ] 3개 템플릿 문서 복사 완료
- [ ] 기존 vs 새 템플릿 차이점 정리  
- [ ] 새 룰 100% 이해 완료

---

### **Group 2: 요구사항 문서** (Day 1-2)  
**목표**: 실제 앱 요구사항을 바탕으로 새 프로세스 적용

#### 복사할 문서 (3개)
4. **PRD.md** (Sketch Notes) - 제품 요구사항 문서
5. **RQ.md** (Sketch Notes) - 기능 요구사항 및 수락 기준
6. **Task_json_template.md** - JSON 변환 룰

#### 진행 방식
```
Step 2-1: 요구사항 문서 분석
- Sketch Notes PRD.md 완전 분석
- RQ.md에서 FR-XXX, AC-XXX-X 식별
- 핵심 기능 및 사용자 플로우 파악

Step 2-2: Task.md 생성 실습  
- Task_make.md 프로세스 적용
- RQ.md → Task.md 변환 실행
- 요구사항 커버리지 검증 (4.1 프로세스)

Step 2-3: JSON 변환 룰 적용
- Task_json_template.md 규칙 숙지
- 카테고리별 description_ux 구조 이해
- UX Writing 변환 방법 습득
```

#### 완료 조건
- [ ] Sketch Notes 요구사항 완전 분석
- [ ] Task.md 초안 생성 완료
- [ ] FR-XXX 매핑 100% 완료

---

### **Group 3: 실제 문서 생성** (Day 2-3)
**목표**: 실제 Task.md, Task.json 생성 및 검증

#### 생성할 문서 (3개)
7. **Task.md** - 실제 Sketch Notes 개발 명세
8. **Task.json** - 대시보드용 JSON 파일
9. **검증 체크리스트** - 품질 확인 문서

#### 진행 방식
```
Step 3-1: Task.md 완성
- Task_make.md 프로세스 완전 적용
- 0-3단계 구조 완성
- 모든 요구사항 매핑 확인
- Core Data 스택 반영 (SwiftData → Core Data)

Step 3-2: Task.json 생성
- Task_json_template.md 규칙 적용
- 카테고리별 description_ux 완성
- testStatus 정확히 설정
- JSON 유효성 검증

Step 3-3: 품질 검증
- 요구사항 커버리지 100% 확인
- JSON 구조 및 문법 검증
- 누락 항목 점검
```

#### 완료 조건
- [ ] Task.md 완전 완성
- [ ] Task.json 유효성 검증 통과
- [ ] 요구사항 누락 0건 확인

---

## 📋 각 그룹별 세부 작업 가이드

### Group 1 세부 작업

#### CLAUDE.md 복사 및 분석
```bash
# 복사 명령어
cp "/Users/yeogangsu/Desktop/wwai-prd_test/test/Task 관련 문서(TRD 없는 버전)/CLAUDE.md" "/Users/yeogangsu/Desktop/wwai-prd_test/VibeTest/NewTemplate/"
```

**분석 포인트**:
- 기존 VibeTest/CLAUDE.md와 차이점 10개 이상 식별
- AI 자율 판단 원칙 상세 이해
- Task.json 연동 규칙 변화 파악

#### Task_make.md 복사 및 습득
```bash
cp "/Users/yeogangsu/Desktop/wwai-prd_test/test/Task 관련 문서(TRD 없는 버전)/Task_make.md" "/Users/yeogangsu/Desktop/wwai-prd_test/VibeTest/NewTemplate/"
```

**습득 포인트**:
- 4단계 변환 프로세스 (RQ 분석 → 단계 계획 → 작업 분해 → 검증)
- 요구사항 커버리지 검증 방법 (4.1 프로세스)
- Task 작성 원칙 및 체크리스트

#### Task_template.md 복사 및 이해
```bash
cp "/Users/yeogangsu/Desktop/wwai-prd_test/test/Task 관련 문서(TRD 없는 버전)/Task_template.md" "/Users/yeogangsu/Desktop/wwai-prd_test/VibeTest/NewTemplate/"
```

**이해 포인트**:
- 템플릿 구조 변화 ([Entity명], [프로젝트명] 변수화)
- 상세 설명 요구사항 강화
- 요구사항 연결 필수 (FR-XXX, AC-XXX-X)

### Group 2 세부 작업

#### PRD.md 및 RQ.md 복사
```bash
cp "/Users/yeogangsu/Desktop/wwai-prd_test/test/PRD.md + RQ/2. Task + json포함/4. Sketch Notes_docs 복사본/PRD.md" "/Users/yeogangsu/Desktop/wwai-prd_test/VibeTest/NewTemplate/"
cp "/Users/yeogangsu/Desktop/wwai-prd_test/test/PRD.md + RQ/2. Task + json포함/4. Sketch Notes_docs 복사본/RQ.md" "/Users/yeogangsu/Desktop/wwai-prd_test/VibeTest/NewTemplate/"
```

#### 요구사항 추출 작업
**PRD.md에서 추출**:
- 핵심 기능: 즉시 스케치, 자동 저장, 썸네일 목록
- 기술 스택: iOS 17.0+, SwiftUI, PencilKit, SwiftData
- 사용자 플로우: 앱 열기 → 즉시 스케치 → 자동 저장 → 목록 확인

**RQ.md에서 추출**:
- FR-001: 빈 캔버스에서 즉시 스케치 시작
- FR-002: 손가락/Apple Pencil로 그리기
- FR-003: 자동 저장 기능  
- FR-004: 썸네일 목록 표시
- FR-005: 기존 스케치 수정
- (각각의 AC-XXX-X 수락 기준 포함)

#### Task_json_template.md 적용
```bash
cp "/Users/yeogangsu/Desktop/wwai-prd_test/test/Task 관련 문서(TRD 없는 버전)/Task_json_template.md" "/Users/yeogangsu/Desktop/wwai-prd_test/VibeTest/NewTemplate/"
```

**JSON 구조 이해**:
```json
"description_ux": {
  "general": ["일반적인 설명들"],
  "view": ["화면 관련 설명들"],  
  "feature": ["기능 관련 설명들"]
}
```

### Group 3 세부 작업

#### Task.md 생성 과정
1. **0단계: 프로젝트 세팅**
   - Xcode 프로젝트 생성 (iOS 17.0+, SwiftUI, Core Data)
   - MVVM + Clean Architecture 폴더 구조

2. **1단계: 데이터 모델링**  
   - Sketch Entity 정의 (Core Data)
   - PersistenceController 구현
   - Repository 패턴 설계

3. **2단계: 기능 구현**
   - SketchService (CRUD 로직)
   - PencilKit 통합 서비스
   - 썸네일 생성 서비스

4. **3단계: UI 구현 및 기능 연결**
   - SketchCanvasView (PencilKit)
   - SketchListView (목록 표시)
   - 네비게이션 연결

#### Task.json 생성 검증
**검증 항목**:
- [ ] JSON 문법 오류 없음
- [ ] 모든 Task에 title_ux, summary_ux 존재
- [ ] description_ux 카테고리별 구성 완료
- [ ] testStatus 적절히 설정 (pending/excluded)
- [ ] modifiedFiles 정확히 명시

---

## ✅ 각 그룹 완료 후 체크포인트

### Group 1 완료 체크
- [ ] 새 템플릿 3개 파일 복사 완료
- [ ] 기존 템플릿과 차이점 10개 이상 식별
- [ ] 새 룰 이해도 테스트 통과 (90% 이상)
- [ ] 다음 그룹 진행 준비 완료

### Group 2 완료 체크  
- [ ] Sketch Notes 요구사항 완전 분석
- [ ] FR-XXX 식별 및 정리 완료
- [ ] Task.md 초안 작성 완료
- [ ] JSON 변환 룰 숙지 완료

### Group 3 완료 체크
- [ ] Task.md 최종 완성 (요구사항 100% 매핑)
- [ ] Task.json 유효성 검증 통과
- [ ] 품질 체크리스트 100% 통과
- [ ] 다음 단계 (실제 개발) 준비 완료

---

## 🚨 문제 발생 시 대응 방안

### 문서 복사 실패
- **원인**: 파일 경로 오류, 권한 문제
- **해결**: 경로 재확인, 수동 복사 후 검증

### 요구사항 이해 부족  
- **원인**: PRD.md, RQ.md 복잡성
- **해결**: 단계별 분석, 핵심 기능만 우선 추출

### Task.md 생성 실패
- **원인**: 요구사항 매핑 복잡성
- **해결**: 간소화된 버전으로 시작, 점진적 확장

### JSON 변환 오류
- **원인**: 카테고리별 description_ux 구조 이해 부족
- **해결**: 참조용 Task.json 비교 분석

---

## 📊 진행 상황 추적

### 일일 진행 체크리스트

#### Day 1
- [ ] 08:00-10:00: Group 1 문서 복사 및 분석
- [ ] 10:00-12:00: 새 룰 이해 및 정리
- [ ] 13:00-15:00: Group 2 요구사항 문서 분석  
- [ ] 15:00-17:00: Task.md 초안 작성 시작

#### Day 2  
- [ ] 08:00-10:00: Task.md 초안 완성
- [ ] 10:00-12:00: 요구사항 커버리지 검증
- [ ] 13:00-15:00: Group 3 Task.json 생성
- [ ] 15:00-17:00: 품질 검증 및 마무리

#### Day 3
- [ ] 08:00-12:00: 최종 검토 및 보완
- [ ] 13:00-17:00: 실제 개발 시작 준비

---

## 🎯 성공 지표

### 정량적 지표
- **문서 복사 성공률**: 100% (8개 문서 모두 정상 복사)
- **요구사항 매핑 완료율**: 100% (모든 FR-XXX 매핑)
- **JSON 유효성**: 100% (문법 오류 0건)
- **체크포인트 통과율**: 95% 이상

### 정성적 지표  
- **새 템플릿 이해도**: 팀원이 독립적으로 적용 가능
- **프로세스 효율성**: 기존 방식 대비 명확한 개선
- **확장 가능성**: 다른 앱에도 적용 가능한 구조

---

## 📚 참고 자료

### 원본 문서 위치
- `test/Task 관련 문서(TRD 없는 버전)/` - 새 템플릿 시스템
- `test/PRD.md + RQ/2. Task + json포함/4. Sketch Notes_docs 복사본/` - Sketch Notes 요구사항

### 생성 문서 위치  
- `VibeTest/NewTemplate/` - 복사된 템플릿 및 생성 문서
- `VibeTest/Implementation_Plan.md` - 전체 구현 계획

### 비교 참조 문서
- `VibeTest/CLAUDE.md` - 기존 템플릿 (비교용)
- `VibeTest/Task_template.md` - 기존 구조 (비교용)

---

*이 문서는 테스트 진행에 따라 실시간으로 업데이트됩니다.*