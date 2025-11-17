import Foundation
import SwiftData

class DataContainer {
    static let shared = DataContainer()
    
    let container: ModelContainer
    
    private init() {
        let schema = Schema([
            WalkingSession.self,
            DataPoint.self
        ])
        
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            container = try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("SwiftData ModelContainer 초기화 실패: \(error)")
        }
    }
    
    // Preview용 인메모리 컨테이너
    @MainActor
    static var preview: ModelContainer {
        let schema = Schema([
            WalkingSession.self,
            DataPoint.self
        ])
        
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        
        do {
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            
            // 미리보기용 샘플 데이터 추가
            let context = container.mainContext
            
            let sampleSession = WalkingSession(startTime: Date().addingTimeInterval(-3600))
            sampleSession.endTime = Date().addingTimeInterval(-1800)
            sampleSession.totalSteps = 2500
            sampleSession.averageSpeed = 4.5
            sampleSession.averageStrideLength = 75.0
            sampleSession.isActive = false
            
            let sampleDataPoints = (0..<10).map { i in
                DataPoint(
                    timestamp: sampleSession.startTime.addingTimeInterval(Double(i * 180)),
                    stepCount: 250 * (i + 1),
                    speed: 4.0 + Double.random(in: -1...1),
                    stride: 75.0 + Double.random(in: -5...5)
                )
            }
            
            sampleSession.dataPoints = sampleDataPoints
            context.insert(sampleSession)
            
            try context.save()
            
            return container
        } catch {
            fatalError("Preview ModelContainer 생성 실패: \(error)")
        }
    }
}