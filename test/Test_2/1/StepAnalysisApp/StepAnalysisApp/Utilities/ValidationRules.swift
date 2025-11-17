import Foundation
import CoreMotion

struct ValidationRules {
    static func validateStepCount(_ stepCount: Int) -> Bool {
        return stepCount >= 0 && stepCount <= 100000
    }
    
    static func validateSpeed(_ speed: Double) -> Bool {
        return speed >= 0.0 && speed <= 20.0
    }
    
    static func validateStrideLength(_ strideLength: Double) -> Bool {
        return strideLength >= 20.0 && strideLength <= 150.0
    }
    
    static func validateSessionDuration(_ duration: TimeInterval) -> Bool {
        return duration >= 0 && duration <= 43200
    }
    
    static func isMotionDataAvailable() -> Bool {
        return CMPedometer.isStepCountingAvailable() &&
               CMPedometer.isDistanceAvailable() &&
               CMMotionManager().isDeviceMotionAvailable
    }
    
    static func sanitizeStepCount(_ stepCount: Int) -> Int {
        return max(0, min(stepCount, 100000))
    }
    
    static func sanitizeSpeed(_ speed: Double) -> Double {
        return max(0.0, min(speed, 20.0))
    }
    
    static func sanitizeStrideLength(_ strideLength: Double) -> Double {
        return max(20.0, min(strideLength, 150.0))
    }
}