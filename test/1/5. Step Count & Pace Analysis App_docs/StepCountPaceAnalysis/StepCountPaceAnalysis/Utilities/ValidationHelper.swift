import Foundation

class ValidationHelper {
    
    // MARK: - Sensor Data Validation
    
    /// 센서 데이터의 유효성 검증
    static func validateSensorData(stepCount: Int, speed: Double, stride: Double) -> ValidationResult {
        var errors: [ValidationError] = []
        
        // 걸음수 검증
        if let stepError = validateStepCount(stepCount) {
            errors.append(stepError)
        }
        
        // 속도 검증
        if let speedError = validateSpeed(speed) {
            errors.append(speedError)
        }
        
        // 보폭 검증
        if let strideError = validateStride(stride) {
            errors.append(strideError)
        }
        
        return ValidationResult(isValid: errors.isEmpty, errors: errors)
    }
    
    /// 걸음수 유효성 검증
    static func validateStepCount(_ stepCount: Int) -> ValidationError? {
        // 음수 걸음수는 불가능
        if stepCount < 0 {
            return ValidationError(
                type: .invalidStepCount,
                message: "걸음수는 음수일 수 없습니다.",
                suggestedValue: 0
            )
        }
        
        // 비현실적으로 높은 걸음수 (시간당 20,000걸음 = 초당 약 5.6걸음)
        if stepCount > 100000 {
            return ValidationError(
                type: .invalidStepCount,
                message: "걸음수가 비현실적으로 높습니다.",
                suggestedValue: 50000
            )
        }
        
        return nil
    }
    
    /// 속도 유효성 검증
    static func validateSpeed(_ speed: Double) -> ValidationError? {
        // 음수 속도는 불가능
        if speed < 0 {
            return ValidationError(
                type: .invalidSpeed,
                message: "속도는 음수일 수 없습니다.",
                suggestedValue: 0.0
            )
        }
        
        // 걷기 속도 범위: 일반적으로 0.5 ~ 15 km/h
        // 15 km/h = 빠른 조깅 속도
        if speed > 15.0 {
            return ValidationError(
                type: .invalidSpeed,
                message: "속도가 걷기/조깅 범위를 초과합니다.",
                suggestedValue: 8.0
            )
        }
        
        return nil
    }
    
    /// 보폭 유효성 검증
    static func validateStride(_ stride: Double) -> ValidationError? {
        // 음수 보폭은 불가능
        if stride < 0 {
            return ValidationError(
                type: .invalidStride,
                message: "보폭은 음수일 수 없습니다.",
                suggestedValue: 70.0
            )
        }
        
        // 일반적인 보폭 범위: 40cm ~ 120cm
        if stride < 30.0 {
            return ValidationError(
                type: .invalidStride,
                message: "보폭이 너무 짧습니다.",
                suggestedValue: 50.0
            )
        }
        
        if stride > 150.0 {
            return ValidationError(
                type: .invalidStride,
                message: "보폭이 너무 깁니다.",
                suggestedValue: 100.0
            )
        }
        
        return nil
    }
    
    // MARK: - Outlier Detection
    
    /// 이상값 탐지 및 필터링
    static func detectOutliers(in dataPoints: [DataPoint]) -> [DataPoint] {
        guard dataPoints.count >= 3 else { return dataPoints }
        
        // 속도 이상값 탐지
        let speeds = dataPoints.map { $0.speed }
        let speedOutlierThreshold = calculateOutlierThreshold(from: speeds)
        
        // 보폭 이상값 탐지
        let strides = dataPoints.map { $0.stride }
        let strideOutlierThreshold = calculateOutlierThreshold(from: strides)
        
        return dataPoints.filter { dataPoint in
            let speedValid = abs(dataPoint.speed - speeds.average()) <= speedOutlierThreshold.threshold
            let strideValid = abs(dataPoint.stride - strides.average()) <= strideOutlierThreshold.threshold
            
            return speedValid && strideValid
        }
    }
    
    /// 이상값 임계값 계산 (IQR 방법 사용)
    private static func calculateOutlierThreshold(from values: [Double]) -> (threshold: Double, mean: Double) {
        let sortedValues = values.sorted()
        let count = sortedValues.count
        
        // 사분위수 계산
        let q1Index = count / 4
        let q3Index = (count * 3) / 4
        
        let q1 = sortedValues[q1Index]
        let q3 = sortedValues[q3Index]
        let iqr = q3 - q1
        
        // IQR의 1.5배를 이상값 기준으로 사용
        let threshold = iqr * 1.5
        let mean = values.average()
        
        return (threshold: threshold, mean: mean)
    }
    
