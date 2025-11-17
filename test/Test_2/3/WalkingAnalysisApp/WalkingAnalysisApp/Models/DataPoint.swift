import Foundation

struct DataPoint: Codable {
    let timestamp: Date
    let stepCount: Int
    let speed: Double
    let strideLength: Double
    
    init(timestamp: Date = Date(), stepCount: Int, speed: Double, strideLength: Double) {
        self.timestamp = timestamp
        self.stepCount = stepCount
        self.speed = speed
        self.strideLength = strideLength
    }
}