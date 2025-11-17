//
//  MeasurementViewModel.swift
//  StepAnalysisApp
//
//  Created by AI on 2025-11-16.
//

import Foundation
import CoreData
import Combine

class MeasurementViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var motionService = MotionService()
    @Published var graphDataService = GraphDataService()
    @Published var sessionService: SessionService
    @Published var dataManager = DataManager()
    
    @Published var currentStepCount: Int32 = 0
    @Published var currentSpeed: Double = 0.0
    @Published var currentStride: Double = 0.0
    @Published var elapsedTime: TimeInterval = 0
    
    @Published var isSessionActive = false
    @Published var isPaused = false
    @Published var showingSummary = false
    @Published var completedSession: WalkingSession?
    
    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    private var sessionStartTime: Date?
    private var elapsedTimer: Timer?
    
    // MARK: - Initialization
    init(viewContext: NSManagedObjectContext) {
        self.sessionService = SessionService(viewContext: viewContext)
        setupBindings()
    }
    
    convenience init() {
        self.init(viewContext: PersistenceController.shared.container.viewContext)
    }
    
    // MARK: - Setup
    private func setupBindings() {
        // MotionService 데이터 구독
        motionService.motionDataPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] motionData in
                self?.updateWithMotionData(motionData)
            }
            .store(in: &cancellables)
        
        // MotionService 상태 구독
        motionService.$state
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                self?.handleMotionServiceState(state)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Session Control
    func startMeasurement() {
        guard motionService.isAuthorized else {
            motionService.requestAuthorization()
            return
        }
        
        // 새 세션 생성
        let newSession = sessionService.createNewSession()
        sessionStartTime = newSession.startTime
        
        // 서비스 시작
        graphDataService.startNewSession()
        motionService.startMeasurement()
        
        // 상태 업데이트
        isSessionActive = true
        isPaused = false
        
        // 경과 시간 타이머 시작
        startElapsedTimer()
        
        // 초기값 리셋
        resetMetrics()
    }
    
    func pauseMeasurement() {
        guard isSessionActive && !isPaused else { return }
        
        motionService.pauseMeasurement()
        isPaused = true
        
        // 타이머 일시정지
        elapsedTimer?.invalidate()
    }
    
    func resumeMeasurement() {
        guard isSessionActive && isPaused else { return }
        
        motionService.resumeMeasurement()
        isPaused = false
        
        // 타이머 재개
        startElapsedTimer()
    }
    
    func stopMeasurement() {
        guard isSessionActive else { return }
        
        // 측정 중단
        motionService.stopMeasurement()
        elapsedTimer?.invalidate()
        
        // 세션 완료
        completedSession = sessionService.finishCurrentSession()
        graphDataService.endSession()
        
        // 상태 업데이트
        isSessionActive = false
        isPaused = false
        
        // 요약 화면 표시
        if completedSession != nil {
            showingSummary = true
        }
    }
    
    func cancelMeasurement() {
        // 측정 중단
        motionService.stopMeasurement()
        elapsedTimer?.invalidate()
        
        // 세션 취소
        sessionService.cancelCurrentSession()
        graphDataService.endSession()
        
        // 상태 리셋
        resetSession()
    }
    
    // MARK: - Data Updates
    private func updateWithMotionData(_ motionData: MotionData) {
        // 유효성 검사 및 필터링
        let filteredData = ValidationHelper.filterAndCorrectMotionData(
            motionData,
            previousData: getPreviousMotionData()
        )
        
        // 현재 값 업데이트
        currentStepCount = filteredData.stepCount
        currentSpeed = filteredData.speed
        currentStride = filteredData.stride
        
        // 세션 및 그래프 데이터 업데이트
        sessionService.updateCurrentSession(with: filteredData)
        graphDataService.addDataPoint(motionData: filteredData)
    }
    
    private func handleMotionServiceState(_ state: MotionServiceState) {
        switch state {
        case .error(let message):
            print("Motion Service 오류: \(message)")
            // 오류 발생 시 측정 중단
            stopMeasurement()
        case .idle:
            if isSessionActive {
                // 예상치 못한 idle 상태면 세션 중단
                cancelMeasurement()
            }
        default:
            break
        }
    }
    
    // MARK: - Helper Methods
    private func startElapsedTimer() {
        elapsedTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateElapsedTime()
        }
    }
    
    private func updateElapsedTime() {
        guard let startTime = sessionStartTime else { return }
        elapsedTime = Date().timeIntervalSince(startTime)
    }
    
    private func resetMetrics() {
        currentStepCount = 0
        currentSpeed = 0.0
        currentStride = 0.0
        elapsedTime = 0
    }
    
    private func resetSession() {
        isSessionActive = false
        isPaused = false
        showingSummary = false
        completedSession = nil
        sessionStartTime = nil
        resetMetrics()
    }
    
    private func getPreviousMotionData() -> [MotionData] {
        // 실제 구현에서는 최근 데이터를 반환
        // 여기서는 간단히 빈 배열 반환
        return []
    }
    
    // MARK: - Computed Properties
    var formattedElapsedTime: String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute, .second]
        formatter.unitsStyle = .positional
        formatter.zeroFormattingBehavior = .pad
        return formatter.string(from: elapsedTime) ?? "00:00:00"
    }
    
    var canStartMeasurement: Bool {
        return motionService.isAuthorized && !isSessionActive
    }
    
    var canPauseMeasurement: Bool {
        return isSessionActive && !isPaused
    }
    
    var canResumeMeasurement: Bool {
        return isSessionActive && isPaused
    }
    
    var canStopMeasurement: Bool {
        return isSessionActive
    }
    
    deinit {
        elapsedTimer?.invalidate()
    }
}