    // MARK: - Data Smoothing
    
    /// 데이터 스무딩 (이동평균 적용)
    static func smoothData(_ dataPoints: [DataPoint], windowSize: Int = 3) -> [DataPoint] {
        guard dataPoints.count >= windowSize else { return dataPoints }
        
        var smoothedPoints: [DataPoint] = []
        
        for i in 0..<dataPoints.count {
            let startIndex = max(0, i - windowSize / 2)
            let endIndex = min(dataPoints.count - 1, i + windowSize / 2)
            
            let window = Array(dataPoints[startIndex...endIndex])
            
            let avgSpeed = window.map { $0.speed }.average()
            let avgStride = window.map { $0.stride }.average()
            
            let smoothedPoint = DataPoint(
                timestamp: dataPoints[i].timestamp,
                stepCount: dataPoints[i].stepCount, // 걸음수는 누적값이므로 스무딩하지 않음
                speed: avgSpeed,
                stride: avgStride
            )
            
            smoothedPoint.session = dataPoints[i].session
            smoothedPoints.append(smoothedPoint)
        }
        
        return smoothedPoints
    }
    
    // MARK: - Consistency Checks
    
    /// 데이터 일관성 검증
    static func validateDataConsistency(in dataPoints: [DataPoint]) -> ConsistencyResult {
        var issues: [ConsistencyIssue] = []
        
        // 시간순 정렬 확인
        let timeConsistency = validateTimeSequence(dataPoints)
        if !timeConsistency.isConsistent {
            issues.append(timeConsistency.issue!)
        }
        
        // 걸음수 증가 일관성 확인
        let stepConsistency = validateStepCountSequence(dataPoints)
        if !stepConsistency.isConsistent {
            issues.append(stepConsistency.issue!)
        }
        
        // 급격한 변화 확인
        let changeConsistency = validateGradualChanges(dataPoints)
        if !changeConsistency.isConsistent {
            issues.append(changeConsistency.issue!)
        }
        
        return ConsistencyResult(
            isConsistent: issues.isEmpty,
            issues: issues,
            correctedData: issues.isEmpty ? dataPoints : applyCorrectionSuggestions(dataPoints, issues: issues)
        )
    }
    
    /// 시간 순서 검증
    private static func validateTimeSequence(_ dataPoints: [DataPoint]) -> (isConsistent: Bool, issue: ConsistencyIssue?) {
        for i in 1..<dataPoints.count {
            if dataPoints[i].timestamp < dataPoints[i-1].timestamp {
                return (
                    isConsistent: false,
                    issue: ConsistencyIssue(
                        type: .timeSequence,
                        description: "데이터 포인트의 시간 순서가 올바르지 않습니다.",
                        affectedIndices: [i-1, i]
                    )
                )
            }
        }
        return (isConsistent: true, issue: nil)
    }
    
    /// 걸음수 증가 순서 검증
    private static func validateStepCountSequence(_ dataPoints: [DataPoint]) -> (isConsistent: Bool, issue: ConsistencyIssue?) {
        for i in 1..<dataPoints.count {
            if dataPoints[i].stepCount < dataPoints[i-1].stepCount {
                return (
                    isConsistent: false,
                    issue: ConsistencyIssue(
                        type: .stepCountSequence,
                        description: "걸음수가 감소하는 데이터 포인트가 있습니다.",
                        affectedIndices: [i-1, i]
                    )
                )
            }
        }
        return (isConsistent: true, issue: nil)
    }
    
