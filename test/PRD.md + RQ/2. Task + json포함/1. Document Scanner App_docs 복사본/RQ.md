# 요구사항 문서

## 소개

Document Scanner는 학생과 직장인을 위한 자동 문서 스캔 iOS 애플리케이션입니다. 사용자가 회의 자료, 수업 노트, 영수증을 디지털화해야 할 때, 카메라로 문서를 비추기만 하면 자동으로 영역을 감지하고 즉시 스캔·평면화·보정을 완료하여 깔끔한 이미지를 저장합니다.

핵심 기능은 실시간 문서 테두리 감지, 자동 촬영 및 보정, 즉시 저장입니다. 사용자는 수동으로 영역을 조정하거나 보정할 필요 없이, "비추기만 하면 끝나는 스캐너" 경험을 얻습니다. 앱은 한 손으로 빠르게 스캔할 수 있도록 최적화되어 있으며, 복잡한 편집 도구 대신 자동화를 우선시합니다.

기술적으로, 본 애플리케이션은 iOS 17.0 이상에서 SwiftUI로 구현되며, Vision Framework를 통해 문서 감지를, Core Image를 통해 이미지 보정을 수행합니다. 모든 스캔 이미지는 사용자의 사진 라이브러리에 로컬 저장되며, 외부 서버로 전송되지 않습니다.

## 용어집

- **Document_Scanner**: 종이 문서, 영수증, 노트를 자동으로 감지하고 스캔하여 디지털 이미지로 변환하는 iOS 애플리케이션 시스템
- **Vision_Framework**: Apple의 컴퓨터 비전 API로, 문서의 사각형 테두리를 실시간으로 인식하는 데 사용됨
- **Core_Image**: Apple의 이미지 처리 프레임워크로, 평면화(Perspective Correction), 기울기 보정, 그림자 제거에 사용됨
- **Document_Edge**: Vision Framework가 인식한 문서의 네 모서리 좌표 (초록색 테두리로 표시)
- **Auto_Capture**: 문서 테두리가 1초간 안정적으로 유지되면 자동으로 촬영하는 기능
- **Perspective_Correction**: 기울어진 문서를 정면에서 본 것처럼 평면화하는 이미지 보정 기법
- **Scan_Result**: 평면화·기울기 보정·그림자 제거가 완료된 최종 문서 이미지
- **Photo_Library**: iOS 사진 앱의 저장소로, 스캔 결과가 JPEG 형식으로 저장되는 위치
- **Camera_View**: 앱 진입 시 즉시 표시되는 전체 화면 실시간 카메라 화면
- **Result_Preview**: 스캔 완료 후 보정된 이미지를 카드 형태로 표시하는 화면

## 요구사항

### 요구사항 1

**사용자 스토리:** 사용자로서, 나는 카메라로 문서를 비추면 자동으로 영역이 감지되기를 원한다, 수동으로 네 모서리를 조정하지 않기 위해.

#### 수락 기준

1.1 WHEN the user launches the app, THEN THE Document_Scanner SHALL activate the rear camera AND display the Camera_View WITHIN 500ms

1.2 WHILE the Camera_View is active, THE Document_Scanner SHALL continuously scan for rectangular document boundaries using Vision_Framework EVERY 100ms

1.3 WHEN a document boundary is detected, THEN THE Document_Scanner SHALL display green edges around the detected area WITHIN 300ms

1.4 WHILE a document boundary is displayed, THE Document_Scanner SHALL update the edge position in real-time AS the device or document moves

1.5 IF the detected document boundary remains stable for 1 second, THEN THE Document_Scanner SHALL trigger Auto_Capture. OTHERWISE, THE Document_Scanner SHALL continue monitoring

1.6 WHEN camera permission is denied, THEN THE Document_Scanner SHALL display a permission request dialog with a deeplink to Settings

1.7 THE Document_Scanner SHALL NOT proceed to scanning IF camera permission is not granted

1.8 THE Document_Scanner SHALL ALWAYS maintain at least 30 FPS during Camera_View for smooth preview

---

### 요구사항 2

**사용자 스토리:** 사용자로서, 나는 자동 촬영 후 즉시 평면화·보정이 완료되기를 원한다, 수동으로 기울기나 그림자를 조정하지 않기 위해.

#### 수락 기준

2.1 WHEN Auto_Capture is triggered, THEN THE Document_Scanner SHALL freeze the camera frame AND capture the image WITHIN 200ms

2.2 WHEN an image is captured, THEN THE Document_Scanner SHALL extract the four corner coordinates of the Document_Edge using Vision_Framework

2.3 WHEN corner coordinates are extracted, THEN THE Document_Scanner SHALL apply Perspective_Correction to flatten the document WITHIN 1 second

2.4 WHILE applying Perspective_Correction, THE Document_Scanner SHALL display a progress indicator showing "평면화 중..."

2.5 WHEN Perspective_Correction is complete, THEN THE Document_Scanner SHALL apply automatic contrast enhancement AND shadow removal using Core_Image filters

2.6 IF the image processing fails, THEN THE Document_Scanner SHALL display an error message "다시 시도해주세요" AND return to Camera_View. OTHERWISE, THE Document_Scanner SHALL proceed to save the Scan_Result

2.7 WHEN all corrections are complete, THEN THE Document_Scanner SHALL generate a Scan_Result in JPEG format WITH at least 90% quality

