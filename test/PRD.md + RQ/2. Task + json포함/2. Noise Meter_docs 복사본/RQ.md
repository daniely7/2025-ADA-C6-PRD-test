# 요구사항 문서

## 소개

소음 측정기(Noise Meter)는 iOS 17.0 이상을 대상으로 하는 SwiftUI 기반 앱으로, 현재 공간의 소음 수준을 데시벨 수치와 실시간 그래프로 즉시 보여줍니다. 이 앱은 집중(공부), 녹음, 방송, 수면 등 조용한 환경이 필요한 사용자가 소음을 객관적으로 확인하고 기록할 수 있도록 설계되었습니다.

핵심 기술 컨텍스트는 AVFoundation을 사용한 실시간 오디오 레벨 측정, SwiftUI를 통한 반응형 UI, Core Data를 통한 측정 히스토리 저장입니다. 앱의 특성을 정의하는 핵심 방법론은 "즉시성"으로, 앱 실행 후 3초 이내에 데시벨 수치를 표시하고, 0.1초마다 실시간으로 업데이트합니다.

## 용어집

- **소음_측정기**: 마이크를 통해 주변 소음을 측정하고 데시벨 수치와 그래프로 표시하는 iOS 앱 시스템
- **데시벨(dB)**: 소리의 크기를 나타내는 단위로, 0dB은 인간이 들을 수 있는 가장 작은 소리, 120dB 이상은 청각 손상을 일으킬 수 있는 수준
- **AVAudioRecorder**: iOS에서 오디오 입력 장치(마이크)로부터 오디오를 녹음하는 클래스
- **AVAudioEngine**: 실시간 오디오 처리를 위한 iOS 프레임워크 컴포넌트
- **측정_세션**: 사용자가 측정 시작부터 종료까지 한 번의 연속된 측정 기록 (시작 시간, 종료 시간, 최대/최소/평균 dB 포함)
- **실시간_그래프**: 최근 10초간의 데시벨 수치를 시간 순서대로 시각화한 라인 차트
- **히스토리**: 과거 측정 세션들의 기록을 시간 순서대로 저장하고 조회할 수 있는 데이터 저장소

## 요구사항

### 요구사항 1

**사용자 스토리:** 사용자로서, 나는 앱을 실행하면 즉시 현재 소음 수준을 확인하고 싶다, 빠르게 객관적인 데이터를 얻기 위해.

#### 수락 기준

1.1 WHEN the user launches the app, THEN THE 소음_측정기 SHALL request microphone permission IF not already granted

1.2 WHEN microphone permission is granted, THEN THE 소음_측정기 SHALL activate the microphone AND display the current decibel value WITHIN 3 seconds

1.3 WHILE measurement is active, THE 소음_측정기 SHALL update the decibel value EVERY 0.1 seconds

1.4 THE 소음_측정기 SHALL display the decibel value using 72pt font for clear readability

