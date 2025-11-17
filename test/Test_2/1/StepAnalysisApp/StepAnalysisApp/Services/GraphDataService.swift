import Foundation
import SwiftUI

class GraphDataService: ObservableObject {
    @Published var dataPoints: [GraphDataPoint] = []
    
    private let maxDataPoints = 100
    
    struct GraphDataPoint: Identifiable {
        let id = UUID()
        let timestamp: Date
        let speed: Double
        let stepCount: Int
        let strideLength: Double
    }
    
    func addDataPoint(speed: Double, stepCount: Int, strideLength: Double) {
        let dataPoint = GraphDataPoint(
            timestamp: Date(),
            speed: speed,
            stepCount: stepCount,
            strideLength: strideLength
        )
        
        dataPoints.append(dataPoint)
        
        if dataPoints.count > maxDataPoints {
            dataPoints.removeFirst()
        }
    }
    
    func clearData() {
        dataPoints.removeAll()
    }
    
    func getSpeedData() -> [Double] {
        return dataPoints.map { $0.speed }
    }
    
    func getStepCountData() -> [Int] {
        return dataPoints.map { $0.stepCount }
    }
    
    func getStrideLengthData() -> [Double] {
        return dataPoints.map { $0.strideLength }
    }
}