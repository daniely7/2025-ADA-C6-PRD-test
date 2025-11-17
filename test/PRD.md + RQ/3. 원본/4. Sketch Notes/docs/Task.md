# Sketch Notes - 작업 명세서 (Task Specification)

## 프로젝트 개요

**Sketch Notes**는 아이디어가 떠오른 순간 즉시 스케치를 시작할 수 있는 iOS 앱입니다. 앱을 열자마자 빈 도화지가 표시되며, 손가락이나 Apple Pencil로 터치 즉시 그리기가 시작됩니다. Undo/Redo로 자유롭게 수정하고, 썸네일 리스트로 모든 스케치를 한눈에 확인할 수 있습니다.

**핵심 가치:**
- ⚡ 즉시 시작: 앱 실행 후 1초 이내 그리기 시작
- ✏️ 자유로운 수정: Undo/Redo로 부담 없는 스케치
- 🖼️ 한눈에 확인: 썸네일로 모든 스케치 즉시 접근

---

## 개발 환경

- **Xcode:** 15.0+
- **iOS Target:** 17.0+
- **언어:** Swift 5.9+
- **UI 프레임워크:** SwiftUI
- **그리기 엔진:** PencilKit
- **데이터 저장:** SwiftData
- **아키텍처:** MVVM

---

## 구현 단계

### Phase 1: 프로젝트 세팅 + 데이터 모델링

#### Task 1.1: Xcode 프로젝트 생성

**목적:**
Sketch Notes 앱의 기본 Xcode 프로젝트를 생성하고 초기 구조를 설정합니다.

**구현 지침:**
1. Xcode에서 새 프로젝트 생성
   - Template: iOS App
   - Interface: SwiftUI
   - Language: Swift
   - Minimum Deployment: iOS 17.0
2. 프로젝트 이름: "SketchNotes"
3. Bundle Identifier 설정
4. 기본 폴더 구조 생성:
   - Models/ (데이터 모델)
   - Views/ (UI 화면)
   - ViewModels/ (뷰 로직)
   - Services/ (비즈니스 로직)

**파일 생성/수정:**
- `SketchNotesApp.swift` (기본 생성)
- `ContentView.swift` (기본 생성)

**완료 조건:**
1. ✅ 프로젝트 생성 완료
2. ✅ 시뮬레이터에서 빌드 성공
3. ✅ 기본 "Hello, World!" 화면 표시

**다음 단계:**
→ Task 1.2: SwiftData 모델 정의

---

#### Task 1.2: SwiftData 모델 정의

**목적:**
스케치 데이터를 저장할 SwiftData 모델을 정의합니다. (관련 RQ: RQ-4.3)

**구현 지침:**
1. `Models/Sketch.swift` 파일 생성
2. SwiftData `@Model` 매크로 적용
3. Sketch 모델 속성 정의:
   - `id: UUID` (자동 생성)
   - `canvasData: Data` (PencilKit PKDrawing을 Data로 변환)
   - `thumbnail: Data?` (UIImage를 Data로 변환)
   - `createdAt: Date` (생성 시각)
   - `updatedAt: Date` (수정 시각)
4. `SketchNotesApp.swift`에서 ModelContainer 설정
5. ModelContext 환경 주입

**파일 생성/수정:**
- `Models/Sketch.swift` (생성)
- `SketchNotesApp.swift` (수정 - ModelContainer 추가)

**완료 조건:**
1. ✅ Sketch.swift 생성 및 @Model 적용
2. ✅ 모든 속성 정의 완료
3. ✅ 빌드 성공
4. ✅ SwiftData 경고 없음

**다음 단계:**
→ Task 1.3: PencilKit 통합 준비

---

#### Task 1.3: PencilKit 통합 준비

**목적:**
PencilKit 프레임워크를 통합하고 기본 캔버스 뷰를 준비합니다.

**구현 지침:**
1. `import PencilKit` 추가
2. `Views/CanvasView.swift` 파일 생성
3. `PKCanvasView`를 SwiftUI에서 사용할 수 있도록 `UIViewRepresentable` 래퍼 구현
4. 기본 캔버스 설정:
   - Drawing policy: `.anyInput` (손가락 + Apple Pencil)
   - Tool: `.ink(.pen, color: .black, width: 3)` (검은색 3pt 펜)
   - Background color: `.white`
5. ContentView에서 CanvasView 표시 테스트

**파일 생성/수정:**
- `Views/CanvasView.swift` (생성)
- `ContentView.swift` (수정 - CanvasView 추가)

**완료 조건:**
1. ✅ CanvasView.swift 생성
2. ✅ PKCanvasView UIViewRepresentable 래퍼 구현
3. ✅ 빌드 성공
4. ✅ 시뮬레이터에서 캔버스 표시 확인

