//
//  StepData.swift
//  StepAnalysisApp
//
//  Created by AI on 2025-11-16.
//

import Foundation
import CoreData

@objc(StepData)
public class StepData: NSManagedObject {
    
}

extension StepData {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<StepData> {
        return NSFetchRequest<StepData>(entityName: "StepData")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var timestamp: Date
    @NSManaged public var stepCount: Int32
    @NSManaged public var currentSpeed: Double // km/h
    @NSManaged public var currentStride: Double // cm
    @NSManaged public var walkingSession: WalkingSession?
    
    // 계산된 속성들
    var timeFromStart: TimeInterval {
        guard let session = walkingSession else { return 0 }
        return timestamp.timeIntervalSince(session.startTime)
    }
    
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .medium
        return formatter.string(from: timestamp)
    }
    
    // 그래프용 데이터 포인트
    var dataPoint: (x: Double, y: Double) {
        return (x: timeFromStart, y: currentSpeed)
    }
}

extension StepData: Identifiable {
    
}