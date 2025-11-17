import Foundation
import CoreMotion
import Combine

protocol MotionServiceProtocol {
    var isAuthorized: Bool { get }
    var currentStepCount: Int { get }
    var currentSpeed: Double { get }
    var currentStride: Double { get }
    
    func requestAuthorization() async -> Bool
    func startTracking()
    func stopTracking()
    func pauseTracking()
    func resumeTracking()
}

@MainActor
class MotionService: MotionServiceProtocol, ObservableObject {
    private let pedometer = CMPedometer()
    private let motionManager = CMMotionManager()
    private var baselineStepCount: Int = 0
    private var isTracking = false
    private var isPaused = false
    private var trackingStartTime: Date?
    
    @Published var isAuthorized = false
    @Published var currentStepCount = 0
    @Published var currentSpeed: Double = 0.0
    @Published var currentStride: Double = 0.0
    @Published var errorMessage: String?
    
    private var updateTimer: Timer?
    
    init() {
        checkAuthorizationStatus()
    }
    
    deinit {
        stopTracking()
    }
    
    private func checkAuthorizationStatus() {
        isAuthorized = CMPedometer.isStepCountingAvailable() && 
                      CMPedometer.isDistanceAvailable() &&
                      CMPedometer.isPaceAvailable()
    }
    
    func requestAuthorization() async -> Bool {
        guard CMPedometer.isStepCountingAvailable() else {
            await MainActor.run {
                errorMessage = "걸음 측정이 이 기기에서 지원되지 않습니다."
                isAuthorized = false
            }
            return false
        }
        
        return await withCheckedContinuation { continuation in
            let testStartDate = Date()
            pedometer.queryPedometerData(from: testStartDate, to: Date()) { [weak self] data, error in
                Task { @MainActor in
                    if let error = error as NSError? {
                        let errorCode = CMErrorCode(rawValue: error.code) ?? .unknown
                        switch errorCode {
                        case .motionActivityNotAuthorized:
                            self?.errorMessage = "Motion & Fitness 권한이 필요합니다. 설정에서 권한을 허용해주세요."
                            self?.isAuthorized = false
                        case .motionActivityNotAvailable:
                            self?.errorMessage = "Motion 센서를 사용할 수 없습니다."
                            self?.isAuthorized = false
                        default:
                            self?.errorMessage = "센서를 활성화할 수 없습니다. 기기를 재시작해주세요."
                            self?.isAuthorized = false
                        }
                        continuation.resume(returning: false)
                    } else {
                        self?.isAuthorized = true
                        self?.errorMessage = nil
                        continuation.resume(returning: true)
                    }
                }
            }
        }
    }
    
    func startTracking() {
        guard isAuthorized else { 
            errorMessage = "Motion 권한이 필요합니다."
            return 
        }
        
        guard !isTracking else { return }
        
        trackingStartTime = Date()
        isTracking = true
        isPaused = false
        baselineStepCount = 0
        currentStepCount = 0
        currentSpeed = 0.0
        currentStride = 0.0
        
        startPedometerUpdates()
        startMotionUpdates()
        startUpdateTimer()
    }
    
    func stopTracking() {
        isTracking = false
        isPaused = false
        trackingStartTime = nil
        
        pedometer.stopUpdates()
        motionManager.stopDeviceMotionUpdates()
        updateTimer?.invalidate()
        updateTimer = nil
    }
    
    func pauseTracking() {
        guard isTracking && !isPaused else { return }
        isPaused = true
        pedometer.stopUpdates()
        motionManager.stopDeviceMotionUpdates()
        updateTimer?.invalidate()
    }
    
    func resumeTracking() {
        guard isTracking && isPaused else { return }
        isPaused = false
        startPedometerUpdates()
        startMotionUpdates()
        startUpdateTimer()
    }
    
    private func startPedometerUpdates() {
        guard let startTime = trackingStartTime else { return }
        
        pedometer.startUpdates(from: startTime) { [weak self] pedometerData, error in
            Task { @MainActor in
                guard let self = self else { return }
                
                if let error = error {
                    self.handleError(error)
                    return
                }
                
                guard let data = pedometerData else { return }
                
                if self.baselineStepCount == 0 {
                    self.baselineStepCount = data.numberOfSteps.intValue
                }
                
                self.currentStepCount = max(0, data.numberOfSteps.intValue - self.baselineStepCount)
                
                if let pace = data.currentPace?.doubleValue {
                    // pace is in seconds per meter, convert to km/h
                    self.currentSpeed = 3.6 / pace
                }
                
                if let distance = data.distance?.doubleValue, self.currentStepCount > 0 {
                    // Calculate stride length in cm
                    self.currentStride = (distance * 100) / Double(self.currentStepCount)
                }
                
                self.currentSpeed = ValidationHelper.sanitizeSpeed(self.currentSpeed)
                self.currentStride = ValidationHelper.sanitizeStride(self.currentStride)
            }
        }
    }
    
    private func startMotionUpdates() {
        guard motionManager.isDeviceMotionAvailable else { return }
        
        motionManager.deviceMotionUpdateInterval = 0.1
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motionData, error in
            guard let self = self else { return }
            
            if let error = error {
                self.handleError(error)
                return
            }
            
            // Additional motion processing could be added here
            // for more sophisticated stride detection
        }
    }
    
    private func startUpdateTimer() {
        updateTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self = self, self.isTracking && !self.isPaused else { return }
                
                // Trigger UI updates even if pedometer data hasn't changed
                self.objectWillChange.send()
            }
        }
    }
    
    private func handleError(_ error: Error) {
        let nsError = error as NSError
        let errorCode = CMErrorCode(rawValue: nsError.code) ?? .unknown
        
        switch errorCode {
        case .motionActivityNotAuthorized:
            errorMessage = "Motion & Fitness 권한이 필요합니다."
        case .motionActivityNotAvailable:
            errorMessage = "Motion 센서를 사용할 수 없습니다."
        default:
            errorMessage = "센서 오류가 발생했습니다: \(nsError.localizedDescription)"
        }
    }
    
    // Helper methods for formatted display
    var formattedStepCount: String {
        return ValidationHelper.formatStepCount(Int32(currentStepCount))
    }
    
    var formattedSpeed: String {
        return ValidationHelper.formatSpeed(currentSpeed) + " km/h"
    }
    
    var formattedStride: String {
        return ValidationHelper.formatStride(currentStride) + " cm"
    }
}