**다음 단계:**
→ Task 2.1: 캔버스 그리기 기능 구현

---

### Phase 2: 기능 구현

#### Task 2.1: 캔버스 그리기 기능 구현

**목적:**
즉시 캔버스를 표시하고 터치 즉시 그리기를 시작할 수 있도록 구현합니다. (관련 RQ: RQ-1.1, RQ-1.2, RQ-1.3, RQ-1.4, RQ-1.5, RQ-1.6, RQ-1.7)

**구현 지침:**
1. `ViewModels/CanvasViewModel.swift` 생성
2. PKCanvasView 설정:
   - Drawing policy: `.anyInput` (RQ-1.3)
   - Tool: 검은색 펜, 3pt 두께 (RQ-1.5)
   - 전체 화면 캔버스 (RQ-1.7)
3. Apple Pencil 필압 감지 활성화 (RQ-1.4)
4. 터치 즉시 그리기 시작 검증 (RQ-1.2)
5. 1초 이내 캔버스 표시 확인 (RQ-1.1)
6. 도구 선택 UI 없음 확인 (RQ-1.6)

**파일 생성/수정:**
- `ViewModels/CanvasViewModel.swift` (생성)
- `Views/CanvasView.swift` (수정 - ViewModel 연동)

**완료 조건:**
1. ✅ CanvasViewModel.swift 생성
2. ✅ 터치 즉시 그리기 시작 동작 확인
3. ✅ 손가락과 Apple Pencil 모두 작동 확인
4. ✅ 빌드 성공
5. ✅ 런타임 에러 없음

**다음 단계:**
→ Task 2.2: Undo/Redo 기능 구현

---

#### Task 2.2: Undo/Redo 기능 구현

**목적:**
Undo/Redo 버튼을 구현하여 사용자가 실수를 빠르게 되돌릴 수 있도록 합니다. (관련 RQ: RQ-2.1, RQ-2.2, RQ-2.3, RQ-2.4, RQ-2.5, RQ-2.6, RQ-2.7)

**구현 지침:**
1. `Views/UndoRedoButtons.swift` 생성
2. Undo 버튼 구현:
   - 위치: 좌측 상단 (RQ-2.1)
   - 크기: 44x44pt (RQ-2.2)
   - 색상: 활성 #8E8E93, 비활성 연한 회색 (RQ-2.6)
   - 액션: PKCanvasView의 `undoManager?.undo()` 호출 (RQ-2.3)
3. Redo 버튼 구현:
   - 위치: 우측 상단 (RQ-2.1)
   - 크기: 44x44pt (RQ-2.2)
   - 색상: 활성 #8E8E93, 비활성 연한 회색 (RQ-2.7)
   - 액션: PKCanvasView의 `undoManager?.redo()` 호출 (RQ-2.4)
4. 버튼 애니메이션: 탭 시 0.15초 scale down (0.9배) (RQ-2.5)
5. 활성화/비활성화 상태 바인딩:
   - Undo: `canUndo` 상태 체크 (RQ-2.6)
   - Redo: `canRedo` 상태 체크 (RQ-2.7)
6. CanvasView에 버튼 오버레이

**파일 생성/수정:**
- `Views/UndoRedoButtons.swift` (생성)
- `Views/CanvasView.swift` (수정 - 버튼 추가)
- `ViewModels/CanvasViewModel.swift` (수정 - undo/redo 상태 관리)

**완료 조건:**
1. ✅ UndoRedoButtons.swift 생성
2. ✅ Undo/Redo 버튼 정확한 위치에 표시
3. ✅ 버튼 탭 즉시 동작 확인
4. ✅ 애니메이션 0.15초 정확히 동작
5. ✅ 활성화/비활성화 상태 정확히 표시
6. ✅ 빌드 성공
7. ✅ 런타임 에러 없음

**다음 단계:**
→ Task 2.3: 스케치 저장 기능 구현

---

#### Task 2.3: 스케치 저장 기능 구현

**목적:**
스케치를 SwiftData로 자동 저장하고 썸네일을 생성합니다. (관련 RQ: RQ-4.1, RQ-4.2, RQ-4.3, RQ-4.4, RQ-4.6)

**구현 지침:**
1. `Services/SketchService.swift` 생성
2. 스케치 저장 로직:
   - PKDrawing → Data 변환
   - 썸네일 생성 (150x150pt, 1:1 크롭)
   - SwiftData ModelContext에 저장 (RQ-4.1, RQ-4.3)
3. 자동 저장 트리거:
   - 마지막 stroke 후 1초 대기 (RQ-4.4)
   - Debounce 패턴 적용 (Combine)
4. 수정 시 업데이트:
   - updatedAt 갱신
   - 썸네일 재생성 (RQ-4.2)
