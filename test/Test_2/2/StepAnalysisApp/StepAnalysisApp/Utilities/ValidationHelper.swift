import Foundation

class ValidationHelper {
    
    static func validateMotionData(stepCount: Int, speed: Double, stride: Double) -> Bool {
        guard stepCount >= 0 else { return false }
        guard speed >= 0 && speed <= 30.0 else { return false }  // Max speed 30 km/h for walking/running
        guard stride >= 10.0 && stride <= 200.0 else { return false }  // Stride between 10-200 cm
        return true
    }
    
    static func sanitizeStepCount(_ stepCount: Int) -> Int {
        return max(0, stepCount)
    }
    
    static func sanitizeSpeed(_ speed: Double) -> Double {
        return max(0.0, min(30.0, speed))
    }
    
    static func sanitizeStride(_ stride: Double) -> Double {
        return max(10.0, min(200.0, stride))
    }
    
    static func isValidSessionDuration(_ duration: TimeInterval) -> Bool {
        return duration > 0 && duration < 86400  // Max 24 hours
    }
    
    static func formatSpeed(_ speed: Double) -> String {
        return String(format: "%.1f", speed)
    }
    
    static func formatStride(_ stride: Double) -> String {
        return String(format: "%.0f", stride)
    }
    
    static func formatStepCount(_ steps: Int32) -> String {
        if steps >= 1000 {
            let thousands = Double(steps) / 1000.0
            return String(format: "%.1fk", thousands)
        }
        return String(steps)
    }
}