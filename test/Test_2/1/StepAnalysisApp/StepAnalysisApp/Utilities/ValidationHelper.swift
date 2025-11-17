import Foundation
import CoreMotion

class ValidationHelper {
    static let shared = ValidationHelper()
    
    private init() {}
    
    enum ValidationError: Error, LocalizedError {
        case motionNotAvailable
        case permissionDenied
        case invalidStepCount
        case invalidSpeed
        case invalidStrideLength
        case sessionNotFound
        
        var errorDescription: String? {
            switch self {
            case .motionNotAvailable:
                return "Motion 센서를 사용할 수 없습니다."
            case .permissionDenied:
                return "Motion & Fitness 권한이 거부되었습니다."
            case .invalidStepCount:
                return "올바르지 않은 걸음수 데이터입니다."
            case .invalidSpeed:
                return "올바르지 않은 속도 데이터입니다."
            case .invalidStrideLength:
                return "올바르지 않은 보폭 데이터입니다."
            case .sessionNotFound:
                return "운동 세션을 찾을 수 없습니다."
            }
        }
    }
    
    func validateMotionCapabilities() throws {
        guard CMPedometer.isStepCountingAvailable() else {
            throw ValidationError.motionNotAvailable
        }
    }
    
    func validateStepData(stepCount: Int, speed: Double, strideLength: Double) throws {
        guard ValidationRules.validateStepCount(stepCount) else {
            throw ValidationError.invalidStepCount
        }
        
        guard ValidationRules.validateSpeed(speed) else {
            throw ValidationError.invalidSpeed
        }
        
        guard ValidationRules.validateStrideLength(strideLength) else {
            throw ValidationError.invalidStrideLength
        }
    }
    
    func sanitizeStepData(stepCount: Int, speed: Double, strideLength: Double) -> (Int, Double, Double) {
        return (
            ValidationRules.sanitizeStepCount(stepCount),
            ValidationRules.sanitizeSpeed(speed),
            ValidationRules.sanitizeStrideLength(strideLength)
        )
    }
}