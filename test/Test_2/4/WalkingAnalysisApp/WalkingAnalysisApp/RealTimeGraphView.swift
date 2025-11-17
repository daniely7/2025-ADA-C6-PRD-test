import SwiftUI

struct RealTimeGraphView: View {
    @ObservedObject var motionManager: MotionManager
    
    var body: some View {
        VStack(spacing: 15) {
            Text("속도 변화")
                .font(.headline)
                .foregroundColor(.primary)
            
            ZStack {
                if motionManager.dataPoints.isEmpty {
                    Text("걷기 시작하면 그래프가 표시됩니다")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .frame(height: 200)
                } else {
                    SpeedLineChart(dataPoints: motionManager.dataPoints)
                        .frame(height: 200)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(.ultraThinMaterial)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(.blue.opacity(0.3), lineWidth: 1)
            )
        }
        .padding(.horizontal)
    }
}

struct SpeedLineChart: View {
    let dataPoints: [WalkingDataPointData]
    
    var body: some View {
        GeometryReader { geometry in
            let maxSpeed = dataPoints.map(\.speed).max() ?? 10.0
            let maxValue = max(maxSpeed, 5.0)
            
            ZStack {
                // Grid lines
                ForEach(0..<6) { i in
                    let y = geometry.size.height * CGFloat(i) / 5
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: geometry.size.width, y: y))
                    }
                    .stroke(.gray.opacity(0.2), lineWidth: 1)
                }
                
                // Speed line
                if dataPoints.count > 1 {
                    Path { path in
                        for (index, point) in dataPoints.enumerated() {
                            let x = geometry.size.width * CGFloat(index) / CGFloat(max(dataPoints.count - 1, 1))
                            let y = geometry.size.height * (1 - CGFloat(point.speed) / maxValue)
                            
                            if index == 0 {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                    .stroke(.blue, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    
                    // Data points
                    ForEach(Array(dataPoints.enumerated()), id: \.offset) { index, point in
                        let x = geometry.size.width * CGFloat(index) / CGFloat(max(dataPoints.count - 1, 1))
                        let y = geometry.size.height * (1 - CGFloat(point.speed) / maxValue)
                        
                        Circle()
                            .fill(.blue)
                            .frame(width: 6, height: 6)
                            .position(x: x, y: y)
                    }
                }
                
                // Y-axis labels
                VStack {
                    ForEach(0..<6) { i in
                        HStack {
                            Text("\(Int(maxValue * (5 - i) / 5))")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                        if i < 5 {
                            Spacer()
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    RealTimeGraphView(motionManager: MotionManager())
}