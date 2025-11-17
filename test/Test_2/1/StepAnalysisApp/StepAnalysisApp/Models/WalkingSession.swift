import Foundation
import SwiftData

@Model
final class WalkingSession {
    var id = UUID()
    var startTime: Date
    var endTime: Date?
    var totalSteps: Int
    var averageSpeed: Double
    var averageStrideLength: Double
    var duration: TimeInterval
    
    @Relationship(deleteRule: .cascade, inverse: \StepData.session)
    var stepDataPoints: [StepData] = []
    
    var isActive: Bool {
        return endTime == nil
    }
    
    init(startTime: Date = Date()) {
        self.startTime = startTime
        self.totalSteps = 0
        self.averageSpeed = 0.0
        self.averageStrideLength = 0.0
        self.duration = 0.0
    }
    
    func endSession() {
        self.endTime = Date()
        self.duration = (endTime ?? Date()).timeIntervalSince(startTime)
        
        if !stepDataPoints.isEmpty {
            self.totalSteps = stepDataPoints.last?.stepCount ?? 0
            self.averageSpeed = stepDataPoints.map { $0.speed }.reduce(0, +) / Double(stepDataPoints.count)
            self.averageStrideLength = stepDataPoints.map { $0.strideLength }.reduce(0, +) / Double(stepDataPoints.count)
        }
    }
}