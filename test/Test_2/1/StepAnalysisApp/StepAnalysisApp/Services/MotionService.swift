import Foundation
import CoreMotion
import Combine

class MotionService: ObservableObject {
    private let motionManager = CMMotionManager()
    private let pedometer = CMPedometer()
    private var startDate: Date?
    private var timer: Timer?
    
    @Published var stepCount: Int = 0
    @Published var speed: Double = 0.0
    @Published var strideLength: Double = 0.0
    @Published var speedHistory: [Double] = []
    @Published var isTracking: Bool = false
    @Published var hasPermission: Bool = false
    
    private let maxHistoryPoints = 60
    
    init() {
        checkPermissions()
    }
    
    func checkPermissions() {
        hasPermission = CMPedometer.isStepCountingAvailable() && 
                       CMPedometer.isDistanceAvailable() &&
                       CMMotionManager().isDeviceMotionAvailable
    }
    
    func requestPermissions() async -> Bool {
        guard CMPedometer.isStepCountingAvailable() else { return false }
        
        return await withCheckedContinuation { continuation in
            let testDate = Date()
            pedometer.queryPedometerData(from: testDate, to: testDate) { _, error in
                DispatchQueue.main.async {
                    let granted = error == nil || 
                                 (error as? CMError)?.code != .motionActivityNotAuthorized
                    self.hasPermission = granted
                    continuation.resume(returning: granted)
                }
            }
        }
    }
    
    func startTracking() {
        guard hasPermission, !isTracking else { return }
        
        startDate = Date()
        isTracking = true
        speedHistory.removeAll()
        
        startPedometerUpdates()
        startMotionUpdates()
        startPeriodicUpdates()
    }
    
    func stopTracking() {
        pedometer.stopUpdates()
        motionManager.stopDeviceMotionUpdates()
        timer?.invalidate()
        timer = nil
        isTracking = false
    }
    
    private func startPedometerUpdates() {
        guard let startDate = startDate else { return }
        
        pedometer.startUpdates(from: startDate) { [weak self] data, error in
            DispatchQueue.main.async {
                guard let self = self, let data = data else { return }
                
                self.stepCount = data.numberOfSteps.intValue
                
                if let distance = data.distance?.doubleValue, 
                   let steps = data.numberOfSteps?.doubleValue,
                   steps > 0 {
                    self.strideLength = (distance * 100) / steps
                }
            }
        }
    }
    
    private func startMotionUpdates() {
        guard motionManager.isDeviceMotionAvailable else { return }
        
        motionManager.deviceMotionUpdateInterval = 0.1
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, error in
            guard let self = self, let motion = motion else { return }
            
            let gravity = motion.gravity
            let userAcceleration = motion.userAcceleration
            
            let totalAcceleration = sqrt(
                pow(userAcceleration.x - gravity.x, 2) +
                pow(userAcceleration.y - gravity.y, 2) +
                pow(userAcceleration.z - gravity.z, 2)
            )
            
            let estimatedSpeed = min(max(totalAcceleration * 3.6, 0.0), 15.0)
            
            DispatchQueue.main.async {
                self.speed = estimatedSpeed
            }
        }
    }
    
    private func startPeriodicUpdates() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            self.speedHistory.append(self.speed)
            
            if self.speedHistory.count > self.maxHistoryPoints {
                self.speedHistory.removeFirst()
            }
        }
    }
    
    func getCurrentStepData() -> StepData {
        return StepData(
            timestamp: Date(),
            stepCount: stepCount,
            speed: speed,
            strideLength: strideLength
        )
    }
}