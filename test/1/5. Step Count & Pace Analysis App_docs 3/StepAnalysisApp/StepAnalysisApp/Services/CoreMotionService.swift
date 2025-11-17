import Foundation
import CoreMotion
import Combine

@MainActor
class CoreMotionService: ObservableObject {
    private let pedometer = CMPedometer()
    private let motionManager = CMMotionManager()
    
    @Published var isAuthorized = false
    @Published var isActive = false
    @Published var currentSteps = 0
    @Published var currentSpeed: Double = 0.0 // km/h
    @Published var currentStride: Double = 0.0 // cm
    @Published var error: CoreMotionError?
    
    // Data filtering properties
    private let speedSmoothingFactor: Double = 0.3
    private let strideSmoothingFactor: Double = 0.3
    private var previousFilteredSpeed: Double = 0.0
    private var previousFilteredStride: Double = 0.0
    
    enum CoreMotionError: LocalizedError {
        case notAuthorized
        case notAvailable
        case sensorActivationFailed
        case unknown(String)
        
        var errorDescription: String? {
            switch self {
            case .notAuthorized:
                return "Motion & Fitness 권한이 필요합니다. 설정에서 권한을 허용해주세요."
            case .notAvailable:
                return "이 기기에서는 걸음 측정이 지원되지 않습니다."
            case .sensorActivationFailed:
                return "센서를 활성화할 수 없습니다. 기기를 재시작해주세요."
            case .unknown(let message):
                return message
            }
        }
    }
    
    init() {
        checkAuthorization()
    }
    
    // Check Motion & Fitness permission
    private func checkAuthorization() {
        let status = CMPedometer.authorizationStatus()
        
        switch status {
        case .authorized:
            isAuthorized = true
            error = nil
        case .denied, .restricted:
            isAuthorized = false
            error = .notAuthorized
        case .notDetermined:
            // Will be determined when we start pedometer
            isAuthorized = false
        @unknown default:
            isAuthorized = false
            error = .unknown("Unknown authorization status")
        }
    }
    
    // Start pedometer with 0.5 second activation requirement
    func startMeasurement() async throws {
        guard CMPedometer.isStepCountingAvailable() else {
            throw CoreMotionError.notAvailable
        }
        
        // Reset values
        currentSteps = 0
        currentSpeed = 0.0
        currentStride = 0.0
        previousFilteredSpeed = 0.0
        previousFilteredStride = 0.0
        error = nil
        
        // Start pedometer with activation time tracking
        let activationStartTime = Date()
        
        return try await withCheckedThrowingContinuation { continuation in
            pedometer.startUpdates(from: Date()) { [weak self] data, error in
                Task { @MainActor in
                    guard let self = self else { return }
                    
                    if let error = error {
                        let activationTime = Date().timeIntervalSince(activationStartTime)
                        
                        // Check if error occurred after 0.5 seconds (successful activation)
                        if activationTime >= 0.5 {
                            // Sensor was activated but encountered error later
                            self.error = .unknown(error.localizedDescription)
                        } else {
                            // Failed to activate within 0.5 seconds
                            self.error = .sensorActivationFailed
                            continuation.resume(throwing: CoreMotionError.sensorActivationFailed)
                            return
                        }
                    }
                    
                    if let data = data {
                        let activationTime = Date().timeIntervalSince(activationStartTime)
                        
                        // Update authorization status
                        if !self.isAuthorized && CMPedometer.authorizationStatus() == .authorized {
                            self.isAuthorized = true
                        }
                        
                        // Update current data
                        self.updateMeasurements(from: data)
                        
                        // Mark as active and complete continuation if within 0.5 seconds
                        if !self.isActive && activationTime <= 0.5 {
                            self.isActive = true
                            continuation.resume()
                        }
                    }
                }
            }
        }
    }
    
    // Stop measurement
    func stopMeasurement() {
        pedometer.stopUpdates()
        isActive = false
    }
    
    // Pause measurement (same as stop for CoreMotion)
    func pauseMeasurement() {
        stopMeasurement()
    }
    
    // Resume measurement
    func resumeMeasurement() async throws {
        try await startMeasurement()
    }
    
    // Update measurements with data filtering
    private func updateMeasurements(from data: CMPedometerData) {
        // Update steps (no filtering needed)
        currentSteps = data.numberOfSteps.intValue
        
        // Update speed with filtering (convert m/s to km/h)
        if let currentPace = data.currentPace?.doubleValue {
            // Current pace is in s/m, convert to km/h
            let rawSpeed = currentPace > 0 ? 3.6 / currentPace : 0.0
            currentSpeed = applyLowPassFilter(
                newValue: rawSpeed,
                previousValue: previousFilteredSpeed,
                smoothingFactor: speedSmoothingFactor
            )
            previousFilteredSpeed = currentSpeed
        }
        
        // Update stride length with filtering (convert m to cm)
        if let averageActivePace = data.averageActivePace?.doubleValue {
            // Estimate stride length from pace (this is an approximation)
            let estimatedStrideInMeters = averageActivePace > 0 ? 1.0 / averageActivePace : 0.0
            let rawStride = estimatedStrideInMeters * 100 // convert to cm
            
            currentStride = applyLowPassFilter(
                newValue: rawStride,
                previousValue: previousFilteredStride,
                smoothingFactor: strideSmoothingFactor
            )
            previousFilteredStride = currentStride
        }
    }
    
    // Low-pass filter for data smoothing
    private func applyLowPassFilter(newValue: Double, previousValue: Double, smoothingFactor: Double) -> Double {
        return smoothingFactor * newValue + (1.0 - smoothingFactor) * previousValue
    }
    
    // Request permission explicitly
    func requestPermission() async -> Bool {
        return await withCheckedContinuation { continuation in
            // Start a temporary pedometer to trigger permission request
            let tempPedometer = CMPedometer()
            tempPedometer.startUpdates(from: Date()) { [weak self] data, error in
                Task { @MainActor in
                    tempPedometer.stopUpdates()
                    
                    self?.checkAuthorization()
                    continuation.resume(returning: self?.isAuthorized ?? false)
                }
            }
        }
    }
    
    // Open settings for permission
    func openSettings() {
        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsURL)
        }
    }
}