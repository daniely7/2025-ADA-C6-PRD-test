import Foundation
import CoreData

extension WalkingSession {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<WalkingSession> {
        return NSFetchRequest<WalkingSession>(entityName: "WalkingSession")
    }

    @NSManaged public var averageSpeed: Double
    @NSManaged public var averageStride: Double
    @NSManaged public var endTime: Date?
    @NSManaged public var id: UUID
    @NSManaged public var isActive: Bool
    @NSManaged public var startTime: Date
    @NSManaged public var totalSteps: Int32
    @NSManaged public var stepRecords: NSSet?

}

extension WalkingSession : Identifiable {

}

extension WalkingSession {

    @objc(addStepRecordsObject:)
    @NSManaged public func addToStepRecords(_ value: StepData)

    @objc(removeStepRecordsObject:)
    @NSManaged public func removeFromStepRecords(_ value: StepData)

    @objc(addStepRecords:)
    @NSManaged public func addToStepRecords(_ values: NSSet)

    @objc(removeStepRecords:)
    @NSManaged public func removeFromStepRecords(_ values: NSSet)

}