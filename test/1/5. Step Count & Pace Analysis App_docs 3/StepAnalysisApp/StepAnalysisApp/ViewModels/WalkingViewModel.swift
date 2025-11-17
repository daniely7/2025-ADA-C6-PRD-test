import Foundation
import SwiftData
import Combine

@MainActor
class WalkingViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var appState: AppState = .idle
    @Published var measurementData: MeasurementData = MeasurementData()
    @Published var errorState: ErrorState?
    @Published var sessionProgress: SessionProgress = SessionProgress()
    
    // MARK: - Services
    private let coreMotionService: CoreMotionService
    private let sessionService: SessionService
    private let graphDataService: GraphDataService
    private let validationService: ValidationService
    
    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    private let modelContext: ModelContext
    
    // MARK: - Enums
    
    enum AppState {
        case idle
        case measuring
        case paused
        case summary
        case error
        
        var isActive: Bool {
            switch self {
            case .measuring, .paused:
                return true
            default:
                return false
            }
        }
    }
    
    struct MeasurementData {
        var stepCount: Int = 0
        var speed: Double = 0.0 // km/h
        var stride: Double = 0.0 // cm
        var duration: TimeInterval = 0
        var isRealTimeDataValid: Bool = false
    }
    
    struct SessionProgress {
        var currentSession: WalkingSession?
        var dataPointsCount: Int = 0
        var averageSpeed: Double = 0.0
        var averageStride: Double = 0.0
        var estimatedDistance: Double = 0.0 // km
    }
    
    struct ErrorState {
        let title: String
        let message: String
        let actionTitle: String?
        let action: (() -> Void)?
        
        static func permissionDenied(action: @escaping () -> Void) -> ErrorState {
            ErrorState(
                title: "권한 필요",
                message: "Motion & Fitness 권한이 필요합니다. 설정에서 권한을 허용해주세요.",
                actionTitle: "설정으로 이동",
                action: action
            )
        }
        
        static func sensorUnavailable() -> ErrorState {
            ErrorState(
                title: "센서 오류",
                message: "센서를 활성화할 수 없습니다. 기기를 재시작해주세요.",
                actionTitle: nil,
                action: nil
            )
        }
        
        static func sessionError(_ message: String) -> ErrorState {
            ErrorState(
                title: "세션 오류",
                message: message,
                actionTitle: nil,
                action: nil
            )
        }
    }
    
    // MARK: - Initialization
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        self.coreMotionService = CoreMotionService()
        self.sessionService = SessionService(
            coreMotionService: coreMotionService,
            modelContext: modelContext
        )
        self.graphDataService = GraphDataService()
        self.validationService = ValidationService()
        
        setupBindings()
        setupInitialState()
    }
    
    // MARK: - Public Methods
    
    func startMeasurement() async {
        do {
            // Validate preconditions
            let (canStart, _) = validationService.canStartMeasurement()
            if !canStart {
                if validationService.shouldShowPermissionAlert() {
                    errorState = .permissionDenied { [weak self] in
                        self?.validationService.openSettings()
                    }
                } else {
                    errorState = .sensorUnavailable()
                }
                appState = .error
                return
            }
            
            // Request permission if needed
            if validationService.permissionStatus.needsRequest {
                let granted = await validationService.requestPermission()
                if !granted {
                    errorState = .permissionDenied { [weak self] in
                        self?.validationService.openSettings()
                    }
                    appState = .error
                    return
                }
            }
            
            // Start measurement
            appState = .measuring
            errorState = nil
            
            try await sessionService.startSession()
            sessionProgress.currentSession = sessionService.currentSession
            
        } catch {
            errorState = .sessionError(validationService.generateErrorMessage(for: error))
            appState = .error
        }
    }
    
    func pauseMeasurement() {
        guard appState == .measuring else { return }
        
        sessionService.pauseSession()
        appState = .paused
    }
    
    func resumeMeasurement() async {
        guard appState == .paused else { return }
        
        do {
            try await sessionService.resumeSession()
            appState = .measuring
        } catch {
            errorState = .sessionError(validationService.generateErrorMessage(for: error))
            appState = .error
        }
    }
    
    func stopMeasurement() async {
        guard appState.isActive else { return }
        
        do {
            try sessionService.completeSession()
            appState = .summary
            
            // Update session progress
            if let session = sessionService.currentSession {
                sessionProgress.currentSession = session
                updateSessionProgress(from: session)
            }
        } catch {
            errorState = .sessionError(validationService.generateErrorMessage(for: error))
            appState = .error
        }
    }
    
    func resetToIdle() {
        sessionService.resetSession()
        graphDataService.reset()
        
        appState = .idle
        errorState = nil
        measurementData = MeasurementData()
        sessionProgress = SessionProgress()
    }
    
    func clearError() {
        errorState = nil
        if appState == .error {
            appState = .idle
        }
    }
    
    // MARK: - Private Methods
    
    private func setupBindings() {
        // Bind CoreMotion data updates
        coreMotionService.$currentSteps
            .combineLatest(
                coreMotionService.$currentSpeed,
                coreMotionService.$currentStride
            )
            .sink { [weak self] steps, speed, stride in
                self?.updateMeasurementData(steps: steps, speed: speed, stride: stride)
            }
            .store(in: &cancellables)
        
        // Bind session state changes
        sessionService.$sessionState
            .sink { [weak self] sessionState in
                self?.handleSessionStateChange(sessionState)
            }
            .store(in: &cancellables)
        
        // Bind session duration updates
        sessionService.$sessionDuration
            .sink { [weak self] duration in
                self?.measurementData.duration = duration
                self?.updateSessionProgress()
            }
            .store(in: &cancellables)
        
        // Bind CoreMotion errors
        coreMotionService.$error
            .compactMap { $0 }
            .sink { [weak self] error in
                self?.handleCoreMotionError(error)
            }
            .store(in: &cancellables)
        
        // Bind session errors
        sessionService.$error
            .compactMap { $0 }
            .sink { [weak self] error in
                self?.handleSessionError(error)
            }
            .store(in: &cancellables)
        
        // Bind validation service updates
        validationService.$backgroundStatus
            .sink { [weak self] status in
                self?.handleBackgroundStatusChange(status)
            }
            .store(in: &cancellables)
    }
    
    private func setupInitialState() {
        validationService.checkPermissionStatus()
        validationService.checkDeviceCapability()
    }
    
    private func updateMeasurementData(steps: Int, speed: Double, stride: Double) {
        measurementData.stepCount = steps
        measurementData.speed = speed
        measurementData.stride = stride
        measurementData.isRealTimeDataValid = validateMeasurementData(steps: steps, speed: speed, stride: stride)
        
        // Update graph data if measuring
        if appState == .measuring,
           let session = sessionProgress.currentSession {
            graphDataService.addDataPoint(
                stepCount: steps,
                speed: speed,
                stride: stride,
                sessionStartTime: session.startTime
            )
        }
        
        // Update session progress
        updateSessionProgress()
    }
    
    private func updateSessionProgress() {
        guard sessionProgress.currentSession != nil else { return }
        
        sessionProgress.dataPointsCount = graphDataService.realtimeDataPoints.count
        
        // Calculate running averages
        if !graphDataService.realtimeDataPoints.isEmpty {
            let validSpeeds = graphDataService.realtimeDataPoints.compactMap { $0.speed > 0 ? $0.speed : nil }
            let validStrides = graphDataService.realtimeDataPoints.compactMap { $0.stride > 0 ? $0.stride : nil }
            
            sessionProgress.averageSpeed = validSpeeds.isEmpty ? 0.0 : validSpeeds.reduce(0, +) / Double(validSpeeds.count)
            sessionProgress.averageStride = validStrides.isEmpty ? 0.0 : validStrides.reduce(0, +) / Double(validStrides.count)
        }
        
        // Calculate estimated distance
        sessionProgress.estimatedDistance = Double(measurementData.stepCount) * sessionProgress.averageStride / 100000.0
    }
    
    private func updateSessionProgress(from session: WalkingSession) {
        sessionProgress.averageSpeed = session.averageSpeed
        sessionProgress.averageStride = session.averageStride
        sessionProgress.estimatedDistance = Double(session.totalSteps) * session.averageStride / 100000.0
    }
    
    private func validateMeasurementData(steps: Int, speed: Double, stride: Double) -> Bool {
        let stepValidation = validationService.validateStepCount(steps)
        let speedValidation = validationService.validateSpeed(speed)
        let strideValidation = validationService.validateStride(stride)
        
        return stepValidation.isValid && speedValidation.isValid && strideValidation.isValid
    }
    
    // MARK: - Event Handlers
    
    private func handleSessionStateChange(_ sessionState: SessionService.SessionState) {
        switch sessionState {
        case .idle:
            if appState != .summary {
                appState = .idle
            }
        case .running:
            appState = .measuring
        case .paused:
            appState = .paused
        case .completed:
            appState = .summary
        }
    }
    
    private func handleCoreMotionError(_ error: CoreMotionService.CoreMotionError) {
        switch error {
        case .notAuthorized:
            errorState = .permissionDenied { [weak self] in
                self?.validationService.openSettings()
            }
        case .sensorActivationFailed:
            errorState = .sensorUnavailable()
        case .notAvailable:
            errorState = .sensorUnavailable()
        case .unknown(let message):
            errorState = .sessionError(message)
        }
        
        if appState.isActive {
            appState = .error
        }
    }
    
    private func handleSessionError(_ error: SessionService.SessionError) {
        errorState = .sessionError(error.localizedDescription)
        if appState.isActive {
            appState = .error
        }
    }
    
    private func handleBackgroundStatusChange(_ status: ValidationService.BackgroundStatus) {
        if status.shouldPauseMeasurement && appState == .measuring {
            pauseMeasurement()
        }
    }
    
    // MARK: - Computed Properties
    
    var canStartMeasurement: Bool {
        appState == .idle && validationService.canStartMeasurement().canStart
    }
    
    var canPauseMeasurement: Bool {
        appState == .measuring
    }
    
    var canResumeMeasurement: Bool {
        appState == .paused
    }
    
    var canStopMeasurement: Bool {
        appState.isActive
    }
    
    var isDataValid: Bool {
        measurementData.isRealTimeDataValid
    }
    
    var currentPaceChange: GraphDataService.PaceChange {
        graphDataService.calculatePaceChange()
    }
    
    // MARK: - Convenience Getters
    
    var formattedDuration: String {
        let duration = measurementData.duration
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    var formattedSpeed: String {
        String(format: "%.1f", measurementData.speed)
    }
    
    var formattedStride: String {
        String(format: "%.0f", measurementData.stride)
    }
    
    var formattedEstimatedDistance: String {
        String(format: "%.2f", sessionProgress.estimatedDistance)
    }
}