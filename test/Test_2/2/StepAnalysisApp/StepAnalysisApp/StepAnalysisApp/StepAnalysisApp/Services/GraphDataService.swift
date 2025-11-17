import Foundation
import Charts

struct ChartDataPoint: Identifiable {
    let id = UUID()
    let timeOffset: TimeInterval  // Seconds from session start
    let stepCount: Int32
    let speed: Double
    let stride: Double
    let timestamp: Date
    
    var formattedTime: String {
        let minutes = Int(timeOffset) / 60
        let seconds = Int(timeOffset) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

@MainActor
class GraphDataService: ObservableObject {
    @Published var stepCountData: [ChartDataPoint] = []
    @Published var speedData: [ChartDataPoint] = []
    @Published var strideData: [ChartDataPoint] = []
    
    private let stepDataRepository: StepDataRepository
    private let maxDataPoints = 300  // Limit data points for performance
    
    init(stepDataRepository: StepDataRepository = StepDataRepository()) {
        self.stepDataRepository = stepDataRepository
    }
    
    func updateRealTimeData(from sessionService: SessionService) {
        guard let session = sessionService.currentSession,
              sessionService.isRunning else { return }
        
        let currentTime = sessionService.sessionDuration
        let stepCount = Int32(sessionService.currentStepCount)
        let speed = sessionService.currentSpeed
        let stride = sessionService.currentStride
        
        let dataPoint = ChartDataPoint(
            timeOffset: currentTime,
            stepCount: stepCount,
            speed: speed,
            stride: stride,
            timestamp: Date()
        )
        
        addDataPoint(dataPoint)
    }
    
    func loadSessionData(for session: WalkingSession) {
        let stepDataArray = stepDataRepository.fetchStepDataForChart(for: session, sampleInterval: 2.0)
        
        stepCountData.removeAll()
        speedData.removeAll()
        strideData.removeAll()
        
        for stepData in stepDataArray {
            let dataPoint = ChartDataPoint(
                timeOffset: stepData.timeFromStart,
                stepCount: stepData.stepCount,
                speed: stepData.currentSpeed,
                stride: stepData.currentStride,
                timestamp: stepData.timestamp
            )
            
            stepCountData.append(dataPoint)
            speedData.append(dataPoint)
            strideData.append(dataPoint)
        }
    }
    
    func clearData() {
        stepCountData.removeAll()
        speedData.removeAll()
        strideData.removeAll()
    }
    
    private func addDataPoint(_ point: ChartDataPoint) {
        stepCountData.append(point)
        speedData.append(point)
        strideData.append(point)
        
        // Limit data points for performance
        if stepCountData.count > maxDataPoints {
            let removeCount = stepCountData.count - maxDataPoints
            stepCountData.removeFirst(removeCount)
            speedData.removeFirst(removeCount)
            strideData.removeFirst(removeCount)
        }
    }
    
    // Chart configuration helpers
    var stepCountChartData: [ChartDataPoint] {
        return stepCountData
    }
    
    var speedChartData: [ChartDataPoint] {
        return speedData.filter { $0.speed > 0 }  // Only show when moving
    }
    
    var strideChartData: [ChartDataPoint] {
        return strideData.filter { $0.stride > 0 }  // Only show when valid stride
    }
    
    var xAxisDomain: ClosedRange<TimeInterval> {
        guard !stepCountData.isEmpty else { return 0...60 }
        let minTime = stepCountData.first?.timeOffset ?? 0
        let maxTime = max(stepCountData.last?.timeOffset ?? 60, 60)
        return minTime...maxTime
    }
    
    var stepCountYDomain: ClosedRange<Int> {
        guard !stepCountData.isEmpty else { return 0...100 }
        let maxSteps = stepCountData.map { Int($0.stepCount) }.max() ?? 100
        return 0...max(maxSteps + 50, 100)
    }
    
    var speedYDomain: ClosedRange<Double> {
        guard !speedData.isEmpty else { return 0...10 }
        let maxSpeed = speedData.map { $0.speed }.max() ?? 10
        return 0...max(maxSpeed + 2, 10)
    }
    
    var strideYDomain: ClosedRange<Double> {
        guard !strideData.isEmpty else { return 40...120 }
        let speeds = strideData.map { $0.stride }
        let minStride = speeds.min() ?? 40
        let maxStride = speeds.max() ?? 120
        let padding = (maxStride - minStride) * 0.1
        return max(minStride - padding, 0)...(maxStride + padding)
    }
    
    // Summary statistics
    var averageSpeed: Double {
        let validSpeeds = speedData.compactMap { $0.speed > 0 ? $0.speed : nil }
        guard !validSpeeds.isEmpty else { return 0 }
        return validSpeeds.reduce(0, +) / Double(validSpeeds.count)
    }
    
    var averageStride: Double {
        let validStrides = strideData.compactMap { $0.stride > 0 ? $0.stride : nil }
        guard !validStrides.isEmpty else { return 0 }
        return validStrides.reduce(0, +) / Double(validStrides.count)
    }
    
    var maxSpeed: Double {
        return speedData.map { $0.speed }.max() ?? 0
    }
    
    var totalSteps: Int32 {
        return stepCountData.last?.stepCount ?? 0
    }
}