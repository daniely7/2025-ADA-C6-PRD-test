import Foundation
import CoreData

@objc(WalkingSession)
public class WalkingSession: NSManagedObject {
    
    convenience init(context: NSManagedObjectContext) {
        self.init(entity: WalkingSession.entity(), insertInto: context)
        self.id = UUID()
        self.startTime = Date()
        self.isActive = true
        self.totalSteps = 0
        self.averageSpeed = 0.0
        self.averageStride = 0.0
    }
    
    func finishSession() {
        self.endTime = Date()
        self.isActive = false
        calculateAverages()
    }
    
    private func calculateAverages() {
        guard let stepRecords = stepRecords?.allObjects as? [StepData],
              !stepRecords.isEmpty else { return }
        
        let totalSpeed = stepRecords.reduce(0.0) { $0 + $1.currentSpeed }
        let totalStride = stepRecords.reduce(0.0) { $0 + $1.currentStride }
        
        self.averageSpeed = totalSpeed / Double(stepRecords.count)
        self.averageStride = totalStride / Double(stepRecords.count)
        
        if let lastRecord = stepRecords.last {
            self.totalSteps = lastRecord.stepCount
        }
    }
    
    var duration: TimeInterval {
        guard let end = endTime else { return Date().timeIntervalSince(startTime) }
        return end.timeIntervalSince(startTime)
    }
    
    var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}