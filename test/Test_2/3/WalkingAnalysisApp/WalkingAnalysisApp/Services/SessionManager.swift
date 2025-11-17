import Foundation
import SwiftData
import Combine

class SessionManager: ObservableObject {
    @Published var currentSession: WalkingSession?
    @Published var graphDataPoints: [DataPoint] = []
    
    private var modelContext: ModelContext?
    private let motionManager: MotionManager
    private var cancellables = Set<AnyCancellable>()
    private var dataCollectionTimer: Timer?
    
    init(motionManager: MotionManager) {
        self.motionManager = motionManager
        setupObservers()
    }
    
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }
    
    private func setupObservers() {
        motionManager.$isActive
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isActive in
                if isActive {
                    self?.startDataCollection()
                } else {
                    self?.stopDataCollection()
                }
            }
            .store(in: &cancellables)
    }
    
    func startNewSession() {
        currentSession = WalkingSession()
        graphDataPoints = []
        motionManager.startMeasurement()
    }
    
    func pauseSession() {
        motionManager.pauseMeasurement()
    }
    
    func resumeSession() {
        motionManager.resumeMeasurement()
    }
    
    func endSession() {
        guard let session = currentSession else { return }
        
        motionManager.stopMeasurement()
        
        session.endSession()
        session.totalSteps = motionManager.stepCount
        session.averageSpeed = motionManager.averageSpeed
        session.averageStrideLength = motionManager.averageStrideLength
        session.graphData = graphDataPoints
        
        saveSession(session)
        
        currentSession = nil
        graphDataPoints = []
    }
    
    private func startDataCollection() {
        dataCollectionTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            guard let self = self, let session = self.currentSession else { return }
            
            let dataPoint = self.motionManager.getCurrentDataPoint()
            
            DispatchQueue.main.async {
                self.graphDataPoints.append(dataPoint)
                
                session.totalSteps = self.motionManager.stepCount
                session.averageSpeed = self.motionManager.averageSpeed
                session.averageStrideLength = self.motionManager.averageStrideLength
            }
        }
    }
    
    private func stopDataCollection() {
        dataCollectionTimer?.invalidate()
        dataCollectionTimer = nil
    }
    
    private func saveSession(_ session: WalkingSession) {
        guard let context = modelContext else { return }
        
        do {
            context.insert(session)
            try context.save()
        } catch {
            print("Failed to save session: \(error)")
        }
    }
    
    func getSavedSessions() -> [WalkingSession] {
        guard let context = modelContext else { return [] }
        
        do {
            let descriptor = FetchDescriptor<WalkingSession>(
                sortBy: [SortDescriptor(\.startTime, order: .reverse)]
            )
            return try context.fetch(descriptor)
        } catch {
            print("Failed to fetch sessions: \(error)")
            return []
        }
    }
    
    func deleteSession(_ session: WalkingSession) {
        guard let context = modelContext else { return }
        
        context.delete(session)
        
        do {
            try context.save()
        } catch {
            print("Failed to delete session: \(error)")
        }
    }
}