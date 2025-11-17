import Foundation
import CoreMotion

/// 센서 데이터 실시간 유효성 검증 서비스
/// Task.md 요구사항: 이상값 감지 및 필터링, 센서 권한 상태 확인
class ValidationService: ObservableObject {
    
    // MARK: - Published Properties
    @Published var isValidationEnabled: Bool = true
    @Published var currentValidationResults: ValidationResults = ValidationResults()
    @Published var filteringStatistics: FilteringStatistics = FilteringStatistics()
    
    // MARK: - Private Properties
    private let validationRules = ValidationRules.self
    private var recentDataHistory: [RealtimeData] = []
    private let historyBufferSize = 10 // 최근 10개 데이터 포인트 유지
    
    // MARK: - Real-time Validation
    
    /// 실시간 센서 데이터 검증
    func validateRealtimeData(_ data: RealtimeData) -> ValidationResult {
        let validationResult = performComprehensiveValidation(data)
        
        // 검증 결과 업데이트
        updateValidationResults(validationResult)
        
        // 히스토리 업데이트
        updateDataHistory(data)
        
        return validationResult
    }
    
    /// 포괄적인 데이터 검증 수행
    private func performComprehensiveValidation(_ data: RealtimeData) -> ValidationResult {
        var issues: [ValidationIssue] = []
        
        // 1. 기본 범위 검증
        let rangeIssues = validateBasicRanges(data)
        issues.append(contentsOf: rangeIssues)
        
        // 2. 이상값 검증
        let outlierIssues = detectOutliers(data)
        issues.append(contentsOf: outlierIssues)
        
        // 3. 연속성 검증 (히스토리가 있는 경우)
        if !recentDataHistory.isEmpty {
            let continuityIssues = validateDataContinuity(data)
            issues.append(contentsOf: continuityIssues)
        }
        
        // 4. 논리적 일관성 검증
        let logicalIssues = validateLogicalConsistency(data)
        issues.append(contentsOf: logicalIssues)
        
        // 필터링된 데이터 생성
        let filteredData = applyFiltering(data, issues: issues)
        
        return ValidationResult(
            originalData: data,
            filteredData: filteredData,
            issues: issues,
            isValid: issues.isEmpty,
            confidenceScore: calculateConfidenceScore(issues: issues)
        )
    }
    
    // MARK: - Basic Range Validation
    
    /// 기본 범위 검증
    private func validateBasicRanges(_ data: RealtimeData) -> [ValidationIssue] {
        var issues: [ValidationIssue] = []
        
        // 걸음수 검증
        if !validationRules.isValidStepCount(data.stepCount) {
            issues.append(ValidationIssue(
                type: .rangeViolation,
                severity: .high,
                description: "걸음수가 유효 범위를 벗어남",
                affectedProperty: .stepCount,
                originalValue: Double(data.stepCount),
                suggestedValue: max(0, min(100000, data.stepCount))
            ))
        }
        
        // 속도 검증
        if !validationRules.isValidSpeed(data.currentSpeed) {
            issues.append(ValidationIssue(
                type: .rangeViolation,
                severity: .high,
                description: "속도가 유효 범위를 벗어남",
                affectedProperty: .speed,
                originalValue: data.currentSpeed,
                suggestedValue: max(0.0, min(50.0, data.currentSpeed))
            ))
        }
        
        // 보폭 검증
        if !validationRules.isValidStrideLength(data.strideLength) {
            issues.append(ValidationIssue(
                type: .rangeViolation,
                severity: .high,
                description: "보폭이 유효 범위를 벗어남",
                affectedProperty: .strideLength,
                originalValue: data.strideLength,
                suggestedValue: max(30.0, min(150.0, data.strideLength))
            ))
        }
        
        return issues
    }
    
    // MARK: - Outlier Detection
    
