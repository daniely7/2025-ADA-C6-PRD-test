import Foundation
import Combine

/// 실시간 그래프 데이터 관리 서비스
/// Task.md 요구사항: 걸음마다 100ms 이내 그래프 업데이트, JSON 직렬화
class GraphDataService: ObservableObject {
    
    // MARK: - Published Properties
    @Published var graphDataPoints: [GraphDataPoint] = []
    @Published var currentTimeRange: TimeInterval = 60 // 초기 1분 범위
    @Published var autoScroll: Bool = true
    @Published var yAxisRange: (min: Double, max: Double) = (0, 10)
    
    // MARK: - Private Properties
    private var sessionStartTime: Date?
    private let maxDataPointsInMemory = 1000 // 메모리 최적화
    private let updateThrottleInterval: TimeInterval = 0.1 // 100ms
    private var lastUpdateTime: Date = Date()
    
    // MARK: - Initialization
    init() {
        setupGraphDefaults()
    }
    
    private func setupGraphDefaults() {
        graphDataPoints.removeAll()
        resetYAxisRange()
    }
    
    // MARK: - Session Management
    
    /// 새 세션 시작 - 그래프 초기화
    func startNewSession() {
        sessionStartTime = Date()
        graphDataPoints.removeAll()
        resetYAxisRange()
        autoScroll = true
        
        print("GraphDataService: 새 세션 시작")
    }
    
    /// 세션 종료 - 최종 그래프 데이터 반환
    func endSession() -> [GraphDataPoint] {
        autoScroll = false
        let finalGraphData = graphDataPoints
        
        print("GraphDataService: 세션 종료, 총 데이터 포인트: \(finalGraphData.count)")
        return finalGraphData
    }
    
    /// 세션 일시정지
    func pauseSession() {
        autoScroll = false
        print("GraphDataService: 세션 일시정지")
    }
    
    /// 세션 재개
    func resumeSession() {
        autoScroll = true
        print("GraphDataService: 세션 재개")
    }
    
    // MARK: - Real-time Data Updates
    
    /// 새로운 실시간 데이터 추가 (100ms 이내 업데이트 보장)
    func addRealtimeData(_ data: RealtimeData) {
        let now = Date()
        
        // 100ms 스로틀링 적용
        if now.timeIntervalSince(lastUpdateTime) < updateThrottleInterval {
            return
        }
        
        guard let startTime = sessionStartTime else {
            print("GraphDataService: 세션이 시작되지 않았습니다.")
            return
        }
        
        // RealtimeData를 GraphDataPoint로 변환
        let graphPoint = GraphDataPoint(
            timestamp: data.timestamp,
            elapsedTime: data.elapsedTime(from: startTime),
            speed: data.currentSpeed,
            stepCount: data.stepCount,
            strideLength: data.strideLength,
            isValid: data.isValid
        )
        
        // 메인 스레드에서 UI 업데이트
        DispatchQueue.main.async { [weak self] in
            self?.addGraphDataPoint(graphPoint)
            self?.lastUpdateTime = now
        }
    }
    
    /// DataPoint에서 그래프 데이터 생성 (저장된 세션 복원 시 사용)
    func addDataPoint(_ dataPoint: DataPoint, sessionStartTime startTime: Date) {
        let elapsedTime = dataPoint.timestamp.timeIntervalSince(startTime)
        
        let graphPoint = GraphDataPoint(
            timestamp: dataPoint.timestamp,
            elapsedTime: elapsedTime,
            speed: dataPoint.speed,
            stepCount: dataPoint.stepCount,
            strideLength: dataPoint.stride,
            isValid: true
        )
        
        addGraphDataPoint(graphPoint)
    }
    