5. 에러 처리:
   - 저장 실패 시 alert 표시 (RQ-4.6)
   - 메시지: "스케치를 저장할 수 없습니다. 다시 시도해주세요."
6. CanvasViewModel에서 SketchService 연동

**파일 생성/수정:**
- `Services/SketchService.swift` (생성)
- `ViewModels/CanvasViewModel.swift` (수정 - 자동 저장 연동)

**완료 조건:**
1. ✅ SketchService.swift 생성
2. ✅ 스케치 저장 동작 확인 (SwiftData 쿼리로 확인)
3. ✅ 썸네일 생성 확인
4. ✅ 자동 저장 1초 딜레이 동작 확인
5. ✅ 에러 alert 표시 확인
6. ✅ 빌드 성공
7. ✅ 런타임 에러 없음

**다음 단계:**
→ Task 3.1: 썸네일 리스트 UI 구현

---

### Phase 3: UI 구현 및 기능 연결

#### Task 3.1: 썸네일 리스트 UI 구현

**목적:**
모든 스케치를 썸네일로 표시하는 리스트 UI를 구현합니다. (관련 RQ: RQ-3.2, RQ-3.3, RQ-3.4, RQ-3.5, RQ-3.6, RQ-3.7, RQ-3.8)

**구현 지침:**
1. `Views/ThumbnailListView.swift` 생성
2. 2열 그리드 레이아웃 구현 (RQ-3.2):
   - LazyVGrid 사용
   - 2개 컬럼, 16pt 간격
