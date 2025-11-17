//
//  WalkingSession.swift
//  StepAnalysisApp
//
//  Created by AI on 2025-11-16.
//

import Foundation
import CoreData

@objc(WalkingSession)
public class WalkingSession: NSManagedObject {
    
}

extension WalkingSession {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<WalkingSession> {
        return NSFetchRequest<WalkingSession>(entityName: "WalkingSession")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var startTime: Date
    @NSManaged public var endTime: Date
    @NSManaged public var totalSteps: Int32
    @NSManaged public var averageSpeed: Double // km/h
    @NSManaged public var averageStride: Double // cm
    @NSManaged public var stepData: NSSet?
    
    // 계산된 속성들
    var duration: TimeInterval {
        return endTime.timeIntervalSince(startTime)
    }
    
    var formattedDuration: String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute, .second]
        formatter.unitsStyle = .abbreviated
        return formatter.string(from: duration) ?? "0s"
    }
    
    var formattedStartTime: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: startTime)
    }
}

// MARK: Generated accessors for stepData
extension WalkingSession {
    
    @objc(addStepDataObject:)
    @NSManaged public func addToStepData(_ value: StepData)
    
    @objc(removeStepDataObject:)
    @NSManaged public func removeFromStepData(_ value: StepData)
    
    @objc(addStepData:)
    @NSManaged public func addToStepData(_ values: NSSet)
    
    @objc(removeStepData:)
    @NSManaged public func removeFromStepData(_ values: NSSet)
}

extension WalkingSession: Identifiable {
    
}