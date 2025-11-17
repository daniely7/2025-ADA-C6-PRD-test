import Foundation

/// 센서 데이터 및 세션 데이터의 유효성 검증 규칙
struct ValidationRules {
    
    // MARK: - 상수 정의
    
    /// 걸음수 유효 범위
    static let stepCountRange = 0...100_000
    
    /// 속도 유효 범위 (km/h)
    static let speedRange = 0.0...50.0
    
    /// 보폭 유효 범위 (cm)
    static let strideLengthRange = 30.0...150.0
    
    /// 최대 세션 시간 (24시간, 초 단위)
    static let maxSessionDuration: TimeInterval = 24 * 60 * 60
    
    // MARK: - 센서 데이터 검증
    
    /// 걸음수 유효성 검증
    /// - Parameter stepCount: 검증할 걸음수
    /// - Returns: 유효한 경우 true, 그렇지 않으면 false
    static func isValidStepCount(_ stepCount: Int) -> Bool {
        return stepCountRange.contains(stepCount)
    }
    
    /// 속도 유효성 검증
    /// - Parameter speed: 검증할 속도 (km/h)
    /// - Returns: 유효한 경우 true, 그렇지 않으면 false
    static func isValidSpeed(_ speed: Double) -> Bool {
        return speedRange.contains(speed) && !speed.isNaN && !speed.isInfinite
    }
    
    /// 보폭 유효성 검증
    /// - Parameter strideLength: 검증할 보폭 (cm)
    /// - Returns: 유효한 경우 true, 그렇지 않으면 false
    static func isValidStrideLength(_ strideLength: Double) -> Bool {
        return strideLengthRange.contains(strideLength) && !strideLength.isNaN && !strideLength.isInfinite
    }
    
    /// RealtimeData 전체 유효성 검증
    /// - Parameter data: 검증할 실시간 데이터
    /// - Returns: 모든 값이 유효한 경우 true
    static func isValidRealtimeData(_ data: RealtimeData) -> Bool {
        return isValidStepCount(data.stepCount) &&
               isValidSpeed(data.currentSpeed) &&
               isValidStrideLength(data.strideLength) &&
               data.isValid
    }
    
    // MARK: - 세션 데이터 검증
    
    /// 세션 시간 유효성 검증
    /// - Parameters:
    ///   - startTime: 세션 시작 시간
    ///   - endTime: 세션 종료 시간 (nil이면 진행 중인 세션)
    /// - Returns: 시간이 논리적으로 올바른 경우 true
    static func isValidSessionTime(startTime: Date, endTime: Date?) -> Bool {
        guard let endTime = endTime else {
            // 진행 중인 세션 - 시작 시간이 현재보다 과거이고 24시간 이내
            let now = Date()
            let duration = now.timeIntervalSince(startTime)
            return startTime <= now && duration <= maxSessionDuration
        }
        
        // 완료된 세션 - 종료 시간이 시작 시간보다 나중이고 지속 시간이 24시간 이내
        let duration = endTime.timeIntervalSince(startTime)
        return startTime <= endTime && duration > 0 && duration <= maxSessionDuration
    }
    
    /// 세션 통계 데이터 유효성 검증
    /// - Parameters:
    ///   - totalSteps: 총 걸음수
    ///   - averageSpeed: 평균 속도
    ///   - averageStrideLength: 평균 보폭
    /// - Returns: 모든 통계가 유효한 경우 true
    static func isValidSessionStats(totalSteps: Int, averageSpeed: Double, averageStrideLength: Double) -> Bool {
        return isValidStepCount(totalSteps) &&
               isValidSpeed(averageSpeed) &&
               isValidStrideLength(averageStrideLength)
    }
    
    // MARK: - 데이터 필터링
    
    /// 이상값을 필터링하여 유효한 데이터만 반환
    /// - Parameter dataArray: 필터링할 실시간 데이터 배열
    /// - Returns: 유효한 데이터만 포함된 배열
    static func filterValidData(_ dataArray: [RealtimeData]) -> [RealtimeData] {
        return dataArray.filter { isValidRealtimeData($0) }
    }
    
    /// 연속된 걸음수 데이터에서 비논리적인 급격한 변화 감지
    /// - Parameters:
    ///   - previous: 이전 걸음수
    ///   - current: 현재 걸음수
    ///   - timeInterval: 측정 간격 (초)
    /// - Returns: 변화가 합리적인 경우 true
    static func isReasonableStepChange(previous: Int, current: Int, timeInterval: TimeInterval) -> Bool {
        let stepDifference = current - previous
        
        // 걸음수는 감소하면 안됨 (누적 값이므로)
        guard stepDifference >= 0 else { return false }
        
        // 시간당 최대 가능한 걸음수 (매우 빠른 달리기 = 분당 200걸음)
        let maxStepsPerMinute = 200.0
        let maxPossibleSteps = Int(maxStepsPerMinute * (timeInterval / 60.0))
        
        return stepDifference <= maxPossibleSteps
    }
}

// MARK: - 에러 타입 정의

enum ValidationError: LocalizedError {
    case invalidStepCount(Int)
    case invalidSpeed(Double)
    case invalidStrideLength(Double)
    case invalidSessionTime
    case invalidDataPoint
    
    var errorDescription: String? {
        switch self {
        case .invalidStepCount(let count):
            return "걸음수가 유효하지 않습니다: \(count). 0-100,000 범위여야 합니다."
        case .invalidSpeed(let speed):
            return "속도가 유효하지 않습니다: \(speed)km/h. 0-50km/h 범위여야 합니다."
        case .invalidStrideLength(let stride):
            return "보폭이 유효하지 않습니다: \(stride)cm. 30-150cm 범위여야 합니다."
        case .invalidSessionTime:
            return "세션 시간이 유효하지 않습니다."
        case .invalidDataPoint:
            return "센서 데이터가 유효하지 않습니다."
        }
    }
}