3. 썸네일 아이템 구현 (RQ-3.3, RQ-3.4):
   - 150x150pt 정사각형
   - 1pt 테두리 (#E5E5EA)
   - 1:1 비율 크롭
4. Lazy loading (RQ-3.6):
   - LazyVGrid의 기본 lazy loading 활용
5. 뒤로가기 버튼 (RQ-3.7, RQ-3.8):
   - 좌측 상단 chevron left 아이콘
   - 색상: #007AFF
   - 액션: 캔버스 화면으로 복귀
6. 썸네일 탭 동작 (RQ-3.5):
   - 탭 시 해당 스케치 열기
   - 0.2초 fade-in 애니메이션
7. SwiftData @Query로 스케치 목록 로드

**파일 생성/수정:**
- `Views/ThumbnailListView.swift` (생성)
- `ViewModels/ThumbnailListViewModel.swift` (생성)

**완료 조건:**
1. ✅ ThumbnailListView.swift 생성
2. ✅ 2열 그리드 레이아웃 정확히 표시
3. ✅ 썸네일 크기 150x150pt 확인
4. ✅ 뒤로가기 버튼 동작 확인
5. ✅ 썸네일 탭 시 캔버스 전환 확인
6. ✅ Fade-in 애니메이션 0.2초 정확히 동작
7. ✅ 빌드 성공
8. ✅ 런타임 에러 없음

**다음 단계:**
→ Task 3.2: 스와이프 제스처 구현

---

#### Task 3.2: 스와이프 제스처 구현

**목적:**
캔버스 화면과 썸네일 리스트 화면을 스와이프로 전환할 수 있도록 구현합니다. (관련 RQ: RQ-3.1)

**구현 지침:**
1. `Views/MainView.swift` 생성 (컨테이너 뷰)
2. 화면 상태 관리:
   - `@State var currentScreen: Screen = .canvas`
   - `enum Screen { case canvas, thumbnailList }`
3. 스와이프 제스처 구현:
   - `.gesture(DragGesture())` 적용
   - 좌우 스와이프 감지
   - 임계값: 화면 너비의 25% 이상 스와이프
4. 화면 전환 애니메이션:
   - `.transition(.move(edge: .trailing))` for thumbnailList
   - `.animation(.easeInOut(duration: 0.3), value: currentScreen)`
5. CanvasView와 ThumbnailListView를 MainView에서 전환

**파일 생성/수정:**
- `Views/MainView.swift` (생성)
- `SketchNotesApp.swift` (수정 - MainView로 변경)

**완료 조건:**
1. ✅ MainView.swift 생성
2. ✅ 스와이프 제스처 동작 확인
3. ✅ 화면 전환 애니메이션 부드러움 확인
4. ✅ 임계값 정확히 동작 확인
5. ✅ 빌드 성공
6. ✅ 런타임 에러 없음

**다음 단계:**
→ Task 3.3: 스케치 삭제 기능 구현

---

#### Task 3.3: 스케치 삭제 기능 구현

**목적:**
썸네일 리스트에서 스케치를 삭제할 수 있도록 구현합니다. (관련 RQ: RQ-5.1, RQ-5.2, RQ-5.3, RQ-5.4)

**구현 지침:**
1. ThumbnailListView에 스와이프 삭제 제스처 추가
2. `.swipeActions(edge: .trailing)` 사용 (RQ-5.1)
3. 삭제 버튼:
   - 빨간색 배경
   - 휴지통 아이콘
   - 액션: SketchService의 delete 메서드 호출 (RQ-5.2)
4. 삭제 후 리스트 즉시 갱신 (RQ-5.3)
5. 에러 처리 (RQ-5.4):
   - 삭제 실패 시 alert 표시
   - 메시지: "삭제할 수 없습니다. 다시 시도해주세요."
   - 스케치는 리스트에 유지
6. SketchService에 delete 메서드 추가

**파일 생성/수정:**
- `Services/SketchService.swift` (수정 - delete 메서드 추가)
- `Views/ThumbnailListView.swift` (수정 - 스와이프 삭제 추가)

**완료 조건:**
1. ✅ 스와이프 삭제 제스처 동작 확인
2. ✅ 삭제 버튼 표시 확인
3. ✅ 삭제 후 리스트 즉시 갱신 확인
4. ✅ 에러 alert 표시 확인
5. ✅ 빌드 성공
6. ✅ 런타임 에러 없음

**다음 단계:**
→ Task 3.4: 힌트 텍스트 구현

---

#### Task 3.4: 힌트 텍스트 구현

**목적:**
첫 실행 시 사용법을 알려주는 힌트 텍스트를 표시합니다. (관련 RQ: RQ-6.1, RQ-6.2, RQ-6.3, RQ-6.4, RQ-6.5)

**구현 지침:**
1. `Views/HintTextView.swift` 생성
2. 힌트 텍스트 스타일 (RQ-6.2):
   - 텍스트: "스와이프로 리스트"
   - 폰트: SF Pro Text (14pt, Regular)
   - 색상: #C7C7CC
   - 불투명도: 70%
   - 위치: 캔버스 하단
3. 표시 조건 (RQ-6.1, RQ-6.3):
   - UserDefaults로 "hasSeenHint" 플래그 관리
   - 첫 실행 시: true → 힌트 표시
   - 스케치 생성해도 힌트 유지
4. 제거 조건 (RQ-6.4):
   - 썸네일 리스트 첫 진입 시 플래그 false로 변경
   - 힌트 영구 제거
5. CanvasView에 HintTextView 오버레이
6. 튜토리얼 팝업 없음 확인 (RQ-6.5)

**파일 생성/수정:**
- `Views/HintTextView.swift` (생성)
- `Views/CanvasView.swift` (수정 - HintTextView 추가)
- `ViewModels/CanvasViewModel.swift` (수정 - hasSeenHint 관리)

**완료 조건:**
1. ✅ HintTextView.swift 생성
2. ✅ 첫 실행 시 힌트 표시 확인
3. ✅ 썸네일 리스트 진입 후 힌트 제거 확인
4. ✅ 스타일 정확히 적용 (폰트, 색상, 불투명도)
5. ✅ 빌드 성공
6. ✅ 런타임 에러 없음

**다음 단계:**
→ 전체 통합 테스트

---

## 전체 통합 테스트 체크리스트

모든 Task 완료 후 최종 통합 테스트를 수행합니다.

### 기능 테스트
- [ ] 앱 실행 후 1초 이내 빈 캔버스 표시 (RQ-1.1)
- [ ] 터치 즉시 그리기 시작 (RQ-1.2)
- [ ] 손가락과 Apple Pencil 모두 작동 (RQ-1.3)
- [ ] Apple Pencil 필압 감지 (RQ-1.4)
- [ ] Undo/Redo 버튼 즉시 반응 (RQ-2.3, RQ-2.4)
- [ ] 스케치 자동 저장 (RQ-4.1, RQ-4.4)
- [ ] 썸네일 리스트 표시 (RQ-3.1, RQ-3.2)
- [ ] 썸네일 탭 시 스케치 열기 (RQ-3.5)
- [ ] 스와이프 삭제 동작 (RQ-5.1, RQ-5.2)
- [ ] 첫 실행 시 힌트 표시 (RQ-6.1)

### 성능 테스트
- [ ] 캔버스 표시 1초 이내
- [ ] 터치 반응 지연 없음
- [ ] Undo/Redo 즉시 반응
- [ ] 썸네일 리스트 스크롤 부드러움
- [ ] 스케치 100개 이상에서도 성능 유지

### 에러 처리 테스트
- [ ] 저장 실패 시 alert 표시 (RQ-4.6)
- [ ] 삭제 실패 시 alert 표시 (RQ-5.4)

---

## 완료!

모든 Task가 완료되면 Sketch Notes 앱이 사용 준비 상태가 됩니다. 🎉
