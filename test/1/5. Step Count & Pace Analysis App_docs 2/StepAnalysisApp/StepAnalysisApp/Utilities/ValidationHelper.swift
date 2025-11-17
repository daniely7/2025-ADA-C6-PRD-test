//
//  ValidationHelper.swift
//  StepAnalysisApp
//
//  Created by AI on 2025-11-16.
//

import Foundation
import CoreMotion

struct ValidationHelper {
    
    // MARK: - Motion State Validation
    enum MeasurementState {
        case idle
        case starting
        case measuring
        case paused
        case stopping
        case error
    }
    
    static func isValidStateTransition(from currentState: MeasurementState, to newState: MeasurementState) -> Bool {
        switch (currentState, newState) {
        case (.idle, .starting):
            return true
        case (.starting, .measuring), (.starting, .error):
            return true
        case (.measuring, .paused), (.measuring, .stopping), (.measuring, .error):
            return true
        case (.paused, .measuring), (.paused, .stopping):
            return true
        case (.stopping, .idle), (.stopping, .error):
            return true
        case (.error, .idle):
            return true
        default:
            return false
        }
    }
    
    // MARK: - Session Validation
    static func validateSession(startTime: Date, endTime: Date, totalSteps: Int32) -> ValidationResult {
        var errors: [ValidationError] = []
        
        // 시간 검증
        if !ValidationRules.isValidSessionTime(startTime: startTime, endTime: endTime) {
            errors.append(.invalidSessionTime)
        }
        
        // 걸음수 검증
        if !ValidationRules.isValidStepCount(totalSteps) {
            errors.append(.invalidStepCount)
        }
        
        // 최소 세션 길이 검증 (10초 이상)
        let sessionDuration = endTime.timeIntervalSince(startTime)
        if sessionDuration < 10.0 {
            errors.append(.sessionTooShort)
        }
        
        // 최대 세션 길이 검증 (12시간 이하)
        if sessionDuration > 12 * 3600 {
            errors.append(.sessionTooLong)
        }
        
        return ValidationResult(isValid: errors.isEmpty, errors: errors)
    }
    
    // MARK: - Real-time Data Validation
    static func validateMotionData(_ motionData: MotionData, previousData: [MotionData] = []) -> ValidationResult {
        var errors: [ValidationError] = []
        
        // 기본 범위 검증
        if !ValidationRules.isValidStepCount(motionData.stepCount) {
            errors.append(.invalidStepCount)
        }
        
        if !ValidationRules.isValidSpeed(motionData.speed) {
            errors.append(.invalidSpeed)
        }
        
        if !ValidationRules.isValidStride(motionData.stride) {
            errors.append(.invalidStride)
        }
        
        // 이상치 검증
        if !previousData.isEmpty {
            let previousSpeeds = previousData.map { $0.speed }
            let previousStrides = previousData.map { $0.stride }
            
            if ValidationRules.isOutlierSpeed(motionData.speed, previousSpeeds: previousSpeeds) {
                errors.append(.speedOutlier)
            }
            
            if ValidationRules.isOutlierStride(motionData.stride, previousStrides: previousStrides) {
                errors.append(.strideOutlier)
            }
        }
        
        // 걸음수 일관성 검증 (감소하면 안됨)
        if let lastData = previousData.last {
            if motionData.stepCount < lastData.stepCount {
                errors.append(.stepCountDecreased)
            }
        }
        
        return ValidationResult(isValid: errors.isEmpty, errors: errors)
    }
    
    // MARK: - Data Filtering
    static func filterAndCorrectMotionData(_ motionData: MotionData, previousData: [MotionData] = []) -> MotionData {
        var correctedData = motionData
        
        // 범위 내로 수정
        correctedData = MotionData(
            stepCount: ValidationRules.filteredStepCount(motionData.stepCount),
            speed: ValidationRules.filteredSpeed(motionData.speed),
            stride: ValidationRules.filteredStride(motionData.stride),
            timestamp: motionData.timestamp
        )
        
        // 이상치 수정
        if !previousData.isEmpty {
            let recentData = Array(previousData.suffix(3))
            
            // 속도 이상치 수정
            if ValidationRules.isOutlierSpeed(correctedData.speed, previousSpeeds: recentData.map { $0.speed }) {
                let averageSpeed = recentData.reduce(0.0) { total, data in
                    total + data.speed
                } / Double(recentData.count)
                
                correctedData = MotionData(
                    stepCount: correctedData.stepCount,
                    speed: averageSpeed,
                    stride: correctedData.stride,
                    timestamp: correctedData.timestamp
                )
            }
            
            // 보폭 이상치 수정
            if ValidationRules.isOutlierStride(correctedData.stride, previousStrides: recentData.map { $0.stride }) {
                let averageStride = recentData.reduce(0.0) { total, data in
                    total + data.stride
                } / Double(recentData.count)
                
                correctedData = MotionData(
                    stepCount: correctedData.stepCount,
                    speed: correctedData.speed,
                    stride: averageStride,
                    timestamp: correctedData.timestamp
                )
            }
        }
        
        // 걸음수 감소 방지
        if let lastData = previousData.last, correctedData.stepCount < lastData.stepCount {
            correctedData = MotionData(
                stepCount: lastData.stepCount,
                speed: correctedData.speed,
                stride: correctedData.stride,
                timestamp: correctedData.timestamp
            )
        }
        
        return correctedData
    }
    
    // MARK: - Sensor Availability Check
    static func checkSensorAvailability() -> SensorAvailabilityResult {
        var availableSensors: [SensorType] = []
        var unavailableSensors: [SensorType] = []
        
        // CoreMotion 센서 체크
        let motionManager = CMMotionManager()
        
        if motionManager.isAccelerometerAvailable {
            availableSensors.append(.accelerometer)
        } else {
            unavailableSensors.append(.accelerometer)
        }
        
        if motionManager.isDeviceMotionAvailable {
            availableSensors.append(.deviceMotion)
        } else {
            unavailableSensors.append(.deviceMotion)
        }
        
        // Pedometer 체크
        if CMPedometer.isStepCountingAvailable() {
            availableSensors.append(.stepCounter)
        } else {
            unavailableSensors.append(.stepCounter)
        }
        
        let isFullyAvailable = unavailableSensors.isEmpty
        
        return SensorAvailabilityResult(
            isFullyAvailable: isFullyAvailable,
            availableSensors: availableSensors,
            unavailableSensors: unavailableSensors
        )
    }
}

// MARK: - Supporting Types

struct ValidationResult {
    let isValid: Bool
    let errors: [ValidationError]
    
    var errorMessages: [String] {
        return errors.map { $0.localizedDescription }
    }
}

// ValidationError는 ValidationRules.swift에서 정의됨
// 여기서는 해당 타입을 사용

enum SensorType {
    case accelerometer
    case deviceMotion
    case stepCounter
    
    var name: String {
        switch self {
        case .accelerometer:
            return "가속도계"
        case .deviceMotion:
            return "디바이스 모션"
        case .stepCounter:
            return "걸음 측정기"
        }
    }
}

struct SensorAvailabilityResult {
    let isFullyAvailable: Bool
    let availableSensors: [SensorType]
    let unavailableSensors: [SensorType]
    
    var statusMessage: String {
        if isFullyAvailable {
            return "모든 센서를 사용할 수 있습니다."
        } else {
            let unavailableNames = unavailableSensors.map { $0.name }.joined(separator: ", ")
            return "일부 센서를 사용할 수 없습니다: \(unavailableNames)"
        }
    }
}