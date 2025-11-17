# 요구사항 문서

## 소개

**Sketch Notes**는 시각적 메모가 필요한 기획자·디자이너·학생·크리에이터를 위한 iOS 앱입니다. 앱을 열자마자 즉시 그릴 수 있는 빈 도화지를 제공하여, 아이디어가 떠오른 순간 바로 스케치를 시작할 수 있습니다.

주요 기능으로는 (1) 즉시 캔버스: 앱 실행 즉시 빈 도화지 표시, (2) 빠른 되돌리기: undo/redo로 자유로운 수정, (3) 썸네일 리스트: 모든 스케치 한눈에 확인이 있습니다.

기술 컨텍스트는 iOS 17.0+ 환경에서 SwiftUI와 PencilKit을 사용하며, SwiftData로 로컬 저장합니다. 핵심 방법론은 "즉시 시작"으로, 복잡한 설정이나 도구 선택 없이 터치 즉시 그리기가 시작되는 것을 최우선 원칙으로 합니다.

## 용어집

- **Sketch_Notes**: 본 애플리케이션의 시스템 이름
- **Canvas**: 사용자가 그림을 그리는 빈 도화지 화면
- **Sketch**: 사용자가 그린 하나의 작품 또는 메모
- **Thumbnail**: 스케치의 축소된 미리보기 이미지 (150x150pt)
- **Stroke**: 사용자가 한 번의 터치로 그린 선 또는 획
- **PencilKit**: Apple의 드로잉 프레임워크
- **SwiftData**: Apple의 로컬 데이터 저장 프레임워크
- **Undo**: 마지막 작업을 취소하는 기능
- **Redo**: 취소한 작업을 복구하는 기능

## 요구사항

### 요구사항 1

**사용자 스토리:** 사용자로서, 나는 앱을 열자마자 즉시 그리기를 시작하고 싶다, 아이디어를 빠르게 포착하기 위해.

#### 수락 기준

1.1 WHEN the user launches THE Sketch_Notes app, THEN THE Sketch_Notes SHALL display a blank canvas WITHIN 1 second

1.2 WHEN the user touches the canvas with a finger OR Apple Pencil, THEN THE Sketch_Notes SHALL start drawing immediately

1.3 THE Sketch_Notes SHALL ALWAYS support both finger input AND Apple Pencil input

1.4 WHILE the user uses Apple Pencil, THE Sketch_Notes SHALL detect pressure AND adjust line thickness accordingly

1.5 THE Sketch_Notes SHALL display strokes in black color with 3pt default thickness

1.6 THE Sketch_Notes SHALL NOT require tool selection OR settings configuration before drawing

1.7 THE Sketch_Notes SHALL cover the entire screen with the canvas without grids OR background patterns

### 요구사항 2

**사용자 스토리:** 사용자로서, 나는 실수를 빠르게 되돌리고 싶다, 부담 없이 자유롭게 스케치하기 위해.

#### 수락 기준

2.1 THE Sketch_Notes SHALL ALWAYS display undo AND redo buttons at the top left AND top right corners

2.2 THE Sketch_Notes SHALL display undo/redo buttons with 44x44pt size

2.3 WHEN the user taps the undo button, THEN THE Sketch_Notes SHALL revert the last stroke immediately

2.4 WHEN the user taps the redo button, THEN THE Sketch_Notes SHALL restore the last reverted stroke immediately

2.5 WHEN a user taps undo OR redo button, THEN THE Sketch_Notes SHALL animate scale down to 0.9x WITHIN 0.15 seconds

2.6 IF no strokes exist, THEN THE Sketch_Notes SHALL display the undo button in light gray AND disable interaction. OTHERWISE, THE Sketch_Notes SHALL display it in #8E8E93 color AND enable interaction

2.7 IF no reverted strokes exist, THEN THE Sketch_Notes SHALL display the redo button in light gray AND disable interaction. OTHERWISE, THE Sketch_Notes SHALL display it in #8E8E93 color AND enable interaction

