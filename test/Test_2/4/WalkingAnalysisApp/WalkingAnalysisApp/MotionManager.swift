import Foundation
import CoreMotion
import Combine
import UIKit

class MotionManager: NSObject, ObservableObject {
    private let pedometer = CMPedometer()
    private let motionManager = CMMotionManager()
    private var timer: Timer?
    
    @Published var isTracking = false
    @Published var isPaused = false
    @Published var totalSteps: Int = 0
    @Published var currentSpeed: Double = 0.0
    @Published var currentStrideLength: Double = 0.0
    @Published var averageSpeed: Double = 0.0
    @Published var averageStrideLength: Double = 0.0
    @Published var dataPoints: [WalkingDataPointData] = []
    @Published var sessionStartTime: Date?
    @Published var errorMessage: String?
    
    private var speedReadings: [Double] = []
    private var strideLengthReadings: [Double] = []
    private var lastStepCount: Int = 0
    private var sessionStartSteps: Int = 0
    
    override init() {
        super.init()
        checkPermissions()
        setupBackgroundHandling()
    }
    
    private func checkPermissions() {
        guard CMPedometer.isStepCountingAvailable() else {
            errorMessage = "걸음 측정이 지원되지 않는 기기입니다."
            return
        }
        
        guard CMMotionManager().isDeviceMotionAvailable else {
            errorMessage = "모션 센서를 사용할 수 없습니다."
            return
        }
    }
    
    func startTracking() {
        guard !isTracking else { return }
        
        guard CMPedometer.isStepCountingAvailable() else {
            errorMessage = "센서를 활성화할 수 없습니다. 기기를 재시작해주세요."
            return
        }
        
        isTracking = true
        isPaused = false
        sessionStartTime = Date()
        totalSteps = 0
        currentSpeed = 0.0
        currentStrideLength = 0.0
        speedReadings.removeAll()
        strideLengthReadings.removeAll()
        dataPoints.removeAll()
        errorMessage = nil
        
        startPedometerTracking()
        startMotionTracking()
        startDataCollection()
    }
    
    func pauseTracking() {
        if isPaused {
            resumeTracking()
        } else {
            isPaused = true
            stopSensors()
        }
    }
    
    private func resumeTracking() {
        guard isTracking else { return }
        
        isPaused = false
        startPedometerTracking()
        startMotionTracking()
        startDataCollection()
    }
    
    func stopTracking() {
        isTracking = false
        isPaused = false
        stopSensors()
        calculateAverages()
    }
    
    private func stopSensors() {
        pedometer.stopUpdates()
        motionManager.stopDeviceMotionUpdates()
        timer?.invalidate()
        timer = nil
    }
    
    private func startPedometerTracking() {
        guard let startTime = sessionStartTime else { return }
        
        pedometer.startUpdates(from: startTime) { [weak self] data, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.errorMessage = "센서 오류: \(error.localizedDescription)"
                    return
                }
                
                guard let data = data else { return }
                
                self?.totalSteps = data.numberOfSteps.intValue
                
                if let distance = data.distance?.doubleValue,
                   let timeInterval = self?.sessionStartTime?.timeIntervalSinceNow {
                    let hours = abs(timeInterval) / 3600
                    if hours > 0 {
                        self?.currentSpeed = (distance / 1000) / hours
                    }
                }
                
                if let averagePace = data.averageActivePace?.doubleValue,
                   averagePace > 0 {
                    self?.currentStrideLength = (self?.currentSpeed ?? 0) * 1000 / (averagePace * 60)
                }
            }
        }
    }
    
    private func startMotionTracking() {
        guard motionManager.isDeviceMotionAvailable else { return }
        
        motionManager.deviceMotionUpdateInterval = 0.1
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, error in
            if let error = error {
                self?.errorMessage = "모션 센서 오류: \(error.localizedDescription)"
                return
            }
        }
    }
    
    private func startDataCollection() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self, !self.isPaused else { return }
            
            self.speedReadings.append(self.currentSpeed)
            self.strideLengthReadings.append(self.currentStrideLength)
            
            let dataPoint = WalkingDataPointData(
                timestamp: Date(),
                stepCount: self.totalSteps,
                speed: self.currentSpeed,
                strideLength: self.currentStrideLength
            )
            
            self.dataPoints.append(dataPoint)
        }
    }
    
    private func calculateAverages() {
        if !speedReadings.isEmpty {
            averageSpeed = speedReadings.reduce(0, +) / Double(speedReadings.count)
        }
        
        if !strideLengthReadings.isEmpty {
            averageStrideLength = strideLengthReadings.reduce(0, +) / Double(strideLengthReadings.count)
        }
    }
    
    private func setupBackgroundHandling() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidEnterBackground),
            name: UIApplication.didEnterBackgroundNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appWillEnterForeground),
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )
    }
    
    @objc private func appDidEnterBackground() {
        if isTracking && !isPaused {
            pauseTracking()
        }
    }
    
    @objc private func appWillEnterForeground() {
        if isTracking && isPaused {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                // 사용자에게 재개할지 묻는 로직은 뷰에서 처리
            }
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

struct WalkingDataPointData {
    let timestamp: Date
    let stepCount: Int
    let speed: Double
    let strideLength: Double
}