1.5 WHEN the decibel value is between 0-40dB, THEN THE 소음_측정기 SHALL display it in green color (#34C759)

1.6 WHEN the decibel value is between 40-70dB, THEN THE 소음_측정기 SHALL display it in yellow color (#FFCC00)

1.7 WHEN the decibel value is above 70dB, THEN THE 소음_측정기 SHALL display it in red color (#FF3B30)

1.8 IF microphone permission is denied, THEN THE 소음_측정기 SHALL display a message explaining the need for permission AND provide a deeplink to Settings. OTHERWISE, THE 소음_측정기 SHALL proceed with measurement

### 요구사항 2

**사용자 스토리:** 사용자로서, 나는 소음 변화를 실시간 그래프로 보고 싶다, 순간적인 소음 피크를 시각적으로 확인하기 위해.

#### 수락 기준

2.1 WHEN measurement starts, THEN THE 소음_측정기 SHALL display a real-time line chart showing decibel values over time

2.2 WHILE measurement is active, THE 소음_측정기 SHALL update the graph EVERY 0.1 seconds with new data points

2.3 THE 소음_측정기 SHALL display only the most recent 10 seconds of data in the graph

2.4 WHEN new data arrives AND the 10-second window is full, THEN THE 소음_측정기 SHALL remove the oldest data point AND add the new data point to the right

2.5 THE 소음_측정기 SHALL set the Y-axis range of the graph from 0dB to 120dB

2.6 WHILE the graph is displaying, THE 소음_측정기 SHALL scroll the data from right to left to simulate real-time progression

2.7 THE 소음_측정기 SHALL use a line chart with smooth curves to connect data points

### 요구사항 3

**사용자 스토리:** 사용자로서, 나는 측정 세션의 최대/최소/평균값을 자동으로 기록하고 싶다, 시간대별 소음 수준을 비교하기 위해.

#### 수락 기준

3.1 WHILE measurement is active, THE 소음_측정기 SHALL continuously calculate the maximum, minimum, AND average decibel values

3.2 THE 소음_측정기 SHALL display the current maximum, minimum, AND average values in real-time on the measurement screen

3.3 WHEN the user stops measurement, THEN THE 소음_측정기 SHALL save the measurement session to Core Data WITHIN 1 second

3.4 WHEN saving a measurement session, THE 소음_측정기 SHALL store the start time, end time, duration, maximum dB, minimum dB, AND average dB

3.5 THE 소음_측정기 SHALL assign a unique identifier to each measurement session

3.6 THE 소음_측정기 SHALL allow users to view past measurement sessions in a history screen

3.7 WHEN the user accesses the history screen, THEN THE 소음_측정기 SHALL display all saved sessions sorted by date (most recent first)

### 요구사항 4

**사용자 스토리:** 사용자로서, 나는 측정을 시작하고 중지할 수 있어야 한다, 특정 구간만 측정하고 싶을 때를 위해.

#### 수락 기준

4.1 THE 소음_측정기 SHALL provide a visible stop button during measurement

4.2 WHEN the user taps the stop button, THEN THE 소음_측정기 SHALL stop the measurement AND deactivate the microphone WITHIN 0.5 seconds

4.3 WHEN measurement is stopped, THEN THE 소음_측정기 SHALL display the final statistics (max, min, average) AND prompt the user to save or discard the session

4.4 IF the user chooses to save, THEN THE 소음_측정기 SHALL save the session to Core Data. OTHERWISE, THE 소음_측정기 SHALL discard the session data

4.5 WHEN the user saves a session, THEN THE 소음_측정기 SHALL display a confirmation message AND return to the ready state

4.6 THE 소음_측정기 SHALL provide a restart button to begin a new measurement session after stopping

### 요구사항 5

**사용자 스토리:** 사용자로서, 나는 측정 범위를 벗어난 상황을 알고 싶다, 데이터의 신뢰성을 확인하기 위해.

#### 수락 기준

5.1 WHEN the measured decibel value exceeds 120dB, THEN THE 소음_측정기 SHALL display a warning message "측정 범위 초과 (120dB+)"

5.2 WHEN the measured decibel value is below 10dB, THEN THE 소음_측정기 SHALL display a message "매우 조용함 (< 10dB)"

5.3 WHILE extreme values (< 10dB OR > 120dB) are detected, THE 소음_측정기 SHALL continue to measure AND display the value

5.4 THE 소음_측정기 SHALL NOT disable measurement when extreme values are detected

### 요구사항 6

**사용자 스토리:** 사용자로서, 나는 저장된 측정 기록을 관리하고 싶다, 불필요한 기록을 제거하고 중요한 기록을 보관하기 위해.

#### 수락 기준

6.1 THE 소음_측정기 SHALL allow users to delete individual measurement sessions from the history screen

6.2 WHEN the user swipes left on a history item, THEN THE 소음_측정기 SHALL display a delete button

6.3 WHEN the user confirms deletion, THEN THE 소음_측정기 SHALL remove the session from Core Data WITHIN 1 second AND update the history list

6.4 THE 소음_측정기 SHALL provide an option to delete all measurement sessions at once

6.5 WHEN the user selects "delete all", THEN THE 소음_측정기 SHALL prompt for confirmation. IF confirmed, THE 소음_측정기 SHALL delete all sessions. OTHERWISE, THE 소음_측정기 SHALL cancel the action

6.6 THE 소음_측정기 SHALL NOT allow recovery of deleted sessions

6.7 WHEN no measurement sessions exist, THEN THE 소음_측정기 SHALL display an empty state message "측정 기록이 없습니다"
