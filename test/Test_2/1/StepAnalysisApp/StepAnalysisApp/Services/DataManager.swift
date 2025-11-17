import Foundation
import SwiftData

class DataManager: ObservableObject {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func saveSession(_ session: WalkingSession) throws {
        modelContext.insert(session)
        try modelContext.save()
    }
    
    func fetchSessions() throws -> [WalkingSession] {
        let descriptor = FetchDescriptor<WalkingSession>(
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func deleteSession(_ session: WalkingSession) throws {
        modelContext.delete(session)
        try modelContext.save()
    }
    
    func deleteOldSessions(olderThan days: Int) throws {
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let descriptor = FetchDescriptor<WalkingSession>(
            predicate: #Predicate { $0.startTime < cutoffDate }
        )
        let oldSessions = try modelContext.fetch(descriptor)
        
        for session in oldSessions {
            modelContext.delete(session)
        }
        
        try modelContext.save()
    }
}