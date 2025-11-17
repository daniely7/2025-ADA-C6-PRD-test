# 요구사항 문서

## 소개

걷기 분석 앱은 산책러, 러너, 다이어트 중인 사용자를 위한 iOS 애플리케이션으로, 야외에서 걸을 때 실시간으로 걸음수, 속도, 보폭을 그래프로 표시하여 페이스 변화를 즉시 체감할 수 있게 합니다. 기존 Health 앱의 정보 과부하 문제를 해결하기 위해, 핵심 3대 지표만 큰 폰트와 실시간 그래프로 표시하여 운동 중 한 손으로 빠르게 확인할 수 있도록 설계되었습니다.

본 앱은 GPS 없이도 CoreMotion 센서 기반으로 정확한 데이터를 제공하여 오프라인 환경(공원, 산책로)에서도 사용 가능합니다. 걸음마다 그래프가 실시간으로 움직여 "내가 지금 빨라지고 있다"는 즉시성을 체감할 수 있으며, 운동 종료 시 자동으로 세션 데이터를 저장하여 나중에 확인할 수 있습니다.

기술 컨텍스트: iOS 17.0+, SwiftUI, CoreMotion (센서 측정), SwiftData (데이터 저장), MVVM 아키텍처. 핵심 방법론은 "실시간성 최우선"으로, 0.5초 이내 센서 활성화와 걸음마다 즉시 그래프 업데이트를 보장합니다.

## 용어집

- **걷기_분석_앱**: 걸음수, 속도, 보폭을 실시간으로 측정하고 그래프로 시각화하는 iOS 애플리케이션 시스템
- **3대_핵심_지표**: 걸음수 (steps), 속도 (km/h), 보폭 (cm) - 앱이 표시하는 유일한 측정 데이터
- **CoreMotion**: Apple의 센서 프레임워크로 걸음수, 속도, 보폭을 측정하는 데 사용
- **SwiftData**: iOS 17+에서 제공하는 데이터 영속화 프레임워크로 세션 데이터 저장에 사용
- **세션**: 시작 버튼 탭부터 종료 버튼 탭까지의 운동 기록 단위
- **실시간_그래프**: 걸음마다 업데이트되는 라인 차트로 페이스 변화를 시각적으로 표시
- **센서_활성화**: CoreMotion API를 통해 걸음수, 속도, 보폭 데이터 수집을 시작하는 동작
- **페이스**: 사용자의 걷기 속도 및 리듬 (속도와 보폭의 조합)
- **요약_화면**: 운동 종료 후 표시되는 총 걸음수, 평균 속도, 평균 보폭 통계 화면

## 요구사항

### 요구사항 1: 실시간 걷기 측정

**사용자 스토리:** 산책러로서, 나는 복잡한 설정 없이 즉시 걸음수, 속도, 보폭 측정을 시작하고 싶다, 운동을 빠르게 시작하기 위해.

#### 수락 기준

1.1 WHEN the user taps the start button, THEN THE 걷기_분석_앱 SHALL activate CoreMotion sensors WITHIN 500ms

1.2 WHEN CoreMotion sensors are activated, THEN THE 걷기_분석_앱 SHALL begin collecting step count, speed, AND stride length data

1.3 WHILE Motion & Fitness permission is granted, THE 걷기_분석_앱 SHALL maintain continuous sensor data collection EVERY step

1.4 IF Motion & Fitness permission is denied, THEN THE 걷기_분석_앱 SHALL display a permission request alert with settings deeplink. OTHERWISE, THE 걷기_분석_앱 SHALL proceed to measurement screen

1.5 THE 걷기_분석_앱 SHALL NOT require GPS or network connectivity for sensor operation

1.6 WHEN the user taps the pause button, THEN THE 걷기_분석_앱 SHALL suspend sensor data collection AND preserve current session data

1.7 WHEN the user taps the resume button after pausing, THEN THE 걷기_분석_앱 SHALL resume sensor data collection AND continue the current session

1.8 THE 걷기_분석_앱 SHALL ALWAYS apply sensor data filtering to maintain accuracy above baseline thresholds

### 요구사항 2: 3대 핵심 지표 표시

