import Foundation
import CoreData

extension StepData {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<StepData> {
        return NSFetchRequest<StepData>(entityName: "StepData")
    }

    @NSManaged public var currentSpeed: Double
    @NSManaged public var currentStride: Double
    @NSManaged public var id: UUID
    @NSManaged public var stepCount: Int32
    @NSManaged public var timestamp: Date
    @NSManaged public var session: WalkingSession?

}

extension StepData : Identifiable {

}