//
//  MotionService.swift
//  StepAnalysisApp
//
//  Created by AI on 2025-11-16.
//

import Foundation
import CoreMotion
import Combine

enum MotionServiceState {
    case idle
    case measuring
    case paused
    case error(String)
}

struct MotionData {
    let stepCount: Int32
    let speed: Double // km/h
    let stride: Double // cm
    let timestamp: Date
}

class MotionService: ObservableObject {
    
    // MARK: - Published Properties
    @Published var state: MotionServiceState = .idle
    @Published var currentData = MotionData(stepCount: 0, speed: 0.0, stride: 0.0, timestamp: Date())
    @Published var isAuthorized = false
    
    // MARK: - Private Properties
    private let motionManager = CMMotionManager()
    private let pedometer = CMPedometer()
    private var motionUpdateTimer: Timer?
    private var startTime: Date?
    private var initialStepCount: Int = 0
    
    // Data streams
    private let motionDataSubject = PassthroughSubject<MotionData, Never>()
    var motionDataPublisher: AnyPublisher<MotionData, Never> {
        motionDataSubject.eraseToAnyPublisher()
    }
    
    // MARK: - Initialization
    init() {
        checkAuthorizationStatus()
        setupMotionManager()
    }
    
    // MARK: - Authorization
    private func checkAuthorizationStatus() {
        let status = CMMotionActivityManager.authorizationStatus()
        DispatchQueue.main.async {
            self.isAuthorized = status == .authorized
        }
    }
    
    func requestAuthorization() {
        guard CMPedometer.isStepCountingAvailable() else {
            DispatchQueue.main.async {
                self.state = .error("걸음수 측정을 사용할 수 없는 기기입니다.")
            }
            return
        }
        
        // CMPedometer의 권한은 사용 시 자동 요청됨
        DispatchQueue.main.async {
            self.isAuthorized = true
        }
    }
    
    // MARK: - Motion Manager Setup
    private func setupMotionManager() {
        guard motionManager.isDeviceMotionAvailable else { return }
        
        motionManager.deviceMotionUpdateInterval = 0.1 // 100ms 간격
    }
    
    // MARK: - Measurement Control
    func startMeasurement() {
        guard isAuthorized else {
            requestAuthorization()
            return
        }
        
        guard CMPedometer.isStepCountingAvailable() else {
            DispatchQueue.main.async {
                self.state = .error("센서를 활성화할 수 없습니다. 기기를 재시작해주세요.")
            }
            return
        }
        
        startTime = Date()
        initialStepCount = 0
        
        DispatchQueue.main.async {
            self.state = .measuring
        }
        
        // 걸음수 측정 시작
        startStepCounting()
        
        // 가속도계 데이터로 속도와 보폭 계산
        startMotionUpdates()
        
        // 실시간 업데이트 타이머
        startUpdateTimer()
    }
    
    func pauseMeasurement() {
        guard state == .measuring else { return }
        
        stopUpdates()
        
        DispatchQueue.main.async {
            self.state = .paused
        }
    }
    
    func resumeMeasurement() {
        guard state == .paused else { return }
        
        startStepCounting()
        startMotionUpdates()
        startUpdateTimer()
        
        DispatchQueue.main.async {
            self.state = .measuring
        }
    }
    
    func stopMeasurement() {
        stopUpdates()
        
        DispatchQueue.main.async {
            self.state = .idle
        }
    }
    
    // MARK: - Private Methods
    private func startStepCounting() {
        guard let startTime = startTime else { return }
        
        pedometer.startUpdates(from: startTime) { [weak self] data, error in
            guard let self = self, let data = data else {
                if let error = error {
                    DispatchQueue.main.async {
                        self?.state = .error("걸음수 측정 오류: \(error.localizedDescription)")
                    }
                }
                return
            }
            
            let stepCount = Int32(data.numberOfSteps.intValue)
            let validatedStepCount = ValidationRules.filteredStepCount(stepCount)
            
            DispatchQueue.main.async {
                self.updateStepCount(validatedStepCount)
            }
        }
    }
    
    private func startMotionUpdates() {
        guard motionManager.isDeviceMotionAvailable else { return }
        
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, error in
            guard let self = self, let motion = motion else { return }
            
            // 사용자 가속도 데이터를 이용해 속도와 보폭 추정
            let acceleration = motion.userAcceleration
            let speed = self.calculateSpeed(from: acceleration)
            let stride = self.calculateStride(from: acceleration)
            
            self.updateSpeedAndStride(speed: speed, stride: stride)
        }
    }
    
    private func startUpdateTimer() {
        motionUpdateTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.publishCurrentData()
        }
    }
    
    private func stopUpdates() {
        pedometer.stopUpdates()
        motionManager.stopDeviceMotionUpdates()
        motionUpdateTimer?.invalidate()
        motionUpdateTimer = nil
    }
    
    private func updateStepCount(_ stepCount: Int32) {
        currentData = MotionData(
            stepCount: stepCount,
            speed: currentData.speed,
            stride: currentData.stride,
            timestamp: Date()
        )
    }
    
    private func updateSpeedAndStride(speed: Double, stride: Double) {
        let validatedSpeed = ValidationRules.filteredSpeed(speed)
        let validatedStride = ValidationRules.filteredStride(stride)
        
        currentData = MotionData(
            stepCount: currentData.stepCount,
            speed: validatedSpeed,
            stride: validatedStride,
            timestamp: Date()
        )
    }
    
    private func publishCurrentData() {
        motionDataSubject.send(currentData)
    }
    
    // MARK: - Calculation Methods
    private func calculateSpeed(from acceleration: CMAcceleration) -> Double {
        // 가속도 크기 계산
        let magnitude = sqrt(pow(acceleration.x, 2) + pow(acceleration.y, 2) + pow(acceleration.z, 2))
        
        // 간단한 속도 추정 (실제로는 더 복잡한 알고리즘 필요)
        // 가속도 크기를 속도로 변환하는 경험적 공식
        let speed = max(0, min(20.0, magnitude * 3.6 * 2.5)) // km/h로 변환
        
        return speed
    }
    
    private func calculateStride(from acceleration: CMAcceleration) -> Double {
        // 가속도 크기 기반 보폭 추정
        let magnitude = sqrt(pow(acceleration.x, 2) + pow(acceleration.y, 2) + pow(acceleration.z, 2))
        
        // 경험적 보폭 공식 (일반적인 보폭 범위로 매핑)
        let stride = max(30.0, min(150.0, 60.0 + magnitude * 30.0)) // cm
        
        return stride
    }
    
    deinit {
        stopMeasurement()
    }
}