**사용자 스토리:** 운동 중인 사용자로서, 나는 걸음수, 속도, 보폭만 큰 폰트로 확인하고 싶다, 정보 과부하 없이 핵심 데이터만 빠르게 보기 위해.

#### 수락 기준

2.1 WHEN the measurement screen is displayed, THEN THE 걷기_분석_앱 SHALL show step count, speed, AND stride length at the top of the screen

2.2 THE 걷기_분석_앱 SHALL ALWAYS display the 3대_핵심_지표 using SF Pro Display Bold font at 36pt size

2.3 WHEN a new step is detected, THEN THE 걷기_분석_앱 SHALL update the step count display in real-time WITHIN 100ms

2.4 WHEN speed or stride length changes, THEN THE 걷기_분석_앱 SHALL update the corresponding metric display in real-time WITHIN 100ms

2.5 THE 걷기_분석_앱 SHALL NOT display heart rate, calories, GPS route, altitude, OR any metrics other than the 3대_핵심_지표

2.6 WHILE measurement is active, THE 걷기_분석_앱 SHALL maintain clear visual hierarchy with metrics as the primary focus

2.7 THE 걷기_분석_앱 SHALL ALWAYS display speed in km/h units AND stride length in cm units

### 요구사항 3: 실시간 그래프 표시

**사용자 스토리:** 사용자로서, 나는 걸음마다 그래프가 실시간으로 움직이는 것을 보고 싶다, 페이스 변화를 시각적으로 즉시 체감하기 위해.

#### 수락 기준

3.1 WHEN a new step is detected, THEN THE 걷기_분석_앱 SHALL add a new data point to the 실시간_그래프 WITHIN 100ms

3.2 WHILE measurement is active, THE 걷기_분석_앱 SHALL display the graph in the center area of the screen with smooth line chart rendering

3.3 THE 걷기_분석_앱 SHALL ALWAYS render the graph from left (past) to right (current) with time progression

3.4 THE 걷기_분석_앱 SHALL ALWAYS use a blue-colored smooth curve line style for the graph

3.5 WHEN the graph is updated, THEN THE 걷기_분석_앱 SHALL visually indicate pace changes through line slope variations

3.6 WHILE the measurement session continues, THE 걷기_분석_앱 SHALL continuously extend the graph timeline to accommodate new data points

3.7 THE 걷기_분석_앱 SHALL NOT display multiple graph lines OR overlay other data visualizations that could obscure the primary pace graph

3.8 WHERE the user scrolls the graph, THE 걷기_분석_앱 MAY allow viewing past data points while maintaining auto-scroll to current time

### 요구사항 4: 세션 요약 및 저장

**사용자 스토리:** 사용자로서, 나는 운동 종료 시 총 걸음수, 평균 속도, 평균 보폭을 자동으로 저장하고 싶다, 나중에 운동 기록을 확인하기 위해.

#### 수락 기준

4.1 WHEN the user taps the stop button, THEN THE 걷기_분석_앱 SHALL display a summary screen with total step count, average speed, AND average stride length

4.2 WHEN the summary screen is displayed, THEN THE 걷기_분석_앱 SHALL automatically save the session data to SwiftData WITHIN 1 second

4.3 THE 걷기_분석_앱 SHALL ALWAYS save the session start time, end time, total steps, average speed, average stride length, AND graph data points

4.4 WHEN session data is saved, THEN THE 걷기_분석_앱 SHALL include the complete 실시간_그래프 data for future retrieval

4.5 THE 걷기_분석_앱 SHALL NOT require user confirmation OR manual action to save session data

4.6 IF data save fails, THEN THE 걷기_분석_앱 SHALL display an error message "데이터 저장에 실패했습니다. 다시 시도해주세요." AND retry once. OTHERWISE, THE 걷기_분석_앱 SHALL proceed to the home screen

4.7 WHEN the user navigates to the history view, THEN THE 걷기_분석_앱 SHALL retrieve AND display all saved sessions from SwiftData in descending chronological order

4.8 WHERE the user has not completed any sessions, WHEN the user taps the history button, THEN THE 걷기_분석_앱 SHALL display "아직 기록이 없습니다. 첫 운동을 시작해보세요!" with a start button

