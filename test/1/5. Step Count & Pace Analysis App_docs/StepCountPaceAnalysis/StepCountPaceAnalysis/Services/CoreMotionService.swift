import Foundation
import CoreMotion
import Combine

class CoreMotionService: ObservableObject {
    private let motionManager = CMMotionManager()
    private let pedometer = CMPedometer()
    private var cancellables = Set<AnyCancellable>()
    
    @Published var isAuthorized = false
    @Published var currentSteps: Int = 0
    @Published var currentSpeed: Double = 0.0 // km/h
    @Published var currentStride: Double = 0.0 // cm
    @Published var isActive = false
    
    private var sessionStartTime: Date?
    private var lastStepCount: Int = 0
    private var lastUpdateTime: Date?
    
    init() {
        checkAuthorization()
    }
    
    // MARK: - Authorization
    func checkAuthorization() {
        switch CMMotionActivityManager.authorizationStatus() {
        case .authorized:
            isAuthorized = true
        case .denied, .restricted:
            isAuthorized = false
        case .notDetermined:
            requestAuthorization()
        @unknown default:
            isAuthorized = false
        }
    }
    
    private func requestAuthorization() {
        // Motion & Fitness 권한 요청을 위해 pedometer 쿼리 실행
        let now = Date()
        let oneSecondAgo = now.addingTimeInterval(-1)
        
        pedometer.queryPedometerData(from: oneSecondAgo, to: now) { [weak self] (data, error) in
            DispatchQueue.main.async {
                if error == nil {
                    self?.isAuthorized = true
                } else if let error = error as? CMError {
                    switch error.code {
                    case .motionActivityNotAuthorized, .motionActivityNotAvailable:
                        self?.isAuthorized = false
                    default:
                        self?.isAuthorized = false
                    }
                }
            }
        }
    }
    
    // MARK: - Sensor Control
    func startMonitoring() {
        guard isAuthorized else {
            print("Motion & Fitness 권한이 필요합니다.")
            return
        }
        
        guard !isActive else { return }
        
        sessionStartTime = Date()
        lastStepCount = 0
        lastUpdateTime = Date()
        isActive = true
        
        startPedometerUpdates()
        startDeviceMotionUpdates()
    }
    
    func stopMonitoring() {
        isActive = false
        pedometer.stopUpdates()
        motionManager.stopDeviceMotionUpdates()
        
        // 상태 초기화
        sessionStartTime = nil
        lastUpdateTime = nil
    }
    
    func pauseMonitoring() {
        isActive = false
        pedometer.stopUpdates()
        motionManager.stopDeviceMotionUpdates()
    }
    
    func resumeMonitoring() {
        guard isAuthorized && !isActive else { return }
        
        isActive = true
        startPedometerUpdates()
        startDeviceMotionUpdates()
    }
    
    // MARK: - Pedometer Updates
    private func startPedometerUpdates() {
        guard let startTime = sessionStartTime else { return }
        
        pedometer.startUpdates(from: startTime) { [weak self] (data, error) in
            guard let self = self, let data = data, error == nil else {
                print("Pedometer 업데이트 오류: \(error?.localizedDescription ?? "Unknown error")")
                return
            }
            
            DispatchQueue.main.async {
                self.updateStepData(from: data)
            }
        }
    }
    
    private func updateStepData(from data: CMPedometerData) {
        currentSteps = data.numberOfSteps.intValue
        
        // 속도 계산 (거리 정보가 있는 경우)
        if let distance = data.distance?.doubleValue {
            let timeInterval = data.endDate.timeIntervalSince(data.startDate)
            if timeInterval > 0 {
                // m/s를 km/h로 변환
                currentSpeed = (distance / timeInterval) * 3.6
            }
        } else {
            // 거리 정보가 없는 경우 걸음수 기반 속도 추정
            estimateSpeedFromSteps(data)
        }
        
        // 보폭 계산
        calculateStride(from: data)
        
        lastUpdateTime = Date()
    }
    
