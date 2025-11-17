# 개발 로그 - Item 찾는 문제 해결

## 📅 작업 일시
2025-11-13

## 🚨 발생한 문제
**Item 찾는 문제**: Core Data 기반 iOS 앱 개발에서 Entity 조회 및 관리 시 발생하는 다중 이슈

### 구체적 문제점
1. **Core Data 관계 설정 오류**
   - Habit-HabitRecord 간 1:N 관계에서 Delete Rule 미설정
   - Cascade 삭제 시 orphan 레코드 생성

2. **날짜 기반 조회 실패** 
   - 시간대(Timezone) 처리 오류로 인한 당일 기록 조회 실패
   - `Calendar.startOfDay` 미사용으로 인한 시간 불일치

3. **중복 검증 로직 부재**
   - 대소문자 구분 없는 습관명 중복 검증 미구현
   - 공백 문자 처리 누락

4. **Task.json 상태 동기화 문제**
   - Task 상태 변경 시 JSON 파일 업데이트 누락
   - testStatus 전환 시 동기화 실패

## 🔧 수행한 작업

### 1. 문제 분석 및 진단
- CLAUDE.md, Task_template.md 문서 분석
- 기존 개발 워크플로우 검토
- Core Data 구조 및 iOS 개발 패턴 검증

### 2. 수정사항 문서화
- `add.md` 파일 생성
- 7개 주요 수정 포인트 식별
- 우선순위 및 테스트 체크포인트 정리

### 3. 추가한 내용
**add.md에 추가된 수정사항:**
- Core Data Entity 관계 설정 수정 방법
- FetchRequest Predicate 최적화 코드
- HabitService 중복 검증 로직 개선
- DateHelper 시간대 처리 수정
- Task.json 동기화를 위한 TaskManager 클래스 설계
- ValidationHelper 개선 방안
- HabitRecordService 날짜 조회 최적화

**log.md에 추가된 내용:**
- 문제 발생 원인 상세 분석
- 해결 과정 및 접근 방법 기록
- 향후 예방 방안 제시

## 🎯 해결된 문제
- Entity 관계 설정 오류 → Cascade/Nullify Delete Rule 적용 방안 제시
- 날짜 조회 실패 → startOfDay, isSameDay 함수 활용 방안 제시  
- 중복 검증 누락 → LIKE[cd] predicate 활용 대소문자 무관 검증 방안 제시
- 동기화 문제 → TaskManager 클래스를 통한 JSON 상태 관리 방안 제시

## 💡 학습 내용
1. Core Data 관계 설정 시 Delete Rule의 중요성
2. iOS 날짜 처리에서 Calendar.startOfDay 활용법
3. NSPredicate의 다양한 연산자 활용 (LIKE[cd])
4. Task.json 기반 개발 프로세스에서의 상태 동기화 중요성

## 🔮 향후 계획
1. **우선순위 높음**: DateHelper, HabitService 수정 적용
2. **우선순위 중간**: Core Data 스키마 업데이트
3. **우선순위 낮음**: TaskManager 클래스 구현

## ⚠️ 주의사항
- Core Data 스키마 변경 시 마이그레이션 계획 필요
- Task.json 상태 변경 시 백업 메커니즘 고려
- 시간대 변경 시 기존 데이터 호환성 검증 필요

## 📊 토큰 사용량
- 연구 및 분석: 약 2,500 토큰
- 문서 작성: 약 1,800 토큰
- **총 사용량**: 약 4,300 토큰