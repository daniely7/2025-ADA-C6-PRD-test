import Foundation
import SwiftData
import Combine

@MainActor
class WalkingViewModel: ObservableObject {
    // Services
    private let coreMotionService: CoreMotionService
    private let sessionService: SessionService
    private let statisticsService: StatisticsService
    private let permissionService: PermissionService
    
    // Published properties
    @Published var sessionState: SessionService.SessionState = .idle
    @Published var currentSession: WalkingSession?
    @Published var isAuthorized: Bool = false
    
    // Real-time metrics
    @Published var currentSteps: Int = 0
    @Published var currentSpeed: Double = 0.0
    @Published var currentStride: Double = 0.0
    @Published var collectedDataPoints: [DataPoint] = []
    
    // Session summary
    @Published var completedSession: WalkingSession?
    @Published var showingSummary: Bool = false
    
    // Error handling
    @Published var errorMessage: String?
    @Published var showingError: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    
    init(
        coreMotionService: CoreMotionService,
        sessionService: SessionService,
        statisticsService: StatisticsService,
        permissionService: PermissionService
    ) {
        self.coreMotionService = coreMotionService
        self.sessionService = sessionService
        self.statisticsService = statisticsService
        self.permissionService = permissionService
        
        setupBindings()
    }
    
    // MARK: - Setup
    
    private func setupBindings() {
        // CoreMotion 데이터 바인딩
        coreMotionService.$isAuthorized
            .receive(on: DispatchQueue.main)
            .assign(to: &$isAuthorized)
        
        coreMotionService.$currentSteps
            .receive(on: DispatchQueue.main)
            .assign(to: &$currentSteps)
        
        coreMotionService.$currentSpeed
            .receive(on: DispatchQueue.main)
            .assign(to: &$currentSpeed)
        
        coreMotionService.$currentStride
            .receive(on: DispatchQueue.main)
            .assign(to: &$currentStride)
        
        // Session 데이터 바인딩
        sessionService.$sessionState
            .receive(on: DispatchQueue.main)
            .assign(to: &$sessionState)
        
        sessionService.$currentSession
            .receive(on: DispatchQueue.main)
            .assign(to: &$currentSession)
        
        sessionService.$collectedDataPoints
            .receive(on: DispatchQueue.main)
            .assign(to: &$collectedDataPoints)
        
        // 세션 완료 감지
        sessionService.$sessionState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                if state == .completed, let session = self?.sessionService.currentSession {
                    self?.handleSessionCompleted(session)
                }
            }
            .store(in: &cancellables)
        
