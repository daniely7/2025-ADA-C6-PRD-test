import Foundation
import CoreMotion
import UIKit

@MainActor
class ValidationService: ObservableObject {
    @Published var permissionStatus: PermissionStatus = .unknown
    @Published var deviceCapability: DeviceCapability = .unknown
    @Published var backgroundStatus: BackgroundStatus = .foreground
    
    enum PermissionStatus {
        case unknown
        case granted
        case denied
        case restricted
        
        var isGranted: Bool {
            return self == .granted
        }
        
        var needsRequest: Bool {
            return self == .unknown
        }
        
        var message: String {
            switch self {
            case .unknown:
                return "Motion & Fitness 권한 상태를 확인 중입니다."
            case .granted:
                return "권한이 허용되었습니다."
            case .denied:
                return "Motion & Fitness 권한이 필요합니다. 설정에서 권한을 허용해주세요."
            case .restricted:
                return "기기 제한으로 인해 Motion & Fitness를 사용할 수 없습니다."
            }
        }
    }
    
    enum DeviceCapability {
        case unknown
        case supported
        case notSupported
        
        var isSupported: Bool {
            return self == .supported
        }
        
        var message: String {
            switch self {
            case .unknown:
                return "기기 지원 여부를 확인 중입니다."
            case .supported:
                return "이 기기는 걸음 측정을 지원합니다."
            case .notSupported:
                return "이 기기에서는 걸음 측정이 지원되지 않습니다."
            }
        }
    }
    
    enum BackgroundStatus {
        case foreground
        case background
        case returning
        
        var shouldPauseMeasurement: Bool {
            return self == .background
        }
    }
    
    // Data validation ranges
    private let validStepRange: ClosedRange<Int> = 0...50000
    private let validSpeedRange: ClosedRange<Double> = 0.0...30.0 // km/h
    private let validStrideRange: ClosedRange<Double> = 0.0...300.0 // cm
    
    init() {
        checkDeviceCapability()
        checkPermissionStatus()
        setupBackgroundMonitoring()
    }
    
    // MARK: - Permission Validation
    
    func checkPermissionStatus() {
        let status = CMPedometer.authorizationStatus()
        
        switch status {
        case .authorized:
            permissionStatus = .granted
        case .denied:
            permissionStatus = .denied
        case .restricted:
            permissionStatus = .restricted
        case .notDetermined:
            permissionStatus = .unknown
        @unknown default:
            permissionStatus = .unknown
        }
    }
    
    func requestPermission() async -> Bool {
        // CMPedometer doesn't have explicit permission request
        // Permission is requested when starting updates
        return await withCheckedContinuation { continuation in
            let tempPedometer = CMPedometer()
            tempPedometer.startUpdates(from: Date()) { [weak self] _, error in
                Task { @MainActor in
                    tempPedometer.stopUpdates()
                    self?.checkPermissionStatus()
                    continuation.resume(returning: self?.permissionStatus.isGranted ?? false)
                }
            }
        }
    }
    
    // MARK: - Device Capability Validation
    
    func checkDeviceCapability() {
        deviceCapability = CMPedometer.isStepCountingAvailable() ? .supported : .notSupported
    }
    
    // MARK: - Data Validation
    
    func validateStepCount(_ steps: Int) -> ValidationResult {
        if validStepRange.contains(steps) {
            return .valid
        } else {
            return .invalid("걸음수가 유효하지 않습니다: \(steps)")
        }
    }
    
    func validateSpeed(_ speed: Double) -> ValidationResult {
        if validSpeedRange.contains(speed) {
            return .valid
        } else {
            return .invalid("속도가 유효하지 않습니다: \(speed) km/h")
        }
    }
    
    func validateStride(_ stride: Double) -> ValidationResult {
        if validStrideRange.contains(stride) {
            return .valid
        } else {
            return .invalid("보폭이 유효하지 않습니다: \(stride) cm")
        }
    }
    
    func validateSessionDuration(_ duration: TimeInterval) -> ValidationResult {
        // Minimum 1 second, maximum 24 hours
        if duration >= 1 && duration <= 86400 {
            return .valid
        } else {
            return .invalid("세션 지속 시간이 유효하지 않습니다: \(duration)초")
        }
    }
    
    // Comprehensive data validation
    func validateMeasurementData(steps: Int, speed: Double, stride: Double) -> ValidationResult {
        let stepValidation = validateStepCount(steps)
        if case .invalid(let message) = stepValidation {
            return .invalid(message)
        }
        
        let speedValidation = validateSpeed(speed)
        if case .invalid(let message) = speedValidation {
            return .invalid(message)
        }
        
        let strideValidation = validateStride(stride)
        if case .invalid(let message) = strideValidation {
            return .invalid(message)
        }
        
        return .valid
    }
    
    // MARK: - Background Status Monitoring
    
    private func setupBackgroundMonitoring() {
        NotificationCenter.default.addObserver(
            forName: UIApplication.willResignActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.backgroundStatus = .background
            }
        }
        
        NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.backgroundStatus = .returning
                
                // Reset to foreground after a brief moment
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    Task { @MainActor [weak self] in
                        self?.backgroundStatus = .foreground
                    }
                }
            }
        }
    }
    
    // MARK: - Error Message Generation
    
    func generateErrorMessage(for error: Error) -> String {
        if let nsError = error as NSError? {
            // Check if it's a CoreMotion error
            if nsError.domain == CMErrorDomain {
                switch nsError.code {
                case .motionActivityNotAuthorized:
                    return "Motion & Fitness 권한이 필요합니다. 설정에서 권한을 허용해주세요."
                case .motionActivityNotAvailable:
                    return "이 기기에서는 걸음 측정이 지원되지 않습니다."
                case .deviceRequiresMovement:
                    return "정확한 측정을 위해 움직여주세요."
                case .trueNorthNotAvailable:
                    return "나침반 기능을 사용할 수 없습니다."
                case .invalidParameter:
                    return "잘못된 매개변수입니다."
                case .invalidAction:
                    return "현재 상태에서는 이 작업을 수행할 수 없습니다."
                case .notAvailable:
                    return "서비스를 사용할 수 없습니다."
                case .notEntitled:
                    return "앱이 이 기능을 사용할 권한이 없습니다."
                default:
                    return "CoreMotion 오류가 발생했습니다: \(nsError.localizedDescription)"
                }
            }
        }
        
        return error.localizedDescription
    }
    
    // MARK: - System State Checks
    
    func canStartMeasurement() -> (canStart: Bool, reason: String?) {
        if !deviceCapability.isSupported {
            return (false, deviceCapability.message)
        }
        
        if !permissionStatus.isGranted {
            if permissionStatus.needsRequest {
                return (false, "권한 요청이 필요합니다.")
            } else {
                return (false, permissionStatus.message)
            }
        }
        
        return (true, nil)
    }
    
    func shouldShowPermissionAlert() -> Bool {
        return permissionStatus == .denied
    }
    
    func shouldShowCapabilityAlert() -> Bool {
        return deviceCapability == .notSupported
    }
    
    // MARK: - Settings Navigation
    
    func openSettings() {
        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsURL)
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - Supporting Types

enum ValidationResult {
    case valid
    case invalid(String)
    
    var isValid: Bool {
        if case .valid = self {
            return true
        }
        return false
    }
    
    var errorMessage: String? {
        if case .invalid(let message) = self {
            return message
        }
        return nil
    }
}