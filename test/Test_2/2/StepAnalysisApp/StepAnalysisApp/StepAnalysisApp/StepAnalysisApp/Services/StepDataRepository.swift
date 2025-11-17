import Foundation
import CoreData

protocol StepDataRepositoryProtocol {
    func addStepData(to session: WalkingSession, stepCount: Int32, speed: Double, stride: Double) -> StepData
    func fetchStepData(for session: WalkingSession) -> [StepData]
    func fetchLatestStepData(for session: WalkingSession) -> StepData?
    func deleteStepData(_ stepData: StepData)
    func deleteAllStepData(for session: WalkingSession)
}

class StepDataRepository: StepDataRepositoryProtocol {
    private let persistenceController: PersistenceController
    
    init(persistenceController: PersistenceController = .shared) {
        self.persistenceController = persistenceController
    }
    
    private var context: NSManagedObjectContext {
        return persistenceController.container.viewContext
    }
    
    func addStepData(to session: WalkingSession, stepCount: Int32, speed: Double, stride: Double) -> StepData {
        let sanitizedStepCount = Int32(ValidationHelper.sanitizeStepCount(Int(stepCount)))
        let sanitizedSpeed = ValidationHelper.sanitizeSpeed(speed)
        let sanitizedStride = ValidationHelper.sanitizeStride(stride)
        
        let stepData = StepData(context: context, 
                               stepCount: sanitizedStepCount, 
                               speed: sanitizedSpeed, 
                               stride: sanitizedStride)
        stepData.session = session
        session.addToStepRecords(stepData)
        
        do {
            try context.save()
        } catch {
            print("Error saving step data: \(error)")
        }
        
        return stepData
    }
    
    func fetchStepData(for session: WalkingSession) -> [StepData] {
        let request: NSFetchRequest<StepData> = StepData.fetchRequest()
        request.predicate = NSPredicate(format: "session == %@", session)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \StepData.timestamp, ascending: true)]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching step data: \(error)")
            return []
        }
    }
    
    func fetchLatestStepData(for session: WalkingSession) -> StepData? {
        let request: NSFetchRequest<StepData> = StepData.fetchRequest()
        request.predicate = NSPredicate(format: "session == %@", session)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \StepData.timestamp, ascending: false)]
        request.fetchLimit = 1
        
        do {
            return try context.fetch(request).first
        } catch {
            print("Error fetching latest step data: \(error)")
            return nil
        }
    }
    
    func deleteStepData(_ stepData: StepData) {
        context.delete(stepData)
        do {
            try context.save()
        } catch {
            print("Error deleting step data: \(error)")
        }
    }
    
    func deleteAllStepData(for session: WalkingSession) {
        let request: NSFetchRequest<StepData> = StepData.fetchRequest()
        request.predicate = NSPredicate(format: "session == %@", session)
        
        do {
            let stepDataArray = try context.fetch(request)
            stepDataArray.forEach { context.delete($0) }
            try context.save()
        } catch {
            print("Error deleting all step data: \(error)")
        }
    }
    
    func fetchStepDataForChart(for session: WalkingSession, sampleInterval: TimeInterval = 1.0) -> [StepData] {
        let allStepData = fetchStepData(for: session)
        guard !allStepData.isEmpty else { return [] }
        
        var sampledData: [StepData] = []
        var lastSampleTime = allStepData.first?.timestamp ?? Date()
        
        for stepData in allStepData {
            if stepData.timestamp.timeIntervalSince(lastSampleTime) >= sampleInterval {
                sampledData.append(stepData)
                lastSampleTime = stepData.timestamp
            }
        }
        
        if let lastData = allStepData.last, 
           !sampledData.contains(where: { $0.id == lastData.id }) {
            sampledData.append(lastData)
        }
        
        return sampledData
    }
}