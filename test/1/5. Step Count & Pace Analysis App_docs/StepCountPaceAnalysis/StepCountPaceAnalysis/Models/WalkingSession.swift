import Foundation
import SwiftData

@Model
class WalkingSession {
    @Attribute(.unique) var id: UUID
    var startTime: Date
    var endTime: Date?
    var totalSteps: Int
    var averageSpeed: Double // km/h
    var averageStrideLength: Double // cm (Task.md 요구사항에 맞게 이름 변경)
    var isPaused: Bool // 일시정지 상태
    var graphData: Data? // 그래프 데이터를 JSON으로 직렬화하여 저장
    @Relationship(deleteRule: .cascade) var dataPoints: [DataPoint]
    var isActive: Bool
    
    init(startTime: Date = Date()) {
        self.id = UUID()
        self.startTime = startTime
        self.endTime = nil
        self.totalSteps = 0
        self.averageSpeed = 0.0
        self.averageStrideLength = 0.0
        self.isPaused = false
        self.graphData = nil
        self.dataPoints = []
        self.isActive = true
    }
    
    // 세션 종료 시 통계 계산
    func finishSession(with dataPoints: [DataPoint]) {
        self.endTime = Date()
        self.isActive = false
        self.dataPoints = dataPoints
        
        if !dataPoints.isEmpty {
            self.totalSteps = dataPoints.last?.stepCount ?? 0
            self.averageSpeed = dataPoints.map { $0.speed }.reduce(0, +) / Double(dataPoints.count)
            self.averageStrideLength = dataPoints.map { $0.stride }.reduce(0, +) / Double(dataPoints.count)
        }
    }
    
    // 세션 진행 시간 계산
    var duration: TimeInterval {
        let end = endTime ?? Date()
        return end.timeIntervalSince(startTime)
    }
    
    // 포맷된 진행 시간 문자열
    var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}