    private func addGraphDataPoint(_ point: GraphDataPoint) {
        // 유효하지 않은 데이터는 필터링
        guard point.isValid else {
            print("GraphDataService: 유효하지 않은 데이터 포인트 필터링됨")
            return
        }
        
        graphDataPoints.append(point)
        
        // 메모리 최적화: 오래된 데이터 포인트 제거
        if graphDataPoints.count > maxDataPointsInMemory {
            graphDataPoints.removeFirst(graphDataPoints.count - maxDataPointsInMemory)
        }
        
        // Y축 범위 자동 조정
        updateYAxisRange()
        
        // 자동 스크롤이 활성화된 경우 시간 범위 조정
        if autoScroll {
            updateTimeRange()
        }
    }
    
    // MARK: - Graph Scaling & Range Management
    
    /// Y축 범위 자동 조정
    private func updateYAxisRange() {
        guard !graphDataPoints.isEmpty else {
            resetYAxisRange()
            return
        }
        
        let speeds = graphDataPoints.map { $0.speed }
        let minSpeed = speeds.min() ?? 0
        let maxSpeed = speeds.max() ?? 10
        
        // 여백을 위해 10% 패딩 추가
        let padding = (maxSpeed - minSpeed) * 0.1
        let newMin = max(0, minSpeed - padding)
        let newMax = maxSpeed + padding
        
        yAxisRange = (min: newMin, max: max(newMax, newMin + 1.0))
    }
    
    /// Y축 범위 초기화
    private func resetYAxisRange() {
        yAxisRange = (min: 0, max: 10)
    }
    
    /// 시간 범위 자동 조정 (자동 스크롤)
    private func updateTimeRange() {
        guard let latestPoint = graphDataPoints.last else { return }
        
        // 최근 1분간의 데이터를 표시하도록 조정
        if latestPoint.elapsedTime > currentTimeRange {
            currentTimeRange = latestPoint.elapsedTime + 10 // 10초 여유분
        }
    }
    
    /// 수동으로 시간 범위 설정
    func setTimeRange(start: TimeInterval, duration: TimeInterval) {
        currentTimeRange = duration
        autoScroll = false
    }
    
    /// 자동 스크롤 활성화/비활성화
    func setAutoScroll(enabled: Bool) {
        autoScroll = enabled
        if enabled {
            updateTimeRange()
        }
    }
    
    // MARK: - Data Access & Filtering
    
    /// 현재 시간 범위 내의 데이터 포인트 반환
    func getVisibleDataPoints() -> [GraphDataPoint] {
        guard !graphDataPoints.isEmpty else { return [] }
        
        if autoScroll {
            // 자동 스크롤: 최근 데이터 기준으로 필터링
            let latestTime = graphDataPoints.last?.elapsedTime ?? 0
            let startTime = max(0, latestTime - currentTimeRange)
            
            return graphDataPoints.filter { point in
                point.elapsedTime >= startTime && point.elapsedTime <= latestTime
            }
        } else {
            // 수동 스크롤: 전체 데이터 반환 (UI에서 스크롤 처리)
            return graphDataPoints
        }
    }
    
    /// 특정 시간 범위의 데이터 포인트 반환
    func getDataPoints(from startTime: TimeInterval, to endTime: TimeInterval) -> [GraphDataPoint] {
        return graphDataPoints.filter { point in
            point.elapsedTime >= startTime && point.elapsedTime <= endTime
        }
    }
    
    /// 현재 그래프의 통계 정보
    func getCurrentGraphStatistics() -> GraphStatistics {
        let visiblePoints = getVisibleDataPoints()
        
        guard !visiblePoints.isEmpty else {
            return GraphStatistics(
                dataPointCount: 0,
                timeSpan: 0,
                averageSpeed: 0,
                maxSpeed: 0,
                minSpeed: 0,
                speedVariability: 0
            )
        }
        
        let speeds = visiblePoints.map { $0.speed }
        let timeSpan = (visiblePoints.last?.elapsedTime ?? 0) - (visiblePoints.first?.elapsedTime ?? 0)
        
        return GraphStatistics(
            dataPointCount: visiblePoints.count,
            timeSpan: timeSpan,
            averageSpeed: speeds.reduce(0, +) / Double(speeds.count),
            maxSpeed: speeds.max() ?? 0,
            minSpeed: speeds.min() ?? 0,
            speedVariability: calculateStandardDeviation(speeds)
        )
    }
    