    /// 이상값 감지
    private func detectOutliers(_ data: RealtimeData) -> [ValidationIssue] {
        var issues: [ValidationIssue] = []
        
        guard recentDataHistory.count >= 3 else { return issues }
        
        let recentSpeeds = recentDataHistory.map { $0.currentSpeed }
        let recentStrides = recentDataHistory.map { $0.strideLength }
        
        // 속도 이상값 검증
        if isOutlier(value: data.currentSpeed, in: recentSpeeds) {
            issues.append(ValidationIssue(
                type: .outlierDetected,
                severity: .medium,
                description: "속도에서 이상값 감지됨",
                affectedProperty: .speed,
                originalValue: data.currentSpeed,
                suggestedValue: calculateMedian(recentSpeeds)
            ))
        }
        
        // 보폭 이상값 검증
        if isOutlier(value: data.strideLength, in: recentStrides) {
            issues.append(ValidationIssue(
                type: .outlierDetected,
                severity: .medium,
                description: "보폭에서 이상값 감지됨",
                affectedProperty: .strideLength,
                originalValue: data.strideLength,
                suggestedValue: calculateMedian(recentStrides)
            ))
        }
        
        return issues
    }
    
    /// 이상값 판정 (IQR 방법 사용)
    private func isOutlier(value: Double, in dataset: [Double]) -> Bool {
        guard dataset.count >= 3 else { return false }
        
        let sortedData = dataset.sorted()
        let q1Index = sortedData.count / 4
        let q3Index = (sortedData.count * 3) / 4
        
        let q1 = sortedData[q1Index]
        let q3 = sortedData[q3Index]
        let iqr = q3 - q1
        
        let lowerBound = q1 - (iqr * 1.5)
        let upperBound = q3 + (iqr * 1.5)
        
        return value < lowerBound || value > upperBound
    }
    
    // MARK: - Continuity Validation
    
    /// 데이터 연속성 검증
    private func validateDataContinuity(_ data: RealtimeData) -> [ValidationIssue] {
        var issues: [ValidationIssue] = []
        
        guard let lastData = recentDataHistory.last else { return issues }
        
        let timeInterval = data.timestamp.timeIntervalSince(lastData.timestamp)
        
        // 걸음수 연속성 검증
        if !validationRules.isReasonableStepChange(
            previous: lastData.stepCount,
            current: data.stepCount,
            timeInterval: timeInterval
        ) {
            issues.append(ValidationIssue(
                type: .continuityViolation,
                severity: .high,
                description: "걸음수 변화가 비합리적",
                affectedProperty: .stepCount,
                originalValue: Double(data.stepCount),
                suggestedValue: Double(lastData.stepCount + estimateReasonableStepIncrease(timeInterval))
            ))
        }
        
        // 급격한 속도 변화 검증
        let speedChange = abs(data.currentSpeed - lastData.currentSpeed)
        if speedChange > 5.0 && timeInterval < 2.0 { // 2초 내 5km/h 이상 변화
            issues.append(ValidationIssue(
                type: .suddenChange,
                severity: .medium,
                description: "급격한 속도 변화 감지",
                affectedProperty: .speed,
                originalValue: data.currentSpeed,
                suggestedValue: lastData.currentSpeed + (data.currentSpeed - lastData.currentSpeed) * 0.3
            ))
        }
        
        // 급격한 보폭 변화 검증
        let strideChange = abs(data.strideLength - lastData.strideLength)
        if strideChange > 20.0 && timeInterval < 2.0 { // 2초 내 20cm 이상 변화
            issues.append(ValidationIssue(
                type: .suddenChange,
                severity: .medium,
                description: "급격한 보폭 변화 감지",
                affectedProperty: .strideLength,
                originalValue: data.strideLength,
                suggestedValue: lastData.strideLength + (data.strideLength - lastData.strideLength) * 0.3
            ))
        }
        
        return issues
    }
    
    // MARK: - Logical Consistency Validation
    
    /// 논리적 일관성 검증
    private func validateLogicalConsistency(_ data: RealtimeData) -> [ValidationIssue] {
        var issues: [ValidationIssue] = []
        
        // 속도와 보폭의 논리적 관계 검증
        // 일반적으로 빠른 속도일 때 보폭이 더 길어야 함
        let expectedStrideForSpeed = estimateStrideFromSpeed(data.currentSpeed)
        let strideDifference = abs(data.strideLength - expectedStrideForSpeed)
        
        if strideDifference > 25.0 { // 25cm 이상 차이
            issues.append(ValidationIssue(
                type: .logicalInconsistency,
                severity: .low,
                description: "속도와 보폭의 비율이 비정상적",
                affectedProperty: .strideLength,
                originalValue: data.strideLength,
                suggestedValue: expectedStrideForSpeed
            ))
        }
        
        return issues
    }
    
    // MARK: - Data Filtering
    
