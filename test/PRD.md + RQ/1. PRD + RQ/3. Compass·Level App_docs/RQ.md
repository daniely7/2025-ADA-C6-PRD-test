# 요구사항 문서

## 소개

Compass·Level은 DIY 작업, 사진 촬영, 캠핑 등 일상 활동 중 방향·수평·각도를 즉시 측정해야 하는 20~40대 사용자를 위한 iOS 앱입니다. 별도의 나침반이나 수평계를 휴대하지 않아도 휴대폰만 기울이면 즉시 정밀한 측정값을 확인할 수 있습니다.

핵심 기능으로는 나침반(방향 측정 0~360°), 수평계(좌우/앞뒤 기울기 ±45°), 각도계(정밀 각도 0~90°)를 제공하며, 각각 실시간 센서 데이터 반응(60fps), 시각적 피드백(색상, 기포관, 각도선), 햅틱 피드백을 통해 "정확하게 맞춰지는 느낌"을 즉시 체감할 수 있습니다.

iOS 16.0 이상, SwiftUI 프레임워크를 사용하며, CoreMotion API(가속도계, 자이로스코프, 자기계)를 통해 센서 데이터를 실시간으로 수집·연산·렌더링합니다. 복잡한 설정 없이 앱 실행 즉시 측정이 시작되어, 작업 현장에서 한 손으로 빠르게 사용할 수 있는 직관적인 측정 도구입니다.

## 용어집

- **Compass_Level**: 방향·수평·각도를 즉시 측정하는 iOS 앱 전체 시스템
- **나침반_모드**: 자기계 센서를 사용하여 현재 방향(N/S/E/W)과 각도(0~360°)를 실시간 표시하는 측정 모드
- **수평계_모드**: 가속도계 센서를 사용하여 좌우/앞뒤 기울기(±45°)와 수평 여부를 실시간 표시하는 측정 모드
- **각도계_모드**: 자이로스코프 센서를 사용하여 현재 기울기 각도(0~90°)를 0.1° 단위로 실시간 표시하는 측정 모드
- **실시간_센서_피드백**: 센서 데이터를 60fps 이상으로 수집·연산·렌더링하여 지연 없는 측정값 업데이트를 제공하는 메커니즘
- **수평_도달_상태**: 좌우/앞뒤 기울기가 ±0.5° 이내로 진입하여 "거의 수평" 또는 "수평" 판정을 받은 상태
- **목표_각도_비교**: 각도계 모드에서 사용자가 설정한 목표 각도 대비 현재 각도 오차를 계산하여 표시하는 선택적 기능
- **기포관_시각화**: 수평계 모드에서 중앙 십자선 기준으로 흰색 원(기포)이 기울기에 따라 부드럽게 이동하는 물리 기반 UI 표현
- **센서_보정**: 자기계 센서 정확도 저하 시 휴대폰을 8자로 흔들어 주변 자기장 간섭을 보정하는 프로세스
- **햅틱_피드백**: 수평 도달 또는 목표 각도 도달 시 0.2초 이내에 짧은 진동으로 사용자에게 "딱 맞았다"를 알리는 촉각 피드백
- **화면_켜짐_유지**: 측정 중 화면이 자동으로 꺼지지 않도록 유지하는 선택적 옵션
- **CoreMotion**: iOS에서 가속도계, 자이로스코프, 자기계 센서 데이터를 수집하는 Apple 프레임워크

## 요구사항

### 요구사항 1

**사용자 스토리:** 사용자로서, 나는 앱 실행 즉시 측정값을 확인하고 싶다, 작업 현장에서 빠르게 측정을 시작하기 위해.

#### 수락 기준

1.1 WHEN the user taps the app icon, THEN THE Compass_Level SHALL display the measurement screen WITHIN 0.5 seconds

1.2 WHEN the measurement screen loads, THEN THE Compass_Level SHALL activate the default measurement mode WITHOUT requiring any user configuration

1.3 WHEN sensor data is available, THEN THE Compass_Level SHALL display the initial measurement values WITHIN 100ms

1.4 THE Compass_Level SHALL NOT display any loading indicators OR splash screens that delay measurement