    // MARK: - Device Motion Updates
    private func startDeviceMotionUpdates() {
        guard motionManager.isDeviceMotionAvailable else { return }
        
        motionManager.deviceMotionUpdateInterval = 0.1 // 0.1초마다 업데이트
        
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] (motion, error) in
            guard let self = self, let motion = motion, error == nil else {
                return
            }
            
            // 가속도 데이터를 사용한 보완적인 계산 가능
            // 현재는 pedometer 데이터를 주로 사용
        }
    }
    
    // MARK: - Calculations
    private func estimateSpeedFromSteps(_ data: CMPedometerData) {
        let timeInterval = data.endDate.timeIntervalSince(data.startDate)
        let steps = data.numberOfSteps.intValue
        
        if timeInterval > 0 && steps > 0 {
            let stepsPerSecond = Double(steps) / timeInterval
            let estimatedStrideLength = 0.7 // 평균 보폭 0.7m 가정
            let speedMeterPerSecond = stepsPerSecond * estimatedStrideLength
            currentSpeed = speedMeterPerSecond * 3.6 // km/h로 변환
        }
    }
    
    private func calculateStride(from data: CMPedometerData) {
        if let averageActivePace = data.averageActivePace?.doubleValue {
            // averageActivePace는 초/걸음 단위
            // 일반적인 걸음 빈도로부터 보폭 추정
            let paceMinutesPerStep = averageActivePace / 60.0
            
            if paceMinutesPerStep > 0 {
                // 경험적 공식을 사용한 보폭 계산
                // 일반적으로 빠른 걸음일수록 보폭이 길어짐
                let basePace = 0.5 // 기준 페이스 (분/걸음)
                let baseStride = 70.0 // 기준 보폭 (cm)
                
                if paceMinutesPerStep < basePace {
                    // 빠른 걸음
                    currentStride = baseStride + (basePace - paceMinutesPerStep) * 40
                } else {
                    // 느린 걸음
                    currentStride = baseStride - (paceMinutesPerStep - basePace) * 20
                }
                
                // 보폭 범위 제한 (50-100cm)
                currentStride = max(50.0, min(100.0, currentStride))
            }
        } else {
            // averageActivePace 정보가 없는 경우 속도 기반 추정
            if currentSpeed > 0 {
                // 속도와 걸음 빈도를 통한 보폭 계산
                let speedMeterPerSecond = currentSpeed / 3.6
                let estimatedStepsPerSecond = speedMeterPerSecond / 0.7 // 가정된 평균 보폭
                
                if estimatedStepsPerSecond > 0 {
                    currentStride = (speedMeterPerSecond / estimatedStepsPerSecond) * 100 // cm로 변환
                    currentStride = max(50.0, min(100.0, currentStride))
                }
            } else {
                currentStride = 70.0 // 기본값
            }
        }
    }
    
    // MARK: - Data Filtering
    func applyDataFiltering(speed: Double, stride: Double) -> (speed: Double, stride: Double) {
        // 이상값 필터링
        let filteredSpeed = max(0.0, min(20.0, speed)) // 0-20 km/h 범위
        let filteredStride = max(40.0, min(120.0, stride)) // 40-120 cm 범위
        
        return (speed: filteredSpeed, stride: filteredStride)
    }
    
    // MARK: - Current Data Point
    func getCurrentDataPoint() -> DataPoint? {
        guard isActive, let startTime = sessionStartTime else { return nil }
        
        let filtered = applyDataFiltering(speed: currentSpeed, stride: currentStride)
        
        return DataPoint(
            timestamp: Date(),
            stepCount: currentSteps,
            speed: filtered.speed,
            stride: filtered.stride
        )
    }
    
    // MARK: - Error Handling
    func handleError(_ error: Error) {
        print("CoreMotion 오류: \(error.localizedDescription)")
        
        if let cmError = error as? CMError {
            switch cmError.code {
            case .motionActivityNotAuthorized:
                isAuthorized = false
            case .motionActivityNotAvailable:
                print("Motion Activity를 사용할 수 없습니다.")
            default:
                print("기타 CoreMotion 오류: \(cmError.localizedDescription)")
            }
        }
        
        stopMonitoring()
    }
}