### 요구사항 3

**사용자 스토리:** 사용자로서, 나는 모든 스케치를 한눈에 보고 싶다, 원하는 스케치를 빠르게 찾기 위해.

#### 수락 기준

3.1 WHEN the user swipes the canvas screen, THEN THE Sketch_Notes SHALL display the thumbnail list view

3.2 THE Sketch_Notes SHALL display thumbnails in a 2-column grid layout with 16pt spacing

3.3 THE Sketch_Notes SHALL display each thumbnail as 150x150pt square with 1pt border (#E5E5EA)

3.4 THE Sketch_Notes SHALL crop thumbnail images to 1:1 square ratio

3.5 WHEN the user taps a thumbnail, THEN THE Sketch_Notes SHALL open the corresponding sketch WITHIN 0.2 seconds with fade-in animation

3.6 WHILE the user scrolls the thumbnail list, THE Sketch_Notes SHALL load thumbnails lazily to maintain performance

3.7 THE Sketch_Notes SHALL display a back button (chevron left icon, #007AFF color) at the top left of the thumbnail list

3.8 WHEN the user taps the back button, THEN THE Sketch_Notes SHALL return to the canvas view immediately

### 요구사항 4

**사용자 스토리:** 사용자로서, 나는 내 스케치가 자동으로 저장되기를 원한다, 수동 저장 없이 안전하게 보관하기 위해.

#### 수락 기준

4.1 THE Sketch_Notes SHALL ALWAYS save sketches automatically to local storage using SwiftData

4.2 WHEN a sketch is modified, THEN THE Sketch_Notes SHALL update the sketch data AND regenerate the thumbnail

4.3 THE Sketch_Notes SHALL store sketch data including id (UUID), canvasData (PencilKit data), thumbnail image, createdAt timestamp, AND updatedAt timestamp

4.4 THE Sketch_Notes SHALL save sketch updates WITHIN 1 second after the last stroke

4.5 THE Sketch_Notes SHALL NOT sync sketches to iCloud OR external storage in v1.0

4.6 IF save operation fails, THEN THE Sketch_Notes SHALL display error message "스케치를 저장할 수 없습니다. 다시 시도해주세요."

### 요구사항 5

**사용자 스토리:** 사용자로서, 나는 불필요한 스케치를 삭제하고 싶다, 정리된 리스트를 유지하기 위해.

#### 수락 기준

5.1 WHEN the user swipes left on a thumbnail in the list, THEN THE Sketch_Notes SHALL display a delete button

5.2 WHEN the user taps the delete button, THEN THE Sketch_Notes SHALL remove the sketch from local storage permanently

5.3 WHEN a sketch is deleted, THEN THE Sketch_Notes SHALL update the thumbnail list immediately

5.4 IF deletion fails, THEN THE Sketch_Notes SHALL display error message "삭제할 수 없습니다. 다시 시도해주세요." AND keep the sketch in the list

5.5 THE Sketch_Notes SHALL NOT provide undo functionality for deleted sketches in v1.0

### 요구사항 6

**사용자 스토리:** 사용자로서, 나는 첫 실행 시 앱 사용법을 알고 싶다, 바로 사용을 시작하기 위해.

#### 수락 기준

6.1 WHEN the user launches the app for the first time AND no sketches exist, THEN THE Sketch_Notes SHALL display hint text "스와이프로 리스트" at the bottom of canvas

6.2 THE Sketch_Notes SHALL display hint text in SF Pro Text font (14pt, Regular) with #C7C7CC color AND 70% opacity

6.3 WHEN the user creates the first sketch, THEN THE Sketch_Notes SHALL keep displaying the hint text

6.4 WHEN the user opens the thumbnail list for the first time, THEN THE Sketch_Notes SHALL remove the hint text permanently

6.5 THE Sketch_Notes SHALL NOT display tutorial popups OR modal dialogs
