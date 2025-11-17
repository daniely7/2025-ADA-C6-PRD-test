import Foundation
import SwiftData

@Model
class DataPoint {
    @Attribute(.unique) var id: UUID
    var timestamp: Date
    var stepCount: Int // 누적 걸음수
    var speed: Double // km/h
    var stride: Double // cm
    var session: WalkingSession?
    
    init(timestamp: Date = Date(), stepCount: Int, speed: Double, stride: Double) {
        self.id = UUID()
        self.timestamp = timestamp
        self.stepCount = stepCount
        self.speed = speed
        self.stride = stride
    }
    
    // 시간 축 표시를 위한 상대적 시간 계산
    func relativeTime(from startTime: Date) -> TimeInterval {
        return timestamp.timeIntervalSince(startTime)
    }
    
    // 그래프 표시용 포맷된 시간
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter.string(from: timestamp)
    }
}