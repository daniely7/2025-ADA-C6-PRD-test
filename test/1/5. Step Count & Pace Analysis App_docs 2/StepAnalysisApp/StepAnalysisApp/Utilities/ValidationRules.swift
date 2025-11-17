//
//  ValidationRules.swift
//  StepAnalysisApp
//
//  Created by AI on 2025-11-16.
//

import Foundation

struct ValidationRules {
    
    // MARK: - 걸음수 검증
    static func isValidStepCount(_ stepCount: Int32) -> Bool {
        return stepCount >= 0
    }
    
    // MARK: - 속도 검증 (km/h)
    static func isValidSpeed(_ speed: Double) -> Bool {
        return speed >= 0.0 && speed <= 20.0 // 0~20 km/h 범위
    }
    
    // MARK: - 보폭 검증 (cm)
    static func isValidStride(_ stride: Double) -> Bool {
        return stride >= 30.0 && stride <= 150.0 // 30~150 cm 범위
    }
    
    // MARK: - 세션 시간 검증
    static func isValidSessionTime(startTime: Date, endTime: Date) -> Bool {
        return startTime <= endTime && 
               endTime.timeIntervalSince(startTime) >= 1.0 // 최소 1초 이상
    }
    
    // MARK: - 전체 센서 데이터 검증
    static func isValidSensorData(stepCount: Int32, speed: Double, stride: Double) -> Bool {
        return isValidStepCount(stepCount) && 
               isValidSpeed(speed) && 
               isValidStride(stride)
    }
    
    // MARK: - 필터링된 데이터 반환
    static func filteredStepCount(_ stepCount: Int32) -> Int32 {
        return isValidStepCount(stepCount) ? stepCount : 0
    }
    
    static func filteredSpeed(_ speed: Double) -> Double {
        if isValidSpeed(speed) {
            return speed
        } else if speed < 0 {
            return 0.0
        } else {
            return 20.0 // 최대값으로 제한
        }
    }
    
    static func filteredStride(_ stride: Double) -> Double {
        if isValidStride(stride) {
            return stride
        } else if stride < 30.0 {
            return 30.0
        } else {
            return 150.0 // 최대값으로 제한
        }
    }
    
    // MARK: - 데이터 이상치 감지
    static func isOutlierSpeed(_ speed: Double, previousSpeeds: [Double]) -> Bool {
        guard previousSpeeds.count >= 3 else { return false }
        
        let recentSpeeds = Array(previousSpeeds.suffix(3))
        let averageSpeed = recentSpeeds.reduce(0, +) / Double(recentSpeeds.count)
        
        // 평균값의 200% 이상 차이나면 이상치로 판단
        return abs(speed - averageSpeed) > (averageSpeed * 2.0)
    }
    
    static func isOutlierStride(_ stride: Double, previousStrides: [Double]) -> Bool {
        guard previousStrides.count >= 3 else { return false }
        
        let recentStrides = Array(previousStrides.suffix(3))
        let averageStride = recentStrides.reduce(0, +) / Double(recentStrides.count)
        
        // 평균값의 50% 이상 차이나면 이상치로 판단
        return abs(stride - averageStride) > (averageStride * 0.5)
    }
}

// MARK: - 에러 타입 정의
enum ValidationError: Error, LocalizedError {
    case invalidStepCount
    case invalidSpeed
    case invalidStride
    case invalidSessionTime
    case sessionTooShort
    case sessionTooLong
    case speedOutlier
    case strideOutlier
    case stepCountDecreased
    case sensorDataUnavailable
    
    var errorDescription: String? {
        switch self {
        case .invalidStepCount:
            return "걸음수 데이터가 올바르지 않습니다."
        case .invalidSpeed:
            return "속도 데이터가 올바르지 않습니다."
        case .invalidStride:
            return "보폭 데이터가 올바르지 않습니다."
        case .invalidSessionTime:
            return "세션 시간이 올바르지 않습니다."
        case .sessionTooShort:
            return "세션 시간이 너무 짧습니다. (최소 10초)"
        case .sessionTooLong:
            return "세션 시간이 너무 깁니다. (최대 12시간)"
        case .speedOutlier:
            return "속도 데이터에 이상치가 감지되었습니다."
        case .strideOutlier:
            return "보폭 데이터에 이상치가 감지되었습니다."
        case .stepCountDecreased:
            return "걸음수가 감소했습니다."
        case .sensorDataUnavailable:
            return "센서 데이터를 사용할 수 없습니다."
        }
    }
}