    // MARK: - Data Persistence (JSON)
    
    /// 그래프 데이터를 JSON Data로 직렬화
    func exportGraphDataAsJSON() -> Data? {
        let exportData = GraphExportData(
            sessionStartTime: sessionStartTime ?? Date(),
            dataPoints: graphDataPoints,
            statistics: getCurrentGraphStatistics()
        )
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        do {
            let jsonData = try encoder.encode(exportData)
            print("GraphDataService: 그래프 데이터 JSON 직렬화 성공 (\(graphDataPoints.count) 포인트)")
            return jsonData
        } catch {
            print("GraphDataService: JSON 직렬화 실패 - \(error.localizedDescription)")
            return nil
        }
    }
    
    /// JSON Data에서 그래프 데이터 복원
    func importGraphDataFromJSON(_ jsonData: Data) -> Bool {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        do {
            let exportData = try decoder.decode(GraphExportData.self, from: jsonData)
            
            DispatchQueue.main.async { [weak self] in
                self?.sessionStartTime = exportData.sessionStartTime
                self?.graphDataPoints = exportData.dataPoints
                self?.updateYAxisRange()
                self?.updateTimeRange()
            }
            
            print("GraphDataService: 그래프 데이터 JSON 복원 성공 (\(exportData.dataPoints.count) 포인트)")
            return true
        } catch {
            print("GraphDataService: JSON 복원 실패 - \(error.localizedDescription)")
            return false
        }
    }
    
    // MARK: - Utility Functions
    
    /// 표준편차 계산
    private func calculateStandardDeviation(_ values: [Double]) -> Double {
        guard values.count > 1 else { return 0 }
        
        let mean = values.reduce(0, +) / Double(values.count)
        let squaredDifferences = values.map { pow($0 - mean, 2) }
        let variance = squaredDifferences.reduce(0, +) / Double(values.count - 1)
        
        return sqrt(variance)
    }
    
    /// 그래프 데이터 초기화
    func clearGraphData() {
        graphDataPoints.removeAll()
        resetYAxisRange()
        currentTimeRange = 60
        autoScroll = true
        sessionStartTime = nil
    }
}

// MARK: - Data Structures

/// 그래프 표시용 데이터 포인트
struct GraphDataPoint: Codable, Identifiable {
    let id = UUID()
    let timestamp: Date
    let elapsedTime: TimeInterval // 세션 시작 기준 경과 시간(초)
    let speed: Double // km/h
    let stepCount: Int // 누적 걸음수
    let strideLength: Double // cm
    let isValid: Bool
    
    /// 그래프 X축 값 (분 단위)
    var xValue: Double {
        return elapsedTime / 60.0
    }
    
    /// 그래프 Y축 값 (속도)
    var yValue: Double {
        return speed
    }
}

/// 그래프 통계 정보
struct GraphStatistics: Codable {
    let dataPointCount: Int
    let timeSpan: TimeInterval // 초
    let averageSpeed: Double
    let maxSpeed: Double
    let minSpeed: Double
    let speedVariability: Double // 표준편차
    
    /// 포맷된 시간 범위 문자열
    var formattedTimeSpan: String {
        let minutes = Int(timeSpan) / 60
        let seconds = Int(timeSpan) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

/// JSON 내보내기용 데이터 구조
struct GraphExportData: Codable {
    let sessionStartTime: Date
    let dataPoints: [GraphDataPoint]
    let statistics: GraphStatistics
    let exportedAt: Date
    
    init(sessionStartTime: Date, dataPoints: [GraphDataPoint], statistics: GraphStatistics) {
        self.sessionStartTime = sessionStartTime
        self.dataPoints = dataPoints
        self.statistics = statistics
        self.exportedAt = Date()
    }
}