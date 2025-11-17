import Foundation
import SwiftData

@Model
final class StepData {
    var timestamp: Date
    var stepCount: Int
    var speed: Double
    var strideLength: Double
    var session: WalkingSession?
    
    init(timestamp: Date = Date(), stepCount: Int = 0, speed: Double = 0.0, strideLength: Double = 0.0) {
        self.timestamp = timestamp
        self.stepCount = stepCount
        self.speed = speed
        self.strideLength = strideLength
    }
}