2.8 THE Document_Scanner SHALL NOT store unprocessed raw images

---

### 요구사항 3

**사용자 스토리:** 사용자로서, 나는 스캔 결과가 자동으로 저장되기를 원한다, 매번 수동으로 저장 버튼을 누르지 않기 위해.

#### 수락 기준

3.1 WHEN a Scan_Result is generated, THEN THE Document_Scanner SHALL request Photo_Library write permission IF not already granted

3.2 WHEN Photo_Library permission is granted, THEN THE Document_Scanner SHALL save the Scan_Result to the user's Photo_Library WITHIN 500ms

3.3 WHEN the save operation completes successfully, THEN THE Document_Scanner SHALL display the Result_Preview screen with the message "✅ 스캔 완료"

3.4 WHILE Result_Preview is displayed, THE Document_Scanner SHALL show the Scan_Result as a card with rounded corners AND a subtle shadow

3.5 IF Photo_Library permission is denied, THEN THE Document_Scanner SHALL display a message "사진 저장을 위해 권한이 필요합니다" with a Settings deeplink. OTHERWISE, THE Document_Scanner SHALL proceed with normal save operation

3.6 WHEN the save operation fails due to storage error, THEN THE Document_Scanner SHALL display "저장에 실패했습니다. 저장 공간을 확인해주세요"

3.7 THE Document_Scanner SHALL NOT upload Scan_Result to any external server OR cloud storage

3.8 THE Document_Scanner SHALL ALWAYS preserve the original aspect ratio of the document during save

---

### 요구사항 4

**사용자 스토리:** 사용자로서, 나는 스캔 결과를 즉시 확인하고 필요하면 다시 스캔하고 싶다, 잘못된 결과를 수정하기 위해.

#### 수락 기준

4.1 WHEN Result_Preview is displayed, THEN THE Document_Scanner SHALL show two action buttons: "저장됨" AND "다시 스캔"

4.2 WHEN the user taps "저장됨" button, THEN THE Document_Scanner SHALL close the app OR return to the system home screen

4.3 WHEN the user taps "다시 스캔" button, THEN THE Document_Scanner SHALL dismiss Result_Preview AND return to Camera_View WITHIN 300ms

4.4 WHILE Result_Preview is displayed, THE Document_Scanner SHALL show a progress bar animation indicating "평면화·기울기·그림자 제거" completed WITHIN 500ms

4.5 THE Document_Scanner SHALL NOT delete the saved image WHEN the user taps "다시 스캔"

4.6 WHERE the user taps on the Scan_Result preview image, THE Document_Scanner MAY zoom in to show full-screen preview

---

### 요구사항 5

**사용자 스토리:** 사용자로서, 나는 어두운 환경이나 복잡한 배경에서도 적절한 안내를 받고 싶다, 스캔 실패를 최소화하기 위해.

#### 수락 기준

5.1 WHILE Camera_View is active AND no document boundary is detected for 3 seconds, THE Document_Scanner SHALL display the message "📷 문서를 비춰주세요"

5.2 WHILE a document boundary is detected AND tracking, THE Document_Scanner SHALL display "문서 영역 감지 중..."

5.3 WHEN the document boundary stabilizes, THEN THE Document_Scanner SHALL display "스캔 준비 완료!"

5.4 IF the detected boundary area is less than 20% of the screen size, THEN THE Document_Scanner SHALL display "문서를 가까이 대주세요". OTHERWISE, THE Document_Scanner SHALL proceed with normal detection

5.5 IF multiple rectangular boundaries are detected, THEN THE Document_Scanner SHALL prioritize the largest area. OTHERWISE, THE Document_Scanner SHALL use the only detected boundary

5.6 WHEN ambient light level is below 30 lux (very dark), THEN THE Document_Scanner SHALL display "조명이 어둡습니다. 밝은 곳으로 이동해주세요"

5.7 THE Document_Scanner SHALL NOT attempt Auto_Capture IF the document boundary detection confidence is below 80%

---

### 요구사항 6

**사용자 스토리:** 사용자로서, 나는 한 손으로 빠르게 여러 문서를 연속 스캔하고 싶다, 회의나 수업 중 시간을 절약하기 위해.

#### 수락 기준

6.1 WHEN the user taps "다시 스캔" on Result_Preview, THEN THE Document_Scanner SHALL return to Camera_View AND be ready for the next scan WITHIN 300ms

6.2 WHILE multiple scans are performed in a session, THE Document_Scanner SHALL maintain identical processing pipeline for consistency

6.3 WHEN the user performs 5 or more scans in a row, THEN THE Document_Scanner SHALL maintain processing speed without degradation

6.4 THE Document_Scanner SHALL ALWAYS save each Scan_Result as a separate image in Photo_Library

6.5 THE Document_Scanner SHALL NOT combine multiple scans into a single PDF OR multi-page document in v1.0

6.6 WHERE the user performs more than 10 scans in a single session, THE Document_Scanner MAY display a battery usage warning IF battery level is below 20%

6.7 THE Document_Scanner SHALL NOT require the user to confirm each save operation

6.8 IF Photo_Library storage is nearly full (less than 100MB available), THEN THE Document_Scanner SHALL warn the user before attempting the next save. OTHERWISE, THE Document_Scanner SHALL continue normal operation