    /// 급격한 변화 검증
    private static func validateGradualChanges(_ dataPoints: [DataPoint]) -> (isConsistent: Bool, issue: ConsistencyIssue?) {
        guard dataPoints.count >= 2 else { return (isConsistent: true, issue: nil) }
        
        for i in 1..<dataPoints.count {
            let speedChange = abs(dataPoints[i].speed - dataPoints[i-1].speed)
            let strideChange = abs(dataPoints[i].stride - dataPoints[i-1].stride)
            
            // 급격한 속도 변화 (5 km/h 이상)
            if speedChange > 5.0 {
                return (
                    isConsistent: false,
                    issue: ConsistencyIssue(
                        type: .suddenSpeedChange,
                        description: "급격한 속도 변화가 감지되었습니다.",
                        affectedIndices: [i-1, i]
                    )
                )
            }
            
            // 급격한 보폭 변화 (20cm 이상)
            if strideChange > 20.0 {
                return (
                    isConsistent: false,
                    issue: ConsistencyIssue(
                        type: .suddenStrideChange,
                        description: "급격한 보폭 변화가 감지되었습니다.",
                        affectedIndices: [i-1, i]
                    )
                )
            }
        }
        
        return (isConsistent: true, issue: nil)
    }
    
    /// 수정 제안 적용
    private static func applyCorrectionSuggestions(_ dataPoints: [DataPoint], issues: [ConsistencyIssue]) -> [DataPoint] {
        var correctedPoints = dataPoints
        
        for issue in issues {
            switch issue.type {
            case .timeSequence:
                // 시간순 정렬
                correctedPoints.sort { $0.timestamp < $1.timestamp }
                
            case .stepCountSequence:
                // 걸음수 순서 보정
                for i in 1..<correctedPoints.count {
                    if correctedPoints[i].stepCount < correctedPoints[i-1].stepCount {
                        correctedPoints[i] = DataPoint(
                            timestamp: correctedPoints[i].timestamp,
                            stepCount: correctedPoints[i-1].stepCount,
                            speed: correctedPoints[i].speed,
                            stride: correctedPoints[i].stride
                        )
                    }
                }
                
            case .suddenSpeedChange, .suddenStrideChange:
                // 급격한 변화 스무딩
                correctedPoints = smoothData(correctedPoints)
            }
        }
        
        return correctedPoints
    }
    
    // MARK: - Error Recovery
    
    /// 센서 오류 복구 전략
    static func handleSensorError(_ error: SensorError) -> ErrorRecoveryAction {
        switch error {
        case .noPermission:
            return .requestPermission
        case .notAvailable:
            return .showUnsupportedDeviceMessage
        case .dataUnavailable:
            return .retryAfterDelay(seconds: 2.0)
        case .accuracyTooLow:
            return .suggestRecalibration
        }
    }
}

// MARK: - Data Structures

struct ValidationResult {
    let isValid: Bool
    let errors: [ValidationError]
    
    var correctedData: (stepCount: Int, speed: Double, stride: Double)? {
        guard !errors.isEmpty else { return nil }
        
        let correctedSteps = errors.first(where: { $0.type == .invalidStepCount })?.suggestedValue as? Int
        let correctedSpeed = errors.first(where: { $0.type == .invalidSpeed })?.suggestedValue as? Double
        let correctedStride = errors.first(where: { $0.type == .invalidStride })?.suggestedValue as? Double
        
        if correctedSteps != nil || correctedSpeed != nil || correctedStride != nil {
            return (
                stepCount: correctedSteps ?? 0,
                speed: correctedSpeed ?? 0.0,
                stride: correctedStride ?? 70.0
            )
        }
        
        return nil
    }
}

struct ValidationError {
    let type: ValidationErrorType
    let message: String
    let suggestedValue: Any
}

enum ValidationErrorType {
    case invalidStepCount
    case invalidSpeed
    case invalidStride
}

struct ConsistencyResult {
    let isConsistent: Bool
    let issues: [ConsistencyIssue]
    let correctedData: [DataPoint]
}

struct ConsistencyIssue {
    let type: ConsistencyIssueType
    let description: String
    let affectedIndices: [Int]
}

enum ConsistencyIssueType {
    case timeSequence
    case stepCountSequence
    case suddenSpeedChange
    case suddenStrideChange
}

enum SensorError {
    case noPermission
    case notAvailable
    case dataUnavailable
    case accuracyTooLow
}

enum ErrorRecoveryAction {
    case requestPermission
    case showUnsupportedDeviceMessage
    case retryAfterDelay(seconds: Double)
    case suggestRecalibration
}

// MARK: - Array Extensions

extension Array where Element == Double {
    func average() -> Double {
        guard !isEmpty else { return 0.0 }
        return reduce(0, +) / Double(count)
    }
}