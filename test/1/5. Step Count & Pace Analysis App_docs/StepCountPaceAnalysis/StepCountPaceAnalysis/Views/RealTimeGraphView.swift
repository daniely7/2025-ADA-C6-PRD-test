import SwiftUI

struct RealTimeGraphView: View {
    let dataPoints: [DataPoint]
    
    var body: some View {
        VStack {
            if dataPoints.isEmpty {
                emptyStateView
            } else {
                chartView
            }
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack {
            Image(systemName: "waveform.path.ecg")
                .font(.system(size: 40))
                .foregroundColor(.gray)
                .opacity(0.6)
            
            Text("운동을 시작하면 그래프가 표시됩니다")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Chart View
    private var chartView: some View {
        customChartView
    }
    
    // MARK: - Current Speed Indicator
    private var currentSpeedIndicator: some View {
        Group {
            if let lastDataPoint = dataPoints.last {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("현재 속도")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    Text("\(lastDataPoint.speed, specifier: "%.1f") km/h")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(.systemGray6))
                .cornerRadius(6)
                .padding(.trailing, 8)
                .padding(.top, 8)
            }
        }
    }
    
    // MARK: - Custom Chart Implementation
    private var customChartView: some View {
        GeometryReader { geometry in
            ZStack {
                // 배경 격자
                gridLines(in: geometry)
                
                // 데이터 라인
                dataLine(in: geometry)
                
                // 축 레이블
                axisLabels(in: geometry)
            }
        }
        .overlay(alignment: .topTrailing) {
            currentSpeedIndicator
        }
    }
    
    // MARK: - Chart Helper Functions
    private func gridLines(in geometry: GeometryProxy) -> some View {
        Path { path in
            let width = geometry.size.width
            let height = geometry.size.height
            
            // 수직 격자선
            for i in 0...5 {
                let x = CGFloat(i) * width / 5
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: height))
            }
            
            // 수평 격자선
            for i in 0...4 {
                let y = CGFloat(i) * height / 4
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: width, y: y))
            }
        }
        .stroke(Color.gray.opacity(0.3), lineWidth: 0.5)
    }
    
    private func dataLine(in geometry: GeometryProxy) -> some View {
        Path { path in
            guard dataPoints.count > 1 else { return }
            
            let width = geometry.size.width
            let height = geometry.size.height
            
            let speeds = dataPoints.map { $0.speed }
            let minSpeed = speeds.min() ?? 0
            let maxSpeed = speeds.max() ?? 10
            let speedRange = maxSpeed - minSpeed
            
            let points = dataPoints.enumerated().map { index, dataPoint in
                let x = CGFloat(index) / CGFloat(dataPoints.count - 1) * width
                let normalizedSpeed = speedRange > 0 ? (dataPoint.speed - minSpeed) / speedRange : 0.5
                let y = height - (CGFloat(normalizedSpeed) * height)
                return CGPoint(x: x, y: y)
            }
            
            guard let firstPoint = points.first else { return }
            path.move(to: firstPoint)
            
            for point in points.dropFirst() {
                path.addLine(to: point)
            }
        }
        .stroke(Color.blue, style: StrokeStyle(lineWidth: 3, lineCap: .round))
    }
    
    private func axisLabels(in geometry: GeometryProxy) -> some View {
        VStack {
            HStack {
                Spacer()
                if let lastSpeed = dataPoints.last?.speed {
                    Text("\(lastSpeed, specifier: "%.1f") km/h")
                        .font(.caption)
                        .foregroundColor(.blue)
                        .padding(4)
                        .background(Color(.systemGray6))
                        .cornerRadius(4)
                }
            }
            Spacer()
        }
    }

}


#Preview {
    VStack {
        Text("실시간 그래프 (데이터 있음)")
        RealTimeGraphView(dataPoints: [
            DataPoint(timestamp: Date().addingTimeInterval(-30), stepCount: 100, speed: 4.5, stride: 75),
            DataPoint(timestamp: Date().addingTimeInterval(-20), stepCount: 150, speed: 5.2, stride: 78),
            DataPoint(timestamp: Date().addingTimeInterval(-10), stepCount: 200, speed: 4.8, stride: 76),
            DataPoint(timestamp: Date(), stepCount: 250, speed: 5.5, stride: 80)
        ])
        .frame(height: 200)
        
        Divider()
        
        Text("실시간 그래프 (빈 상태)")
        RealTimeGraphView(dataPoints: [])
            .frame(height: 200)
    }
    .padding()
}