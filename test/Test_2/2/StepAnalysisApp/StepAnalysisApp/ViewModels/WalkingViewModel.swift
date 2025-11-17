import Foundation
import Combine

@MainActor
class WalkingViewModel: ObservableObject {
    @Published var sessionService = SessionService()
    @Published var graphDataService = GraphDataService()
    
    @Published var isStartButtonEnabled = true
    @Published var showingError = false
    @Published var showingSessionComplete = false
    
    private var cancellables = Set<AnyCancellable>()
    private var dataUpdateTimer: Timer?
    
    init() {
        setupObservers()
    }
    
    private func setupObservers() {
        // Monitor session state changes
        sessionService.$currentState
            .sink { [weak self] state in
                self?.handleStateChange(state)
            }
            .store(in: &cancellables)
        
        // Monitor errors
        sessionService.motionService.$errorMessage
            .sink { [weak self] errorMessage in
                self?.showingError = errorMessage != nil
            }
            .store(in: &cancellables)
        
        // Update graph data when session is running
        sessionService.$currentState
            .sink { [weak self] state in
                if state == .running {
                    self?.startDataUpdates()
                } else {
                    self?.stopDataUpdates()
                }
            }
            .store(in: &cancellables)
    }
    
    private func handleStateChange(_ state: SessionState) {
        switch state {
        case .idle:
            isStartButtonEnabled = true
            graphDataService.clearData()
        case .running:
            isStartButtonEnabled = false
        case .paused:
            isStartButtonEnabled = false
        case .finished:
            isStartButtonEnabled = true
            showingSessionComplete = true
            stopDataUpdates()
        }
    }
    
    private func startDataUpdates() {
        dataUpdateTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.graphDataService.updateRealTimeData(from: self?.sessionService ?? SessionService())
            }
        }
    }
    
    private func stopDataUpdates() {
        dataUpdateTimer?.invalidate()
        dataUpdateTimer = nil
    }
    
    // MARK: - Actions
    
    func startWalkingSession() {
        Task {
            let success = await sessionService.startSession()
            if !success {
                showingError = true
            }
        }
    }
    
    func pauseSession() {
        sessionService.pauseSession()
    }
    
    func resumeSession() {
        sessionService.resumeSession()
    }
    
    func finishSession() {
        sessionService.finishSession()
    }
    
    func resetAfterCompletion() {
        sessionService.resetSession()
        showingSessionComplete = false
    }
    
    func dismissError() {
        showingError = false
    }
    
    // MARK: - Computed Properties
    
    var canStartSession: Bool {
        return sessionService.canStart
    }
    
    var canPauseSession: Bool {
        return sessionService.canPause
    }
    
    var canResumeSession: Bool {
        return sessionService.canResume
    }
    
    var canFinishSession: Bool {
        return sessionService.canFinish
    }
    
    var currentStepCount: String {
        return sessionService.formattedStepCount
    }
    
    var currentSpeed: String {
        return sessionService.formattedSpeed
    }
    
    var currentStride: String {
        return sessionService.formattedStride
    }
    
    var sessionDuration: String {
        return sessionService.formattedDuration
    }
    
    var isSessionActive: Bool {
        return sessionService.isRunning
    }
    
    var isSessionPaused: Bool {
        return sessionService.isPaused
    }
    
    var errorMessage: String {
        return sessionService.errorMessage ?? "알 수 없는 오류가 발생했습니다."
    }
    
    var hasActiveSession: Bool {
        return !sessionService.isIdle
    }
    
    // Summary data for completion screen
    var sessionSummary: SessionSummary? {
        guard let session = sessionService.currentSession,
              sessionService.isFinished else { return nil }
        
        return SessionSummary(
            totalSteps: Int(session.totalSteps),
            averageSpeed: session.averageSpeed,
            averageStride: session.averageStride,
            duration: session.duration,
            startTime: session.startTime,
            endTime: session.endTime
        )
    }
}

struct SessionSummary {
    let totalSteps: Int
    let averageSpeed: Double
    let averageStride: Double
    let duration: TimeInterval
    let startTime: Date
    let endTime: Date?
    
    var formattedTotalSteps: String {
        return ValidationHelper.formatStepCount(Int32(totalSteps))
    }
    
    var formattedAverageSpeed: String {
        return ValidationHelper.formatSpeed(averageSpeed) + " km/h"
    }
    
    var formattedAverageStride: String {
        return ValidationHelper.formatStride(averageStride) + " cm"
    }
    
    var formattedDuration: String {
        return DateHelper.formatDuration(duration)
    }
    
    var formattedStartTime: String {
        return DateHelper.formatTime(startTime)
    }
}