import Foundation
import SwiftUI

@MainActor
class GraphDataService: ObservableObject {
    @Published var realtimeDataPoints: [GraphPoint] = []
    @Published var maxDisplayPoints: Int = 100 // Maximum points to display for performance
    
    private let dataUpdateInterval: TimeInterval = 0.1 // 100ms updates
    private var lastUpdateTime: Date?
    
    struct GraphPoint: Identifiable, Equatable {
        let id = UUID()
        let timestamp: Date
        let stepCount: Int
        let speed: Double // km/h
        let stride: Double // cm
        let timeFromStart: TimeInterval // seconds since session start
        
        // For graph visualization - time in minutes
        var timeInMinutes: Double {
            return timeFromStart / 60.0
        }
    }
    
    // Add new data point for real-time graph
    func addDataPoint(
        timestamp: Date = Date(),
        stepCount: Int,
        speed: Double,
        stride: Double,
        sessionStartTime: Date
    ) {
        // Check if enough time has passed since last update
        if let lastTime = lastUpdateTime,
           timestamp.timeIntervalSince(lastTime) < dataUpdateInterval {
            return
        }
        
        let timeFromStart = timestamp.timeIntervalSince(sessionStartTime)
        
        let newPoint = GraphPoint(
            timestamp: timestamp,
            stepCount: stepCount,
            speed: speed,
            stride: stride,
            timeFromStart: timeFromStart
        )
        
        realtimeDataPoints.append(newPoint)
        lastUpdateTime = timestamp
        
        // Maintain performance by limiting displayed points
        if realtimeDataPoints.count > maxDisplayPoints {
            // Remove older points from the beginning
            let removeCount = realtimeDataPoints.count - maxDisplayPoints
            realtimeDataPoints.removeFirst(removeCount)
        }
    }
    
    // Convert SessionDataPoint array to GraphPoint array
    func convertToGraphPoints(from sessionDataPoints: [SessionDataPoint], sessionStartTime: Date) -> [GraphPoint] {
        return sessionDataPoints.map { dataPoint in
            GraphPoint(
                timestamp: dataPoint.timestamp,
                stepCount: dataPoint.stepCount,
                speed: dataPoint.currentSpeed,
                stride: dataPoint.currentStride,
                timeFromStart: dataPoint.timestamp.timeIntervalSince(sessionStartTime)
            )
        }.sorted { $0.timeFromStart < $1.timeFromStart }
    }
    
    // Reset graph data (for new session)
    func reset() {
        realtimeDataPoints.removeAll()
        lastUpdateTime = nil
    }
    
    // Get speed graph data optimized for display
    func getSpeedGraphData() -> [GraphPoint] {
        return realtimeDataPoints.filter { $0.speed > 0 }
    }
    
    // Get stride graph data optimized for display
    func getStrideGraphData() -> [GraphPoint] {
        return realtimeDataPoints.filter { $0.stride > 0 }
    }
    
    // Get step count progression data
    func getStepProgressionData() -> [GraphPoint] {
        return realtimeDataPoints
    }
    
    // Calculate graph bounds for proper scaling
    func calculateSpeedBounds() -> (min: Double, max: Double) {
        let speeds = realtimeDataPoints.compactMap { $0.speed > 0 ? $0.speed : nil }
        guard !speeds.isEmpty else { return (0, 10) }
        
        let minSpeed = speeds.min() ?? 0
        let maxSpeed = speeds.max() ?? 10
        
        // Add padding for better visualization
        let padding = (maxSpeed - minSpeed) * 0.1
        return (max(0, minSpeed - padding), maxSpeed + padding)
    }
    
    func calculateStrideBounds() -> (min: Double, max: Double) {
        let strides = realtimeDataPoints.compactMap { $0.stride > 0 ? $0.stride : nil }
        guard !strides.isEmpty else { return (0, 100) }
        
        let minStride = strides.min() ?? 0
        let maxStride = strides.max() ?? 100
        
        // Add padding for better visualization
        let padding = (maxStride - minStride) * 0.1
        return (max(0, minStride - padding), maxStride + padding)
    }
    
    func calculateStepBounds() -> (min: Double, max: Double) {
        let steps = realtimeDataPoints.map { Double($0.stepCount) }
        guard !steps.isEmpty else { return (0, 100) }
        
        let minSteps = steps.min() ?? 0
        let maxSteps = steps.max() ?? 100
        
        // Add small padding
        let padding = (maxSteps - minSteps) * 0.05
        return (max(0, minSteps - padding), maxSteps + padding)
    }
    
    // Calculate time bounds (X-axis)
    func calculateTimeBounds() -> (start: Double, end: Double) {
        guard !realtimeDataPoints.isEmpty else { return (0, 5) }
        
        let times = realtimeDataPoints.map { $0.timeInMinutes }
        let startTime = times.min() ?? 0
        let endTime = times.max() ?? 5
        
        return (startTime, max(endTime, startTime + 1)) // At least 1 minute range
    }
    
    // Get latest values for display
    var latestSpeed: Double {
        return realtimeDataPoints.last?.speed ?? 0.0
    }
    
    var latestStride: Double {
        return realtimeDataPoints.last?.stride ?? 0.0
    }
    
    var latestStepCount: Int {
        return realtimeDataPoints.last?.stepCount ?? 0
    }
    
    // Data smoothing for graph visualization
    func getSmoothedSpeedData(windowSize: Int = 5) -> [GraphPoint] {
        guard windowSize > 0 else { return realtimeDataPoints }
        
        return realtimeDataPoints.enumerated().map { index, point in
            let startIndex = max(0, index - windowSize / 2)
            let endIndex = min(realtimeDataPoints.count - 1, index + windowSize / 2)
            
            let windowPoints = Array(realtimeDataPoints[startIndex...endIndex])
            let averageSpeed = windowPoints.reduce(0.0) { $0 + $1.speed } / Double(windowPoints.count)
            
            return GraphPoint(
                timestamp: point.timestamp,
                stepCount: point.stepCount,
                speed: averageSpeed,
                stride: point.stride,
                timeFromStart: point.timeFromStart
            )
        }
    }
    
    // Pace analysis helpers
    func calculatePaceChange() -> PaceChange {
        guard realtimeDataPoints.count >= 10 else { return .stable }
        
        let recent = Array(realtimeDataPoints.suffix(5))
        let previous = Array(realtimeDataPoints.dropLast(5).suffix(5))
        
        let recentAverage = recent.reduce(0.0) { $0 + $1.speed } / Double(recent.count)
        let previousAverage = previous.reduce(0.0) { $0 + $1.speed } / Double(previous.count)
        
        let changePercent = ((recentAverage - previousAverage) / previousAverage) * 100
        
        if changePercent > 5 {
            return .increasing
        } else if changePercent < -5 {
            return .decreasing
        } else {
            return .stable
        }
    }
    
    enum PaceChange {
        case increasing
        case decreasing
        case stable
        
        var description: String {
            switch self {
            case .increasing: return "페이스 증가"
            case .decreasing: return "페이스 감소"
            case .stable: return "안정적"
            }
        }
        
        var color: Color {
            switch self {
            case .increasing: return .green
            case .decreasing: return .orange
            case .stable: return .blue
            }
        }
    }
}