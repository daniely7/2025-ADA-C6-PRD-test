import Foundation
import SwiftData

@Model
final class WalkingSession {
    var id: UUID
    var startTime: Date
    var endTime: Date?
    var totalSteps: Int
    var averageSpeed: Double // km/h
    var averageStride: Double // cm
    
    // Relationship with SessionDataPoint
    @Relationship(deleteRule: .cascade, inverse: \SessionDataPoint.session)
    var sessionDataPoints: [SessionDataPoint] = []
    
    init(startTime: Date = Date()) {
        self.id = UUID()
        self.startTime = startTime
        self.endTime = nil
        self.totalSteps = 0
        self.averageSpeed = 0.0
        self.averageStride = 0.0
    }
    
    // Calculate session duration
    var duration: TimeInterval {
        guard let endTime = endTime else {
            return Date().timeIntervalSince(startTime)
        }
        return endTime.timeIntervalSince(startTime)
    }
    
    // Check if session is active
    var isActive: Bool {
        return endTime == nil
    }
    
    // Complete the session with final statistics
    func completeSession(totalSteps: Int, averageSpeed: Double, averageStride: Double) {
        self.endTime = Date()
        self.totalSteps = totalSteps
        self.averageSpeed = averageSpeed
        self.averageStride = averageStride
    }
}