1.5 IF Motion & Orientation permission is granted, THEN THE Compass_Level SHALL proceed to measurement screen. OTHERWISE, THE Compass_Level SHALL display a permission request alert

### 요구사항 2

**사용자 스토리:** 사용자로서, 나는 나침반 모드로 현재 방향을 즉시 확인하고 싶다, 캠핑·등산·사진 촬영 시 방향을 파악하기 위해.

#### 수락 기준

2.1 WHEN the user selects 나침반_모드, THEN THE Compass_Level SHALL display the circular compass UI WITH current direction

2.2 WHILE 나침반_모드 is active, THE Compass_Level SHALL update the compass rotation EVERY frame at 60 FPS OR higher

2.3 WHEN the device rotates, THEN THE Compass_Level SHALL display the current angle (0~360°) WITHIN 50ms

2.4 THE Compass_Level SHALL ALWAYS highlight North (N) in red AND the current direction arrow in blue

2.5 WHEN the device orientation changes, THEN THE Compass_Level SHALL display the corresponding direction text (북, 북동, 동, 남동, 남, 남서, 서, 북서)

2.6 IF magnetometer accuracy is LOW, THEN THE Compass_Level SHALL display a calibration guidance message. OTHERWISE, THE Compass_Level SHALL display normal measurement values

2.7 THE Compass_Level SHALL maintain direction measurement accuracy WITHIN ±5 degrees

### 요구사항 3

**사용자 스토리:** 사용자로서, 나는 수평계 모드로 수평 여부를 즉시 확인하고 싶다, 액자·선반 걸기 또는 가구 설치 시 정밀하게 수평을 맞추기 위해.

#### 수락 기준

3.1 WHEN the user selects 수평계_모드, THEN THE Compass_Level SHALL display the bubble level visualization WITH center crosshair

3.2 WHILE 수평계_모드 is active, THE Compass_Level SHALL update the bubble position EVERY 100ms based on tilt

3.3 WHEN the device tilt changes, THEN THE Compass_Level SHALL display the tilt angle (±45°) WITH 0.1-degree precision

3.4 WHEN the device reaches 수평_도달_상태 (±0.5° range), THEN THE Compass_Level SHALL change the UI color to green AND trigger haptic feedback WITHIN 200ms

3.5 WHILE 수평_도달_상태 is maintained, THE Compass_Level SHALL display "거의 수평" OR "수평" status text

3.6 WHEN the device tilts beyond ±0.5°, THEN THE Compass_Level SHALL display directional guidance (예: "왼쪽으로 1.2°" OR "오른쪽으로 2.5°")

3.7 THE Compass_Level SHALL maintain level measurement accuracy WITHIN ±0.5 degrees

### 요구사항 4

**사용자 스토리:** 사용자로서, 나는 각도계 모드로 정밀한 각도를 즉시 확인하고 싶다, DIY 작업 또는 사진 촬영 시 특정 각도(예: 45°)를 맞추기 위해.

#### 수락 기준

4.1 WHEN the user selects 각도계_모드, THEN THE Compass_Level SHALL display the angle visualization WITH guideline markers (15°/30°/45°/60°/90°)

4.2 WHILE 각도계_모드 is active, THE Compass_Level SHALL update the angle line rotation in real-time synchronized with device tilt

4.3 WHEN the device tilts, THEN THE Compass_Level SHALL display the current angle (0~90°) WITH 0.1-degree precision

4.4 WHERE 목표_각도_비교 is enabled, WHEN the user sets a target angle, THEN THE Compass_Level SHALL display the error value (예: "+0.3°" OR "-1.2°")

4.5 WHERE 목표_각도_비교 is enabled, WHEN the current angle matches the target angle WITHIN ±1.0 degree, THEN THE Compass_Level SHALL change the display color to green AND trigger haptic feedback WITHIN 200ms

4.6 THE Compass_Level SHALL maintain angle measurement accuracy WITHIN 0.1 degrees

### 요구사항 5

