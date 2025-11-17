import Foundation
import SwiftData

@Model
final class WalkingSession {
    var startTime: Date
    var endTime: Date?
    var totalSteps: Int
    var averageSpeed: Double
    var averageStrideLength: Double
    var graphData: [DataPoint]
    
    init(startTime: Date = Date(), totalSteps: Int = 0, averageSpeed: Double = 0.0, averageStrideLength: Double = 0.0) {
        self.startTime = startTime
        self.endTime = nil
        self.totalSteps = totalSteps
        self.averageSpeed = averageSpeed
        self.averageStrideLength = averageStrideLength
        self.graphData = []
    }
    
    var duration: TimeInterval {
        guard let endTime = endTime else {
            return Date().timeIntervalSince(startTime)
        }
        return endTime.timeIntervalSince(startTime)
    }
    
    var isActive: Bool {
        return endTime == nil
    }
    
    func endSession() {
        endTime = Date()
    }
}