    /// 필터링 적용
    private func applyFiltering(_ data: RealtimeData, issues: [ValidationIssue]) -> RealtimeData {
        guard !issues.isEmpty else { return data }
        
        var filteredStepCount = data.stepCount
        var filteredSpeed = data.currentSpeed
        var filteredStride = data.strideLength
        var isValid = true
        
        // 심각한 문제가 있으면 데이터를 무효로 처리
        let hasCriticalIssues = issues.contains { $0.severity == .high }
        if hasCriticalIssues {
            isValid = false
        }
        
        // 제안된 값으로 수정 적용
        for issue in issues where issue.severity != .low {
            switch issue.affectedProperty {
            case .stepCount:
                filteredStepCount = Int(issue.suggestedValue)
            case .speed:
                filteredSpeed = issue.suggestedValue
            case .strideLength:
                filteredStride = issue.suggestedValue
            }
        }
        
        // 필터링 통계 업데이트
        updateFilteringStatistics(originalData: data, issueCount: issues.count)
        
        return RealtimeData(
            timestamp: data.timestamp,
            stepCount: filteredStepCount,
            currentSpeed: filteredSpeed,
            strideLength: filteredStride,
            isValid: isValid
        )
    }
    
    // MARK: - Helper Methods
    
    /// 신뢰도 점수 계산
    private func calculateConfidenceScore(issues: [ValidationIssue]) -> Double {
        if issues.isEmpty { return 1.0 }
        
        let severityScore = issues.map { issue in
            switch issue.severity {
            case .high: return 0.3
            case .medium: return 0.1
            case .low: return 0.05
            }
        }.reduce(0, +)
        
        return max(0.0, 1.0 - severityScore)
    }
    
    /// 중간값 계산
    private func calculateMedian(_ values: [Double]) -> Double {
        let sorted = values.sorted()
        let count = sorted.count
        
        if count % 2 == 0 {
            return (sorted[count/2 - 1] + sorted[count/2]) / 2.0
        } else {
            return sorted[count/2]
        }
    }
    
    /// 속도로부터 예상 보폭 추정
    private func estimateStrideFromSpeed(_ speed: Double) -> Double {
        // 경험적 공식: 속도가 빠를수록 보폭이 길어짐
        let baseStride = 70.0 // cm
        let speedFactor = speed * 2.5 // km/h당 2.5cm 증가
        
        return max(50.0, min(120.0, baseStride + speedFactor))
    }
    
    /// 합리적인 걸음수 증가 추정
    private func estimateReasonableStepIncrease(_ timeInterval: TimeInterval) -> Int {
        // 최대 분당 180걸음 (빠른 달리기)
        let maxStepsPerMinute = 180.0
        let maxPossibleIncrease = Int(maxStepsPerMinute * (timeInterval / 60.0))
        
        return max(0, maxPossibleIncrease)
    }
    
    /// 검증 결과 업데이트
    private func updateValidationResults(_ result: ValidationResult) {
        DispatchQueue.main.async { [weak self] in
            self?.currentValidationResults.lastValidationResult = result
            self?.currentValidationResults.totalValidations += 1
            
            if !result.isValid {
                self?.currentValidationResults.invalidDataCount += 1
            }
        }
    }
    
    /// 데이터 히스토리 업데이트
    private func updateDataHistory(_ data: RealtimeData) {
        recentDataHistory.append(data)
        
        // 버퍼 크기 제한
        if recentDataHistory.count > historyBufferSize {
            recentDataHistory.removeFirst()
        }
    }
    
    /// 필터링 통계 업데이트
    private func updateFilteringStatistics(originalData: RealtimeData, issueCount: Int) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            self.filteringStatistics.totalDataPoints += 1
            
            if issueCount > 0 {
                self.filteringStatistics.filteredDataPoints += 1
            }
            
