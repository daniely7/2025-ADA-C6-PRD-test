//
//  GraphDataService.swift
//  StepAnalysisApp
//
//  Created by AI on 2025-11-16.
//

import Foundation
import Combine

struct ChartDataPoint {
    let x: Double // 시간 (초 단위)
    let y: Double // 속도 (km/h)
    let timestamp: Date
}

class GraphDataService: ObservableObject {
    
    // MARK: - Published Properties
    @Published var realTimeDataPoints: [ChartDataPoint] = []
    @Published var smoothedDataPoints: [ChartDataPoint] = []
    @Published var currentTimeRange: Double = 60.0 // 60초 범위
    
    // MARK: - Private Properties
    private var allDataPoints: [ChartDataPoint] = []
    private var sessionStartTime: Date?
    private var smoothingWindow: Int = 3 // 스무딩을 위한 윈도우 크기
    
    // MARK: - Constants
    private let maxDataPoints = 500 // 메모리 관리를 위한 최대 데이터 포인트
    private let updateInterval: Double = 0.1 // 100ms
    
    // MARK: - Session Management
    func startNewSession() {
        sessionStartTime = Date()
        allDataPoints.removeAll()
        realTimeDataPoints.removeAll()
        smoothedDataPoints.removeAll()
    }
    
    func endSession() {
        sessionStartTime = nil
    }
    
    // MARK: - Data Point Management
    func addDataPoint(motionData: MotionData) {
        guard let startTime = sessionStartTime else { return }
        
        let timeElapsed = motionData.timestamp.timeIntervalSince(startTime)
        let dataPoint = ChartDataPoint(
            x: timeElapsed,
            y: motionData.speed,
            timestamp: motionData.timestamp
        )
        
        // 데이터 포인트 추가
        allDataPoints.append(dataPoint)
        
        // 메모리 관리: 오래된 데이터 포인트 제거
        if allDataPoints.count > maxDataPoints {
            allDataPoints.removeFirst(allDataPoints.count - maxDataPoints)
        }
        
        // 실시간 데이터 업데이트
        updateRealTimeData()
        
        // 스무딩된 데이터 업데이트
        updateSmoothedData()
    }
    
    // MARK: - Real-time Data Processing
    private func updateRealTimeData() {
        guard let currentTime = allDataPoints.last?.x else { return }
        
        // 현재 시간 범위 내의 데이터만 표시
        let visibleStartTime = max(0, currentTime - currentTimeRange)
        
        realTimeDataPoints = allDataPoints.filter { dataPoint in
            dataPoint.x >= visibleStartTime && dataPoint.x <= currentTime
        }
        
        // 시간 범위 동적 조정 (데이터가 많아지면 범위 확장)
        adjustTimeRange()
    }
    
    private func adjustTimeRange() {
        guard let sessionStart = sessionStartTime else { return }
        
        let sessionDuration = Date().timeIntervalSince(sessionStart)
        
        // 세션 시간에 따라 표시 범위 조정
        if sessionDuration > 300 { // 5분 이상
            currentTimeRange = 180.0 // 3분 범위
        } else if sessionDuration > 120 { // 2분 이상
            currentTimeRange = 120.0 // 2분 범위
        } else {
            currentTimeRange = 60.0 // 1분 범위
        }
    }
    
    // MARK: - Data Smoothing
    private func updateSmoothedData() {
        guard allDataPoints.count >= smoothingWindow else {
            smoothedDataPoints = allDataPoints
            return
        }
        
        var smoothed: [ChartDataPoint] = []
        
        for i in 0..<allDataPoints.count {
            let windowStart = max(0, i - smoothingWindow / 2)
            let windowEnd = min(allDataPoints.count - 1, i + smoothingWindow / 2)
            
            let windowData = Array(allDataPoints[windowStart...windowEnd])
            let averageY = windowData.reduce(0.0) { total, point in
                total + point.y
            } / Double(windowData.count)
            
            let originalPoint = allDataPoints[i]
            let smoothedPoint = ChartDataPoint(
                x: originalPoint.x,
                y: averageY,
                timestamp: originalPoint.timestamp
            )
            
            smoothed.append(smoothedPoint)
        }
        
        // 현재 시간 범위 내의 스무딩된 데이터만 표시
        if let currentTime = smoothed.last?.x {
            let visibleStartTime = max(0, currentTime - currentTimeRange)
            
            smoothedDataPoints = smoothed.filter { dataPoint in
                dataPoint.x >= visibleStartTime && dataPoint.x <= currentTime
            }
        } else {
            smoothedDataPoints = smoothed
        }
    }
    
    // MARK: - Data Export
    func getSessionGraphData() -> [ChartDataPoint] {
        return allDataPoints
    }
    
    func getDataForTimeRange(from startTime: Double, to endTime: Double) -> [ChartDataPoint] {
        return allDataPoints.filter { dataPoint in
            dataPoint.x >= startTime && dataPoint.x <= endTime
        }
    }
    
    // MARK: - Chart Configuration
    func getChartXRange() -> (min: Double, max: Double) {
        guard !realTimeDataPoints.isEmpty else { return (0, currentTimeRange) }
        
        let minX = realTimeDataPoints.first?.x ?? 0
        let maxX = realTimeDataPoints.last?.x ?? currentTimeRange
        
        return (minX, maxX)
    }
    
    func getChartYRange() -> (min: Double, max: Double) {
        guard !realTimeDataPoints.isEmpty else { return (0, 10) }
        
        let allYValues = realTimeDataPoints.map { $0.y }
        let minY = max(0, (allYValues.min() ?? 0) - 1) // 최소 0
        let maxY = (allYValues.max() ?? 10) + 2 // 여유 공간
        
        return (minY, maxY)
    }
    
    // MARK: - Utility Methods
    func getCurrentSpeed() -> Double {
        return allDataPoints.last?.y ?? 0.0
    }
    
    func getAverageSpeed() -> Double {
        guard !allDataPoints.isEmpty else { return 0.0 }
        
        let totalSpeed = allDataPoints.reduce(0.0) { total, point in
            total + point.y
        }
        
        return totalSpeed / Double(allDataPoints.count)
    }
    
    func getMaxSpeed() -> Double {
        return allDataPoints.max { $0.y < $1.y }?.y ?? 0.0
    }
    
    func getSpeedTrend() -> SpeedTrend {
        guard allDataPoints.count >= 2 else { return .stable }
        
        let recentCount = min(5, allDataPoints.count)
        let recentPoints = Array(allDataPoints.suffix(recentCount))
        
        let firstSpeed = recentPoints.first?.y ?? 0
        let lastSpeed = recentPoints.last?.y ?? 0
        
        let difference = lastSpeed - firstSpeed
        
        if difference > 0.5 {
            return .increasing
        } else if difference < -0.5 {
            return .decreasing
        } else {
            return .stable
        }
    }
    
    func getDataPointsCount() -> Int {
        return allDataPoints.count
    }
    
    func clearData() {
        allDataPoints.removeAll()
        realTimeDataPoints.removeAll()
        smoothedDataPoints.removeAll()
        sessionStartTime = nil
    }
}

// MARK: - Supporting Types
enum SpeedTrend {
    case increasing
    case decreasing
    case stable
    
    var description: String {
        switch self {
        case .increasing:
            return "속도 증가"
        case .decreasing:
            return "속도 감소"
        case .stable:
            return "속도 안정"
        }
    }
}