### 요구사항 5: 운동 제어 인터페이스

**사용자 스토리:** 운동 중인 사용자로서, 나는 한 손으로 쉽게 시작, 일시정지, 종료 버튼을 조작하고 싶다, 야외에서 스마트폰을 한 손으로 들고 걸으면서 사용하기 위해.

#### 수락 기준

5.1 WHEN the home screen is displayed, THEN THE 걷기_분석_앱 SHALL show a large start button in the center of the screen

5.2 THE 걷기_분석_앱 SHALL ALWAYS position start buttons to be easily tappable with one-handed thumb operation

5.3 WHILE measurement is active, THE 걷기_분석_앱 SHALL display pause AND stop buttons at the bottom of the screen with sufficient size AND spacing to prevent accidental taps

5.4 WHEN any control button is tapped, THEN THE 걷기_분석_앱 SHALL provide immediate visual feedback WITHIN 50ms

5.5 THE 걷기_분석_앱 SHALL NOT require multi-step confirmations OR complex gestures for primary controls

5.6 THE 걷기_분석_앱 SHALL ALWAYS maintain button visibility AND accessibility regardless of screen brightness OR outdoor lighting conditions

### 요구사항 6: 백그라운드 및 에러 처리

**사용자 스토리:** 사용자로서, 나는 앱이 백그라운드로 전환되거나 오류 발생 시 적절히 처리되기를 원한다, 세션 데이터 손실 없이 안정적으로 사용하기 위해.

#### 수락 기준

6.1 WHEN the app transitions to background during an active measurement session, THEN THE 걷기_분석_앱 SHALL automatically pause sensor data collection

6.2 WHEN the user returns to the app from background, THEN THE 걷기_분석_앱 SHALL display a resume prompt to continue the paused session

6.3 IF the app is force-terminated during an active session, THEN THE 걷기_분석_앱 SHALL save the current session data up to the last recorded step. OTHERWISE, THE 걷기_분석_앱 SHALL continue normal operation

6.4 IF CoreMotion sensor activation fails, THEN THE 걷기_분석_앱 SHALL display "센서를 활성화할 수 없습니다. 기기를 재시작해주세요." AND prevent measurement start. OTHERWISE, THE 걷기_분석_앱 SHALL proceed normally

6.5 THE 걷기_분석_앱 SHALL NOT continue sensor data collection WHILE running in background mode to conserve battery

6.6 WHILE measurement is paused due to background transition, THE 걷기_분석_앱 SHALL preserve all session data including elapsed time, step count, AND graph history

6.7 WHERE automatic data deletion is enabled, THE 걷기_분석_앱 MAY delete session records older than 30 days from SwiftData storage

### 요구사항 7: 데이터 관리 및 프라이버시

**사용자 스토리:** 사용자로서, 나는 저장된 운동 기록을 관리하고 프라이버시를 보호받고 싶다, 데이터 주권과 저장 공간을 통제하기 위해.

#### 수락 기준

7.1 THE 걷기_분석_앱 SHALL ALWAYS store session data locally on device using SwiftData WITHOUT transmitting to external servers

7.2 THE 걷기_분석_앱 SHALL NOT collect location data, heart rate, personal identifiers, OR any data beyond step count, speed, stride length, AND timestamps

7.3 WHEN the user selects a saved session for deletion, THEN THE 걷기_분석_앱 SHALL remove the session AND associated graph data from SwiftData permanently

7.4 WHERE auto-delete is configured, WHEN a session exceeds the retention period (default 30 days), THEN THE 걷기_분석_앱 SHALL automatically delete the session from storage

7.5 THE 걷기_분석_앱 SHALL ALWAYS allow users to configure the auto-delete retention period through settings

7.6 THE 걷기_분석_앱 SHALL NOT share, export, OR sync session data to iCloud, social networks, OR third-party services in version 1.0

7.7 WHEN stored session data exceeds storage limits, THEN THE 걷기_분석_앱 SHALL notify the user AND suggest enabling auto-delete OR manually removing old sessions

7.8 THE 걷기_분석_앱 SHALL ALWAYS comply with iOS privacy requirements by declaring Motion & Fitness usage in Info.plist with clear purpose strings
