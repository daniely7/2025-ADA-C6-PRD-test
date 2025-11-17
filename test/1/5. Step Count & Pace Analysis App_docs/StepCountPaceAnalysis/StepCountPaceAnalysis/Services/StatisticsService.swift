import Foundation
import SwiftData

class StatisticsService: ObservableObject {
    private var modelContext: ModelContext?
    
    init() {}
    
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }
    
    // MARK: - Real-time Statistics
    
    /// 현재 세션의 평균 속도 계산
    func calculateAverageSpeed(from dataPoints: [DataPoint]) -> Double {
        guard !dataPoints.isEmpty else { return 0.0 }
        
        let totalSpeed = dataPoints.map { $0.speed }.reduce(0, +)
        return totalSpeed / Double(dataPoints.count)
    }
    
    /// 현재 세션의 평균 보폭 계산
    func calculateAverageStride(from dataPoints: [DataPoint]) -> Double {
        guard !dataPoints.isEmpty else { return 0.0 }
        
        let totalStride = dataPoints.map { $0.stride }.reduce(0, +)
        return totalStride / Double(dataPoints.count)
    }
    
    /// 현재 세션의 총 걸음수 (마지막 데이터 포인트의 누적 걸음수)
    func getTotalSteps(from dataPoints: [DataPoint]) -> Int {
        return dataPoints.last?.stepCount ?? 0
    }
    
    /// 세션 진행 시간 계산
    func calculateSessionDuration(startTime: Date, endTime: Date? = nil) -> TimeInterval {
        let end = endTime ?? Date()
        return end.timeIntervalSince(startTime)
    }
    
    /// 포맷된 세션 진행 시간 문자열
    func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    // MARK: - Historical Statistics
    
    /// 모든 완료된 세션 조회
    func fetchAllSessions() -> [WalkingSession] {
        guard let context = modelContext else { return [] }
        
        let fetchDescriptor = FetchDescriptor<WalkingSession>(
            predicate: #Predicate { $0.isActive == false },
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        
        do {
            return try context.fetch(fetchDescriptor)
        } catch {
            print("세션 조회 실패: \(error.localizedDescription)")
            return []
        }
    }
    
    /// 특정 기간의 세션들 조회
    func fetchSessions(from startDate: Date, to endDate: Date) -> [WalkingSession] {
        guard let context = modelContext else { return [] }
        
        let fetchDescriptor = FetchDescriptor<WalkingSession>(
            predicate: #Predicate { session in
                session.isActive == false &&
                session.startTime >= startDate &&
                session.startTime <= endDate
            },
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        
        do {
            return try context.fetch(fetchDescriptor)
        } catch {
            print("기간별 세션 조회 실패: \(error.localizedDescription)")
            return []
        }
    }
    
    /// 총 걸음수 통계
    func calculateTotalStepsStatistics() -> (total: Int, average: Double, sessions: Int) {
        let sessions = fetchAllSessions()
        guard !sessions.isEmpty else {
            return (total: 0, average: 0.0, sessions: 0)
        }
        
        let totalSteps = sessions.map { $0.totalSteps }.reduce(0, +)
        let averageSteps = Double(totalSteps) / Double(sessions.count)
        
        return (
            total: totalSteps,
            average: averageSteps,
            sessions: sessions.count
        )
    }
    
    /// 평균 속도 통계
    func calculateAverageSpeedStatistics() -> (overall: Double, fastest: Double, slowest: Double) {
        let sessions = fetchAllSessions()
        guard !sessions.isEmpty else {
            return (overall: 0.0, fastest: 0.0, slowest: 0.0)
        }
        
        let speeds = sessions.map { $0.averageSpeed }
        let overallAverage = speeds.reduce(0, +) / Double(speeds.count)
        let fastestSpeed = speeds.max() ?? 0.0
        let slowestSpeed = speeds.min() ?? 0.0
        
        return (
            overall: overallAverage,
            fastest: fastestSpeed,
            slowest: slowestSpeed
        )
    }
    
    /// 평균 보폭 통계
    func calculateAverageStrideStatistics() -> (overall: Double, longest: Double, shortest: Double) {
        let sessions = fetchAllSessions()
        guard !sessions.isEmpty else {
            return (overall: 0.0, longest: 0.0, shortest: 0.0)
        }
        
        let strides = sessions.map { $0.averageStrideLength }
        let overallAverage = strides.reduce(0, +) / Double(strides.count)
        let longestStride = strides.max() ?? 0.0
        let shortestStride = strides.min() ?? 0.0
        
        return (
            overall: overallAverage,
            longest: longestStride,
            shortest: shortestStride
        )
    }
    
    /// 이번 주 통계
    func getThisWeekStatistics() -> WeeklyStatistics {
        let calendar = Calendar.current
        let now = Date()
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        let endOfWeek = calendar.dateInterval(of: .weekOfYear, for: now)?.end ?? now
        
        let weekSessions = fetchSessions(from: startOfWeek, to: endOfWeek)
        
        return WeeklyStatistics(
            totalSessions: weekSessions.count,
            totalSteps: weekSessions.map { $0.totalSteps }.reduce(0, +),
            totalDistance: calculateTotalDistance(from: weekSessions),
            averageSpeed: weekSessions.isEmpty ? 0.0 : weekSessions.map { $0.averageSpeed }.reduce(0, +) / Double(weekSessions.count),
            totalDuration: weekSessions.map { $0.duration }.reduce(0, +)
        )
    }
    
    /// 이번 달 통계
    func getThisMonthStatistics() -> MonthlyStatistics {
        let calendar = Calendar.current
        let now = Date()
        let startOfMonth = calendar.dateInterval(of: .month, for: now)?.start ?? now
        let endOfMonth = calendar.dateInterval(of: .month, for: now)?.end ?? now
        
        let monthSessions = fetchSessions(from: startOfMonth, to: endOfMonth)
        
        return MonthlyStatistics(
            totalSessions: monthSessions.count,
            totalSteps: monthSessions.map { $0.totalSteps }.reduce(0, +),
            totalDistance: calculateTotalDistance(from: monthSessions),
            averageSpeed: monthSessions.isEmpty ? 0.0 : monthSessions.map { $0.averageSpeed }.reduce(0, +) / Double(monthSessions.count),
            totalDuration: monthSessions.map { $0.duration }.reduce(0, +),
            daysActive: Set(monthSessions.map { calendar.dateComponents([.day], from: $0.startTime).day! }).count
        )
    }
    
    // MARK: - Helper Methods
    
    /// 세션들로부터 총 거리 계산 (보폭과 걸음수 기반 추정)
    private func calculateTotalDistance(from sessions: [WalkingSession]) -> Double {
        return sessions.map { session in
            let strideInMeters = session.averageStrideLength / 100.0 // cm를 m로 변환
            return Double(session.totalSteps) * strideInMeters / 1000.0 // km로 변환
        }.reduce(0, +)
    }
    
    /// 최근 N개 세션 조회
    func getRecentSessions(limit: Int) -> [WalkingSession] {
        let allSessions = fetchAllSessions()
        return Array(allSessions.prefix(limit))
    }
    
    /// 특정 세션의 상세 통계
    func getSessionDetailStatistics(for session: WalkingSession) -> SessionDetailStatistics {
        let dataPoints = session.dataPoints
        
        let speeds = dataPoints.map { $0.speed }
        let strides = dataPoints.map { $0.stride }
        
        return SessionDetailStatistics(
            session: session,
            maxSpeed: speeds.max() ?? 0.0,
            minSpeed: speeds.min() ?? 0.0,
            maxStride: strides.max() ?? 0.0,
            minStride: strides.min() ?? 0.0,
            speedVariability: calculateVariability(from: speeds),
            strideVariability: calculateVariability(from: strides),
            estimatedDistance: calculateTotalDistance(from: [session])
        )
    }
    
    /// 데이터의 변동성 계산 (표준편차)
    private func calculateVariability(from values: [Double]) -> Double {
        guard values.count > 1 else { return 0.0 }
        
        let mean = values.reduce(0, +) / Double(values.count)
        let squaredDifferences = values.map { pow($0 - mean, 2) }
        let variance = squaredDifferences.reduce(0, +) / Double(values.count - 1)
        
        return sqrt(variance)
    }
    
    // MARK: - Trend Analysis
    
    /// 주간 트렌드 분석
    func getWeeklyTrend(for metric: StatisticMetric, weeks: Int = 4) -> [WeeklyTrendData] {
        let calendar = Calendar.current
        let now = Date()
        var trendData: [WeeklyTrendData] = []
        
        for weekOffset in 0..<weeks {
            if let weekInterval = calendar.dateInterval(of: .weekOfYear, for: calendar.date(byAdding: .weekOfYear, value: -weekOffset, to: now) ?? now) {
                let sessions = fetchSessions(from: weekInterval.start, to: weekInterval.end)
                
                let value: Double
                switch metric {
                case .averageSpeed:
                    value = sessions.isEmpty ? 0.0 : sessions.map { $0.averageSpeed }.reduce(0, +) / Double(sessions.count)
                case .totalSteps:
                    value = Double(sessions.map { $0.totalSteps }.reduce(0, +))
                case .averageStride:
                    value = sessions.isEmpty ? 0.0 : sessions.map { $0.averageStrideLength }.reduce(0, +) / Double(sessions.count)
                case .sessionCount:
                    value = Double(sessions.count)
                }
                
                trendData.append(WeeklyTrendData(
                    weekStart: weekInterval.start,
                    value: value,
                    sessionCount: sessions.count
                ))
            }
        }
        
        return trendData.reversed() // 시간순 정렬
    }
}

// MARK: - Supporting Data Structures

struct WeeklyStatistics {
    let totalSessions: Int
    let totalSteps: Int
    let totalDistance: Double // km
    let averageSpeed: Double // km/h
    let totalDuration: TimeInterval // seconds
}

struct MonthlyStatistics {
    let totalSessions: Int
    let totalSteps: Int
    let totalDistance: Double // km
    let averageSpeed: Double // km/h
    let totalDuration: TimeInterval // seconds
    let daysActive: Int
}

struct SessionDetailStatistics {
    let session: WalkingSession
    let maxSpeed: Double
    let minSpeed: Double
    let maxStride: Double
    let minStride: Double
    let speedVariability: Double
    let strideVariability: Double
    let estimatedDistance: Double // km
}

struct WeeklyTrendData {
    let weekStart: Date
    let value: Double
    let sessionCount: Int
}

enum StatisticMetric {
    case averageSpeed
    case totalSteps
    case averageStride
    case sessionCount
}