**사용자 스토리:** 사용자로서, 나는 측정 모드를 빠르게 전환하고 싶다, 하나의 작업에서 여러 측정이 필요할 때 효율적으로 사용하기 위해.

#### 수락 기준

5.1 WHEN the user swipes left OR right on the screen, THEN THE Compass_Level SHALL switch to the next OR previous measurement mode WITHIN 200ms

5.2 WHEN the user taps a mode tab (나침반/수평계/각도계), THEN THE Compass_Level SHALL switch to the selected mode immediately

5.3 WHILE switching modes, THE Compass_Level SHALL maintain sensor data collection WITHOUT interruption

5.4 WHEN a mode switch occurs, THEN THE Compass_Level SHALL display the new mode's UI AND measurement values WITHIN 100ms

5.5 THE Compass_Level SHALL ALWAYS preserve the current 화면_켜짐_유지 setting across mode switches

### 요구사항 6

**사용자 스토리:** 사용자로서, 나는 실시간 센서 피드백을 받고 싶다, 측정 중 정확한 타이밍에 작업을 조정하기 위해.

#### 수락 기준

6.1 WHILE any measurement mode is active, THE Compass_Level SHALL collect sensor data at 60 FPS OR higher

6.2 WHEN sensor data is received, THEN THE Compass_Level SHALL calculate angle/direction/tilt values WITHIN 10ms

6.3 WHEN calculated values are ready, THEN THE Compass_Level SHALL render the updated UI WITHIN 16ms (for 60 FPS target)

6.4 THE Compass_Level SHALL ALWAYS apply sensor data smoothing to reduce noise AND prevent jittery visuals

6.5 IF the device is moved rapidly (acceleration > threshold), THEN THE Compass_Level SHALL display "천천히 움직여주세요" guidance. OTHERWISE, THE Compass_Level SHALL continue normal measurement

6.6 THE Compass_Level SHALL NOT introduce latency greater than 100ms between sensor input AND visual output

### 요구사항 7

**사용자 스토리:** 사용자로서, 나는 센서 오류나 정확도 저하에 대한 안내를 받고 싶다, 측정값을 신뢰하고 필요시 보정을 수행하기 위해.

#### 수락 기준

7.1 IF Motion & Orientation permission is denied, THEN THE Compass_Level SHALL display "Motion & Orientation 권한이 필요합니다" message WITH a settings deeplink button

7.2 IF sensor data is unavailable, THEN THE Compass_Level SHALL display "센서 데이터를 받아올 수 없습니다" error message WITH a restart button

7.3 IF magnetometer accuracy is LOW (in 나침반_모드), THEN THE Compass_Level SHALL display "센서 정확도가 낮습니다. 주변 금속 물체를 멀리하고 보정을 진행해주세요" warning WITH calibration guidance

7.4 WHEN the user initiates 센서_보정, THEN THE Compass_Level SHALL display figure-8 motion animation AND wait for calibration completion

7.5 IF the device is tilted beyond 90 degrees, THEN THE Compass_Level SHALL pause measurement AND display "휴대폰을 평평하게 들어주세요" guidance

7.6 THE Compass_Level SHALL NOT display error messages OR warnings that block the measurement UI completely

### 요구사항 8

**사용자 스토리:** 사용자로서, 나는 화면 켜짐 유지 옵션을 선택하고 싶다, 장시간 측정 작업 중 화면이 자동으로 꺼지지 않도록 하기 위해.

#### 수락 기준

8.1 WHERE 화면_켜짐_유지 option is available, WHEN the user toggles the option ON, THEN THE Compass_Level SHALL prevent the screen from auto-locking

8.2 WHERE 화면_켜짐_유지 is enabled, THE Compass_Level SHALL ALWAYS keep the screen active WHILE the app is in foreground

8.3 WHEN the user toggles 화면_켜짐_유지 OFF, THEN THE Compass_Level SHALL restore default iOS auto-lock behavior

8.4 WHEN the app enters background, THEN THE Compass_Level SHALL release the screen wake lock regardless of 화면_켜짐_유지 setting

8.5 THE Compass_Level SHALL persist the 화면_켜짐_유지 preference in UserDefaults for future app launches
