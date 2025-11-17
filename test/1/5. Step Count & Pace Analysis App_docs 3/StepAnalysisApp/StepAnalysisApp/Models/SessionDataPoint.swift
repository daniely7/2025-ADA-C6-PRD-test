import Foundation
import SwiftData

@Model
final class SessionDataPoint {
    var id: UUID
    var timestamp: Date
    var stepCount: Int // 누적 걸음수
    var currentSpeed: Double // 현재 속도 (km/h)
    var currentStride: Double // 현재 보폭 (cm)
    
    // Relationship with WalkingSession
    var session: WalkingSession?
    
    init(timestamp: Date = Date(), stepCount: Int = 0, currentSpeed: Double = 0.0, currentStride: Double = 0.0) {
        self.id = UUID()
        self.timestamp = timestamp
        self.stepCount = stepCount
        self.currentSpeed = currentSpeed
        self.currentStride = currentStride
    }
    
    // Helper to get elapsed time since session start
    var elapsedTimeFromSessionStart: TimeInterval {
        guard let session = session else { return 0 }
        return timestamp.timeIntervalSince(session.startTime)
    }
    
    // Helper for graph visualization - returns time in minutes
    var timeInMinutes: Double {
        return elapsedTimeFromSessionStart / 60.0
    }
}