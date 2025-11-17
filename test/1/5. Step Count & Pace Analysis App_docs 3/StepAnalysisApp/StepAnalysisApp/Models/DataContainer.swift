import Foundation
import SwiftData

@MainActor
class DataContainer {
    static let shared = DataContainer()
    
    private var schema: Schema {
        Schema([
            WalkingSession.self,
            SessionDataPoint.self
        ])
    }
    
    lazy var container: ModelContainer = {
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()
    
    // Preview container for SwiftUI previews (in-memory)
    static let preview: ModelContainer = {
        let schema = Schema([
            WalkingSession.self,
            SessionDataPoint.self
        ])
        
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: true
        )
        
        do {
            let container = try ModelContainer(for: schema, configurations: [configuration])
            
            // Add sample data for previews
            addSampleData(to: container.mainContext)
            
            return container
        } catch {
            fatalError("Failed to create preview ModelContainer: \(error)")
        }
    }()
    
    private init() {}
    
    // Add sample data for previews
    private static func addSampleData(to context: ModelContext) {
        // Sample walking session
        let sampleSession = WalkingSession(startTime: Date().addingTimeInterval(-3600))
        sampleSession.completeSession(
            totalSteps: 1250,
            averageSpeed: 4.5,
            averageStride: 75.0
        )
        
        // Sample data points
        let dataPoints = [
            SessionDataPoint(timestamp: sampleSession.startTime, stepCount: 0, currentSpeed: 0.0, currentStride: 0.0),
            SessionDataPoint(timestamp: sampleSession.startTime.addingTimeInterval(300), stepCount: 312, currentSpeed: 4.2, currentStride: 72.0),
            SessionDataPoint(timestamp: sampleSession.startTime.addingTimeInterval(900), stepCount: 625, currentSpeed: 4.8, currentStride: 78.0),
            SessionDataPoint(timestamp: sampleSession.startTime.addingTimeInterval(1800), stepCount: 1250, currentSpeed: 4.5, currentStride: 75.0)
        ]
        
        context.insert(sampleSession)
        dataPoints.forEach { point in
            point.session = sampleSession
            context.insert(point)
        }
        
        try? context.save()
    }
}