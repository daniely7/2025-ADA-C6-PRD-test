import Foundation
import CoreData

protocol WalkingSessionRepositoryProtocol {
    func createSession() -> WalkingSession
    func saveSession(_ session: WalkingSession)
    func finishSession(_ session: WalkingSession)
    func fetchActiveSessions() -> [WalkingSession]
    func fetchAllSessions() -> [WalkingSession]
    func fetchRecentSessions(limit: Int) -> [WalkingSession]
    func deleteSession(_ session: WalkingSession)
    func deleteOldSessions(olderThan days: Int)
}

class WalkingSessionRepository: WalkingSessionRepositoryProtocol {
    private let persistenceController: PersistenceController
    
    init(persistenceController: PersistenceController = .shared) {
        self.persistenceController = persistenceController
    }
    
    private var context: NSManagedObjectContext {
        return persistenceController.container.viewContext
    }
    
    func createSession() -> WalkingSession {
        let session = WalkingSession(context: context)
        return session
    }
    
    func saveSession(_ session: WalkingSession) {
        do {
            try context.save()
        } catch {
            print("Error saving session: \(error)")
        }
    }
    
    func finishSession(_ session: WalkingSession) {
        session.finishSession()
        saveSession(session)
    }
    
    func fetchActiveSessions() -> [WalkingSession] {
        let request: NSFetchRequest<WalkingSession> = WalkingSession.fetchRequest()
        request.predicate = NSPredicate(format: "isActive == %@", NSNumber(value: true))
        request.sortDescriptors = [NSSortDescriptor(keyPath: \WalkingSession.startTime, ascending: false)]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching active sessions: \(error)")
            return []
        }
    }
    
    func fetchAllSessions() -> [WalkingSession] {
        let request: NSFetchRequest<WalkingSession> = WalkingSession.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \WalkingSession.startTime, ascending: false)]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching all sessions: \(error)")
            return []
        }
    }
    
    func fetchRecentSessions(limit: Int) -> [WalkingSession] {
        let request: NSFetchRequest<WalkingSession> = WalkingSession.fetchRequest()
        request.predicate = NSPredicate(format: "isActive == %@", NSNumber(value: false))
        request.sortDescriptors = [NSSortDescriptor(keyPath: \WalkingSession.startTime, ascending: false)]
        request.fetchLimit = limit
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching recent sessions: \(error)")
            return []
        }
    }
    
    func deleteSession(_ session: WalkingSession) {
        context.delete(session)
        do {
            try context.save()
        } catch {
            print("Error deleting session: \(error)")
        }
    }
    
    func deleteOldSessions(olderThan days: Int) {
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let request: NSFetchRequest<WalkingSession> = WalkingSession.fetchRequest()
        request.predicate = NSPredicate(format: "startTime < %@ AND isActive == %@", 
                                      cutoffDate as NSDate, NSNumber(value: false))
        
        do {
            let oldSessions = try context.fetch(request)
            oldSessions.forEach { context.delete($0) }
            try context.save()
            print("Deleted \(oldSessions.count) old sessions")
        } catch {
            print("Error deleting old sessions: \(error)")
        }
    }
}