        // 권한 상태 변화 감지
        permissionService.$motionPermissionStatus
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                self?.handlePermissionStatusChange(status)
            }
            .store(in: &cancellables)
    }
    
    func setModelContext(_ context: ModelContext) {
        sessionService.setModelContext(context)
        statisticsService.setModelContext(context)
    }
    
    // MARK: - Session Control Actions
    
    func startSession() {
        guard isAuthorized else {
            showError("Motion & Fitness 권한이 필요합니다.")
            return
        }
        
        guard sessionState == .idle else {
            showError("이미 세션이 진행 중입니다.")
            return
        }
        
        do {
            sessionService.startSession()
            logAction("세션 시작")
        } catch {
            handleError(error, context: "세션 시작")
        }
    }
    
    func pauseSession() {
        guard sessionState == .running else {
            showError("실행 중인 세션이 없습니다.")
            return
        }
        
        sessionService.pauseSession()
        logAction("세션 일시정지")
    }
    
    func resumeSession() {
        guard sessionState == .paused else {
            showError("일시정지된 세션이 없습니다.")
            return
        }
        
        guard isAuthorized else {
            showError("Motion & Fitness 권한이 필요합니다.")
            return
        }
        
        sessionService.resumeSession()
        logAction("세션 재개")
    }
    
    func stopSession() {
        guard sessionState == .running || sessionState == .paused else {
            showError("진행 중인 세션이 없습니다.")
            return
        }
        
        sessionService.stopSession()
        logAction("세션 종료")
    }
    
    func resetSession() {
        sessionState = .idle
        currentSession = nil
        collectedDataPoints.removeAll()
        completedSession = nil
        showingSummary = false
        
        logAction("세션 리셋")
    }
    
    // MARK: - Permission Actions
    
    func requestPermission() {
        permissionService.requestMotionPermission()
    }
    
    func openAppSettings() {
        permissionService.openAppSettings()
    }
    
    // MARK: - Statistics
    
    func getCurrentStatistics() -> (steps: Int, speed: Double, stride: Double, duration: String) {
        return sessionService.getCurrentSessionStatistics()
    }
    
    func getFormattedDuration() -> String {
        return currentSession?.formattedDuration ?? "00:00"
    }
    
    // MARK: - Event Handlers
    
    private func handleSessionCompleted(_ session: WalkingSession) {
        completedSession = session
        showingSummary = true
        
        logAction("세션 완료", details: [
            "걸음수": "\(session.totalSteps)",
            "평균속도": String(format: "%.1f km/h", session.averageSpeed),
            "운동시간": session.formattedDuration
        ])
    }
    
    private func handlePermissionStatusChange(_ status: PermissionService.PermissionStatus) {
        switch status {
        case .authorized:
            logAction("권한 허용됨")
        case .denied:
            if sessionState == .running || sessionState == .paused {
                pauseSession()
                showError("권한이 거부되어 세션이 일시정지되었습니다.")
            }
            logAction("권한 거부됨")
        case .restricted:
            if sessionState == .running || sessionState == .paused {
                stopSession()
                showError("권한이 제한되어 세션이 종료되었습니다.")
            }
        case .unavailable:
            showError("이 기기에서는 Motion & Fitness 기능을 사용할 수 없습니다.")
        case .notDetermined:
            break
        }
    }
    
    // MARK: - Error Handling
    
    private func handleError(_ error: Error, context: String) {
        let message = "\(context) 중 오류가 발생했습니다: \(error.localizedDescription)"
        showError(message)
        
        logError(error, context: context)
        
        // 세션 관련 오류일 경우 안전하게 정리
        if sessionState == .running || sessionState == .paused {
            sessionService.handleSessionError(error)
        }
    }
    
    private func showError(_ message: String) {
        errorMessage = message
        showingError = true
        
        // 3초 후 자동으로 에러 메시지 숨김
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            self.showingError = false
        }
    }
    
    // MARK: - Data Validation
    
    func validateCurrentData() -> Bool {
        guard let dataPoint = coreMotionService.getCurrentDataPoint() else {
            return false
        }
        
        let validationResult = ValidationHelper.validateSensorData(
            stepCount: dataPoint.stepCount,
            speed: dataPoint.speed,
            stride: dataPoint.stride
        )
        
        if !validationResult.isValid {
            let errorMessages = validationResult.errors.map { $0.message }
            showError("데이터 검증 실패: \(errorMessages.joined(separator: ", "))")
            return false
        }
        
        return true
    }
    
    // MARK: - Background/Foreground Handling
    
    func handleAppWillResignActive() {
        if sessionState == .running {
            pauseSession()
            logAction("앱 백그라운드 진입으로 세션 일시정지")
        }
    }
    
    func handleAppDidBecomeActive() {
        // 권한 상태 재확인
        permissionService.checkInitialPermissionStatus()
        
        // 활성 세션이 있는지 확인
        sessionService.recoverActiveSession()
        
        logAction("앱 포그라운드 복귀")
    }
    
    // MARK: - Logging
    
    private func logAction(_ action: String, details: [String: String]? = nil) {
        var logMessage = "[WalkingViewModel] \(action)"
        
        if let details = details {
            let detailsString = details.map { "\($0.key): \($0.value)" }.joined(separator: ", ")
            logMessage += " - \(detailsString)"
        }
        
        print(logMessage)
    }
    
    private func logError(_ error: Error, context: String) {
        print("[WalkingViewModel] ERROR in \(context): \(error)")
    }
    
    // MARK: - Cleanup
    
    func cleanup() {
        if sessionState == .running || sessionState == .paused {
            sessionService.stopSession()
        }
        
        cancellables.removeAll()
        logAction("ViewModel 정리 완료")
    }
    
    deinit {
        cleanup()
    }
}

// MARK: - Convenience Extensions

extension WalkingViewModel {
    var isSessionActive: Bool {
        return sessionState == .running || sessionState == .paused
    }
    
    var canStartSession: Bool {
        return sessionState == .idle && isAuthorized
    }
    
    var canPauseSession: Bool {
        return sessionState == .running
    }
    
    var canResumeSession: Bool {
        return sessionState == .paused && isAuthorized
    }
    
    var canStopSession: Bool {
        return sessionState == .running || sessionState == .paused
    }
    
    var sessionStateText: String {
        switch sessionState {
        case .idle:
            return "대기 중"
        case .running:
            return "측정 중"
        case .paused:
            return "일시정지"
        case .completed:
            return "완료"
        }
    }
}