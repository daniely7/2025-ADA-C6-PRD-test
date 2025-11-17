import Foundation
import CoreData

@objc(StepData)
public class StepData: NSManagedObject {
    
    convenience init(context: NSManagedObjectContext, stepCount: Int32, speed: Double, stride: Double) {
        self.init(entity: StepData.entity(), insertInto: context)
        self.id = UUID()
        self.timestamp = Date()
        self.stepCount = stepCount
        self.currentSpeed = speed
        self.currentStride = stride
    }
    
    var formattedSpeed: String {
        return String(format: "%.1f km/h", currentSpeed)
    }
    
    var formattedStride: String {
        return String(format: "%.0f cm", currentStride)
    }
    
    var timeFromStart: TimeInterval {
        guard let session = session else { return 0 }
        return timestamp.timeIntervalSince(session.startTime)
    }
}