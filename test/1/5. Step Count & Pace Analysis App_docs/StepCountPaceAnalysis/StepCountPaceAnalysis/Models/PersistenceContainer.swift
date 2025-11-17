import Foundation
import SwiftData

/// SwiftData를 사용한 데이터 영속성 관리
/// Task.md 요구사항에 따라 PersistenceContainer 역할 수행
class PersistenceContainer {
    static let shared = PersistenceContainer()
    
    lazy var container: ModelContainer = {
        let schema = Schema([
            WalkingSession.self,
            DataPoint.self
        ])
        
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        
        do {
            let container = try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    // Preview용 In-Memory Store
    @MainActor
    static var preview: ModelContainer = {
        let schema = Schema([
            WalkingSession.self,
            DataPoint.self
        ])
        
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: true
        )
        
        do {
            let container = try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
            
            // Preview용 샘플 데이터 생성
            createSampleData(in: container)
            
            return container
        } catch {
            fatalError("Could not create preview ModelContainer: \(error)")
        }
    }()
    
    // Preview용 샘플 데이터 생성
    @MainActor
    private static func createSampleData(in container: ModelContainer) {
        let context = container.mainContext
        
        // 샘플 세션 1 - 완료된 세션
        let session1 = WalkingSession(startTime: Date().addingTimeInterval(-3600)) // 1시간 전
        session1.endTime = Date().addingTimeInterval(-3000) // 50분 전
        session1.totalSteps = 2500
        session1.averageSpeed = 4.5
        session1.averageStrideLength = 75.0
        session1.isActive = false
        
        // 샘플 데이터 포인트들
        for i in 0..<10 {
            let dataPoint = DataPoint(
                timestamp: session1.startTime.addingTimeInterval(Double(i * 60)),
                stepCount: 250 * (i + 1),
                speed: 4.0 + Double.random(in: -1...1),
                stride: 75.0 + Double.random(in: -5...5)
            )
            dataPoint.session = session1
            session1.dataPoints.append(dataPoint)
            context.insert(dataPoint)
        }
        
        context.insert(session1)
        
        // 샘플 세션 2 - 더 짧은 세션
        let session2 = WalkingSession(startTime: Date().addingTimeInterval(-1800)) // 30분 전
        session2.endTime = Date().addingTimeInterval(-1200) // 20분 전
        session2.totalSteps = 1200
        session2.averageSpeed = 3.8
        session2.averageStrideLength = 70.0
        session2.isActive = false
        
        for i in 0..<5 {
            let dataPoint = DataPoint(
                timestamp: session2.startTime.addingTimeInterval(Double(i * 120)),
                stepCount: 240 * (i + 1),
                speed: 3.5 + Double.random(in: -0.5...0.5),
                stride: 70.0 + Double.random(in: -3...3)
            )
            dataPoint.session = session2
            session2.dataPoints.append(dataPoint)
            context.insert(dataPoint)
        }
        
        context.insert(session2)
        
        do {
            try context.save()
        } catch {
            print("Failed to save sample data: \(error)")
        }
    }
}