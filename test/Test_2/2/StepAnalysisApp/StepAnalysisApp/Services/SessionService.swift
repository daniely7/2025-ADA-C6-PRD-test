import Foundation
import Combine

enum SessionState {
    case idle
    case running
    case paused
    case finished
}

@MainActor
class SessionService: ObservableObject {
    @Published var currentState: SessionState = .idle
    @Published var currentSession: WalkingSession?
    @Published var sessionDuration: TimeInterval = 0
    
    private let motionService: MotionService
    private let sessionRepository: WalkingSessionRepository
    private let stepDataRepository: StepDataRepository
    
    private var sessionTimer: Timer?
    private var dataRecordingTimer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    init(
        motionService: MotionService = MotionService(),
        sessionRepository: WalkingSessionRepository = WalkingSessionRepository(),
        stepDataRepository: StepDataRepository = StepDataRepository()
    ) {
        self.motionService = motionService
        self.sessionRepository = sessionRepository
        self.stepDataRepository = stepDataRepository
        
        setupMotionServiceObservation()
    }
    
    private func setupMotionServiceObservation() {
        motionService.$currentStepCount
            .sink { [weak self] _ in
                self?.recordCurrentData()
            }
            .store(in: &cancellables)
    }
    
    func startSession() async -> Bool {
        guard currentState == .idle else { return false }
        
        let authorizationSuccess = await motionService.requestAuthorization()
        guard authorizationSuccess else { return false }
        
        // Create new session
        currentSession = sessionRepository.createSession()
        currentState = .running
        sessionDuration = 0
        
        // Start motion tracking
        motionService.startTracking()
        
        // Start timers
        startSessionTimer()
        startDataRecordingTimer()
        
        return true
    }
    
    func pauseSession() {
        guard currentState == .running else { return }
        
        currentState = .paused
        motionService.pauseTracking()
        
        sessionTimer?.invalidate()
        dataRecordingTimer?.invalidate()
    }
    
    func resumeSession() {
        guard currentState == .paused else { return }
        
        currentState = .running
        motionService.resumeTracking()
        
        startSessionTimer()
        startDataRecordingTimer()
    }
    
    func finishSession() {
        guard let session = currentSession,
              currentState == .running || currentState == .paused else { return }
        
        // Stop motion tracking
        motionService.stopTracking()
        
        // Stop timers
        sessionTimer?.invalidate()
        dataRecordingTimer?.invalidate()
        
        // Finish and save session
        sessionRepository.finishSession(session)
        
        currentState = .finished
        sessionDuration = session.duration
    }
    
    func resetSession() {
        currentState = .idle
        currentSession = nil
        sessionDuration = 0
        
        motionService.stopTracking()
        sessionTimer?.invalidate()
        dataRecordingTimer?.invalidate()
    }
    
    private func startSessionTimer() {
        sessionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self = self,
                      let session = self.currentSession,
                      self.currentState == .running else { return }
                
                self.sessionDuration = session.duration
            }
        }
    }
    
    private func startDataRecordingTimer() {
        dataRecordingTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.recordCurrentData()
            }
        }
    }
    
    private func recordCurrentData() {
        guard let session = currentSession,
              currentState == .running else { return }
        
        let stepCount = Int32(motionService.currentStepCount)
        let speed = motionService.currentSpeed
        let stride = motionService.currentStride
        
        // Only record if we have valid data
        if stepCount > 0 || speed > 0 {
            _ = stepDataRepository.addStepData(
                to: session,
                stepCount: stepCount,
                speed: speed,
                stride: stride
            )
        }
    }
    
    // Helper computed properties
    var isIdle: Bool { currentState == .idle }
    var isRunning: Bool { currentState == .running }
    var isPaused: Bool { currentState == .paused }
    var isFinished: Bool { currentState == .finished }
    
    var canStart: Bool { currentState == .idle }
    var canPause: Bool { currentState == .running }
    var canResume: Bool { currentState == .paused }
    var canFinish: Bool { currentState == .running || currentState == .paused }
    
    var formattedDuration: String {
        return DateHelper.formatDuration(sessionDuration)
    }
    
    var currentStepCount: Int {
        return motionService.currentStepCount
    }
    
    var currentSpeed: Double {
        return motionService.currentSpeed
    }
    
    var currentStride: Double {
        return motionService.currentStride
    }
    
    var formattedStepCount: String {
        return motionService.formattedStepCount
    }
    
    var formattedSpeed: String {
        return motionService.formattedSpeed
    }
    
    var formattedStride: String {
        return motionService.formattedStride
    }
    
    var hasError: Bool {
        return motionService.errorMessage != nil
    }
    
    var errorMessage: String? {
        return motionService.errorMessage
    }
}