import Foundation
import SwiftData
import Combine
import UIKit

@MainActor
class SessionService: ObservableObject {
    @Published var sessionState: SessionState = .idle
    @Published var currentSession: WalkingSession?
    @Published var sessionDuration: TimeInterval = 0
    @Published var error: SessionError?
    
    private let coreMotionService: CoreMotionService
    private let modelContext: ModelContext
    private var dataCollectionTimer: Timer?
    private var durationTimer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    enum SessionState {
        case idle
        case running
        case paused
        case completed
    }
    
    enum SessionError: LocalizedError {
        case saveFailed(String)
        case sessionNotFound
        case invalidState
        
        var errorDescription: String? {
            switch self {
            case .saveFailed(let message):
                return "데이터 저장에 실패했습니다. 다시 시도해주세요. (\(message))"
            case .sessionNotFound:
                return "세션을 찾을 수 없습니다."
            case .invalidState:
                return "잘못된 세션 상태입니다."
            }
        }
    }
    
    init(coreMotionService: CoreMotionService, modelContext: ModelContext) {
        self.coreMotionService = coreMotionService
        self.modelContext = modelContext
        
        setupBindings()
    }
    
    private func setupBindings() {
        // Listen for app lifecycle events
        NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)
            .sink { [weak self] _ in
                self?.handleBackgroundTransition()
            }
            .store(in: &cancellables)
        
        NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in
                self?.handleForegroundTransition()
            }
            .store(in: &cancellables)
    }
    
    // Start a new walking session
    func startSession() async throws {
        guard sessionState == .idle else {
            throw SessionError.invalidState
        }
        
        // Start CoreMotion measurement
        try await coreMotionService.startMeasurement()
        
        // Create new session
        let newSession = WalkingSession()
        currentSession = newSession
        sessionState = .running
        sessionDuration = 0
        
        // Insert session into context
        modelContext.insert(newSession)
        
        // Start data collection and duration timers
        startDataCollection()
        startDurationTimer()
        
        // Try to save immediately
        do {
            try modelContext.save()
        } catch {
            self.error = .saveFailed(error.localizedDescription)
            // Continue session despite save error
        }
    }
    
    // Pause current session
    func pauseSession() {
        guard sessionState == .running else { return }
        
        coreMotionService.pauseMeasurement()
        sessionState = .paused
        stopTimers()
    }
    
    // Resume paused session
    func resumeSession() async throws {
        guard sessionState == .paused else {
            throw SessionError.invalidState
        }
        
        try await coreMotionService.resumeMeasurement()
        sessionState = .running
        startDataCollection()
        startDurationTimer()
    }
    
    // Complete current session
    func completeSession() throws {
        guard let session = currentSession,
              sessionState == .running || sessionState == .paused else {
            throw SessionError.sessionNotFound
        }
        
        // Stop measurements and timers
        coreMotionService.stopMeasurement()
        stopTimers()
        
        // Calculate final statistics
        let dataPoints = session.sessionDataPoints.sorted { $0.timestamp < $1.timestamp }
        let totalSteps = coreMotionService.currentSteps
        let averageSpeed = calculateAverageSpeed(from: dataPoints)
        let averageStride = calculateAverageStride(from: dataPoints)
        
        // Complete the session with final data
        session.completeSession(
            totalSteps: totalSteps,
            averageSpeed: averageSpeed,
            averageStride: averageStride
        )
        
        sessionState = .completed
        
        // Save final session data
        do {
            try modelContext.save()
        } catch {
            throw SessionError.saveFailed(error.localizedDescription)
        }
    }
    
    // Reset to idle state (after viewing summary)
    func resetSession() {
        currentSession = nil
        sessionState = .idle
        sessionDuration = 0
        error = nil
    }
    
    // MARK: - Private Methods
    
    private func startDataCollection() {
        dataCollectionTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.collectDataPoint()
            }
        }
    }
    
    private func startDurationTimer() {
        durationTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateDuration()
            }
        }
    }
    
    private func stopTimers() {
        dataCollectionTimer?.invalidate()
        dataCollectionTimer = nil
        durationTimer?.invalidate() 
        durationTimer = nil
    }
    
    private func collectDataPoint() {
        guard let session = currentSession,
              sessionState == .running,
              coreMotionService.isActive else { return }
        
        let dataPoint = SessionDataPoint(
            timestamp: Date(),
            stepCount: coreMotionService.currentSteps,
            currentSpeed: coreMotionService.currentSpeed,
            currentStride: coreMotionService.currentStride
        )
        
        dataPoint.session = session
        modelContext.insert(dataPoint)
        
        // Save periodically (every 10 seconds)
        if Int(session.duration) % 10 == 0 {
            try? modelContext.save()
        }
    }
    
    private func updateDuration() {
        guard let session = currentSession else { return }
        sessionDuration = session.duration
    }
    
    private func calculateAverageSpeed(from dataPoints: [SessionDataPoint]) -> Double {
        guard !dataPoints.isEmpty else { return 0.0 }
        
        let validSpeeds = dataPoints.compactMap { point in
            point.currentSpeed > 0 ? point.currentSpeed : nil
        }
        
        return validSpeeds.isEmpty ? 0.0 : validSpeeds.reduce(0, +) / Double(validSpeeds.count)
    }
    
    private func calculateAverageStride(from dataPoints: [SessionDataPoint]) -> Double {
        guard !dataPoints.isEmpty else { return 0.0 }
        
        let validStrides = dataPoints.compactMap { point in
            point.currentStride > 0 ? point.currentStride : nil
        }
        
        return validStrides.isEmpty ? 0.0 : validStrides.reduce(0, +) / Double(validStrides.count)
    }
    
    // Handle app going to background
    private func handleBackgroundTransition() {
        if sessionState == .running {
            pauseSession()
            // Note: We automatically paused due to background transition
        }
    }
    
    // Handle app returning to foreground
    private func handleForegroundTransition() {
        // Don't automatically resume - let user decide
        // The UI should show a resume prompt if session was paused due to background
    }
}