            // 필터링 비율 계산
            self.filteringStatistics.filteringRate = Double(self.filteringStatistics.filteredDataPoints) / Double(self.filteringStatistics.totalDataPoints)
        }
    }
    
    // MARK: - Sensor Permission Validation
    
    /// 센서 권한 상태 확인
    func validateSensorPermissions() -> SensorPermissionStatus {
        let motionAuthStatus = CMMotionActivityManager.authorizationStatus()
        let pedometerAvailable = CMPedometer.isStepCountingAvailable()
        let deviceMotionAvailable = CMMotionManager().isDeviceMotionAvailable
        
        var status = SensorPermissionStatus()
        
        // Motion & Fitness 권한 상태
        switch motionAuthStatus {
        case .authorized:
            status.motionPermissionGranted = true
            status.permissionMessage = "Motion & Fitness 권한이 허용됨"
        case .denied, .restricted:
            status.motionPermissionGranted = false
            status.permissionMessage = "Motion & Fitness 권한이 거부됨"
            status.needsPermissionRequest = true
        case .notDetermined:
            status.motionPermissionGranted = false
            status.permissionMessage = "Motion & Fitness 권한 요청 필요"
            status.needsPermissionRequest = true
        @unknown default:
            status.motionPermissionGranted = false
            status.permissionMessage = "알 수 없는 권한 상태"
        }
        
        // 센서 가용성 확인
        status.stepCountingAvailable = pedometerAvailable
        status.deviceMotionAvailable = deviceMotionAvailable
        
        if !pedometerAvailable {
            status.availabilityMessage = "걸음수 센서를 사용할 수 없습니다"
        } else if !deviceMotionAvailable {
            status.availabilityMessage = "기기 모션 센서를 사용할 수 없습니다"
        } else {
            status.availabilityMessage = "모든 센서가 사용 가능합니다"
        }
        
        return status
    }
    
    /// 검증 활성화/비활성화
    func setValidationEnabled(_ enabled: Bool) {
        isValidationEnabled = enabled
        
        if !enabled {
            // 검증 비활성화 시 히스토리 클리어
            recentDataHistory.removeAll()
        }
    }
    
    /// 검증 통계 초기화
    func resetValidationStatistics() {
        currentValidationResults = ValidationResults()
        filteringStatistics = FilteringStatistics()
    }
}

// MARK: - Data Structures

/// 검증 결과
struct ValidationResult {
    let originalData: RealtimeData
    let filteredData: RealtimeData
    let issues: [ValidationIssue]
    let isValid: Bool
    let confidenceScore: Double // 0.0 ~ 1.0
    let timestamp: Date
    
    init(originalData: RealtimeData, filteredData: RealtimeData, issues: [ValidationIssue], isValid: Bool, confidenceScore: Double) {
        self.originalData = originalData
        self.filteredData = filteredData
        self.issues = issues
        self.isValid = isValid
        self.confidenceScore = confidenceScore
        self.timestamp = Date()
    }
}

/// 검증 이슈
struct ValidationIssue {
    let type: ValidationType
    let severity: ValidationSeverity
    let description: String
    let affectedProperty: DataProperty
    let originalValue: Double
    let suggestedValue: Double
}

/// 검증 타입
enum ValidationType {
    case rangeViolation      // 범위 위반
    case outlierDetected     // 이상값 감지
    case continuityViolation // 연속성 위반
    case suddenChange        // 급격한 변화
    case logicalInconsistency // 논리적 비일관성
}

/// 검증 심각도
enum ValidationSeverity {
    case high    // 데이터를 무효화해야 함
    case medium  // 수정 적용 권장
    case low     // 경고만 표시
}

/// 데이터 속성
enum DataProperty {
    case stepCount
    case speed
    case strideLength
}

/// 검증 결과 통계
struct ValidationResults {
    var lastValidationResult: ValidationResult?
    var totalValidations: Int = 0
    var invalidDataCount: Int = 0
    
    var validationSuccessRate: Double {
        guard totalValidations > 0 else { return 0.0 }
        return Double(totalValidations - invalidDataCount) / Double(totalValidations)
    }
}

/// 필터링 통계
struct FilteringStatistics {
    var totalDataPoints: Int = 0
    var filteredDataPoints: Int = 0
    var filteringRate: Double = 0.0
    
    var filteringRatePercentage: String {
        return String(format: "%.1f%%", filteringRate * 100)
    }
}

/// 센서 권한 상태
struct SensorPermissionStatus {
    var motionPermissionGranted: Bool = false
    var stepCountingAvailable: Bool = false
    var deviceMotionAvailable: Bool = false
    var needsPermissionRequest: Bool = false
    var permissionMessage: String = ""
    var availabilityMessage: String = ""
    
    var isFullyAvailable: Bool {
        return motionPermissionGranted && stepCountingAvailable && deviceMotionAvailable
    }
}