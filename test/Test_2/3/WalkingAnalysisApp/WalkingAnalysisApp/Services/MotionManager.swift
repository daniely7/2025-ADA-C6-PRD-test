import Foundation
import CoreMotion
import Combine

class MotionManager: ObservableObject {
    private let motionManager = CMMotionManager()
    private let pedometer = CMPedometer()
    
    @Published var stepCount: Int = 0
    @Published var speed: Double = 0.0
    @Published var strideLength: Double = 0.0
    @Published var isActive: Bool = false
    @Published var errorMessage: String?
    
    private var startDate: Date?
    private var timer: Timer?
    
    init() {
        requestPermissions()
    }
    
    private func requestPermissions() {
        guard CMPedometer.isStepCountingAvailable() else {
            errorMessage = "센서를 활성화할 수 없습니다. 기기를 재시작해주세요."
            return
        }
    }
    
    func startMeasurement() {
        guard CMPedometer.isStepCountingAvailable() else {
            errorMessage = "센서를 활성화할 수 없습니다. 기기를 재시작해주세요."
            return
        }
        
        startDate = Date()
        isActive = true
        errorMessage = nil
        
        pedometer.startUpdates(from: startDate!) { [weak self] data, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.errorMessage = "센서를 활성화할 수 없습니다. 기기를 재시작해주세요."
                    self?.isActive = false
                    return
                }
                
                guard let data = data else { return }
                
                self?.stepCount = data.numberOfSteps.intValue
                self?.speed = data.currentPace?.doubleValue ?? 0.0
                
                if self?.speed ?? 0.0 > 0 {
                    self?.speed = 3.6 / (self?.speed ?? 1.0)
                }
                
                self?.strideLength = data.averageActivePace?.doubleValue ?? 0.0
                if self?.strideLength ?? 0.0 > 0 {
                    self?.strideLength = 100 / (self?.strideLength ?? 1.0)
                }
            }
        }
        
        startRealtimeUpdates()
    }
    
    func pauseMeasurement() {
        isActive = false
        pedometer.stopUpdates()
        timer?.invalidate()
        timer = nil
    }
    
    func resumeMeasurement() {
        guard let startDate = startDate else {
            startMeasurement()
            return
        }
        
        isActive = true
        
        pedometer.startUpdates(from: startDate) { [weak self] data, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.errorMessage = "센서를 활성화할 수 없습니다. 기기를 재시작해주세요."
                    self?.isActive = false
                    return
                }
                
                guard let data = data else { return }
                
                self?.stepCount = data.numberOfSteps.intValue
                self?.speed = data.currentPace?.doubleValue ?? 0.0
                
                if self?.speed ?? 0.0 > 0 {
                    self?.speed = 3.6 / (self?.speed ?? 1.0)
                }
                
                self?.strideLength = data.averageActivePace?.doubleValue ?? 0.0
                if self?.strideLength ?? 0.0 > 0 {
                    self?.strideLength = 100 / (self?.strideLength ?? 1.0)
                }
            }
        }
        
        startRealtimeUpdates()
    }
    
    func stopMeasurement() {
        isActive = false
        pedometer.stopUpdates()
        timer?.invalidate()
        timer = nil
        startDate = nil
    }
    
    private func startRealtimeUpdates() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            
        }
    }
    
    func getCurrentDataPoint() -> DataPoint {
        return DataPoint(
            stepCount: stepCount,
            speed: speed,
            strideLength: strideLength
        )
    }
    
    var averageSpeed: Double {
        return speed
    }
    
    var averageStrideLength: Double {
        return strideLength
    }
}