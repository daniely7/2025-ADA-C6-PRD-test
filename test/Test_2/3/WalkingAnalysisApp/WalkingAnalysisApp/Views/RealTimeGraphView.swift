import SwiftUI

struct RealTimeGraphView: View {
    let dataPoints: [DataPoint]
    
    var body: some View {
        VStack {
            Text("속도 변화")
                .font(.headline)
                .foregroundColor(.secondary)
                .padding(.bottom, 10)
            
            GeometryReader { geometry in
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                        .frame(height: 200)
                    
                    if dataPoints.isEmpty {
                        Text("측정 시작 후 그래프가 표시됩니다")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    } else {
                        GraphLine(
                            dataPoints: dataPoints,
                            width: geometry.size.width - 40,
                            height: 200
                        )
                        .padding(.horizontal, 20)
                    }
                }
            }
            .frame(height: 200)
        }
    }
}

struct GraphLine: View {
    let dataPoints: [DataPoint]
    let width: CGFloat
    let height: CGFloat
    
    var body: some View {
        Canvas { context, size in
            guard dataPoints.count > 1 else { return }
            
            let maxSpeed = dataPoints.map { $0.speed }.max() ?? 1.0
            let minSpeed = dataPoints.map { $0.speed }.min() ?? 0.0
            let speedRange = maxSpeed - minSpeed
            
            let path = Path { path in
                for (index, point) in dataPoints.enumerated() {
                    let x = CGFloat(index) / CGFloat(dataPoints.count - 1) * width
                    let normalizedSpeed = speedRange > 0 ? (point.speed - minSpeed) / speedRange : 0.5
                    let y = height - (CGFloat(normalizedSpeed) * height * 0.8 + height * 0.1)
                    
                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
            }
            
            context.stroke(
                path,
                with: .color(.blue),
                style: StrokeStyle(lineWidth: 3.0, lineCap: .round, lineJoin: .round)
            )
        }
    }
}

struct RealTimeGraphView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleData = [
            DataPoint(stepCount: 0, speed: 3.5, strideLength: 65),
            DataPoint(stepCount: 10, speed: 4.0, strideLength: 67),
            DataPoint(stepCount: 20, speed: 4.2, strideLength: 68),
            DataPoint(stepCount: 30, speed: 3.8, strideLength: 66),
            DataPoint(stepCount: 40, speed: 4.5, strideLength: 70)
        ]
        
        RealTimeGraphView(dataPoints: sampleData)
            .padding()
    }
}