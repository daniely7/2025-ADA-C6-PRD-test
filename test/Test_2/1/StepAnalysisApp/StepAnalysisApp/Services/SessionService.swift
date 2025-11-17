import Foundation
import SwiftData
import Combine

class SessionService: ObservableObject {
    @Published var currentSession: WalkingSession?
    @Published var isActive: Bool = false
    @Published var isPaused: Bool = false
    
    var modelContext: ModelContext?
    private var dataCollectionTimer: Timer?
    weak var motionService: MotionService?
    
    func startSession() {
        let session = WalkingSession()
        currentSession = session
        isActive = true
        isPaused = false
        
        modelContext?.insert(session)
        
        startDataCollection()
    }
    
    func pauseSession() {
        isPaused = true
        stopDataCollection()
    }
    
    func resumeSession() {
        isPaused = false
        startDataCollection()
    }
    
    func endSession() {
        guard let session = currentSession else { return }
        
        session.endSession()
        
        do {
            try modelContext?.save()
        } catch {
            print("Failed to save session: \(error)")
        }
        
        stopDataCollection()
        
        currentSession = nil
        isActive = false
        isPaused = false
    }
    
    private func startDataCollection() {
        dataCollectionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.collectDataPoint()
        }
    }
    
    private func stopDataCollection() {
        dataCollectionTimer?.invalidate()
        dataCollectionTimer = nil
    }
    
    private func collectDataPoint() {
        guard let session = currentSession, 
              !isPaused,
              let motionService = motionService else { return }
        
        let stepData = StepData(
            timestamp: Date(),
            stepCount: motionService.stepCount,
            speed: motionService.speed,
            strideLength: motionService.strideLength
        )
        
        stepData.session = session
        session.stepDataPoints.append(stepData)
        
        do {
            modelContext?.insert(stepData)
            try modelContext?.save()
        } catch {
            print("Failed to save step data: \(error)")
        }
    }
}