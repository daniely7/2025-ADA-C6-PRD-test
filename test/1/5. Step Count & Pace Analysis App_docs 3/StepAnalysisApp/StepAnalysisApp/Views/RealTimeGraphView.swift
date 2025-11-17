import SwiftUI
import Charts

struct RealTimeGraphView: View {
    @ObservedObject var graphDataService: GraphDataService
    @State private var selectedMetric: GraphMetric = .speed
    
    enum GraphMetric: String, CaseIterable {
        case speed = "속도"
        case stride = "보폭"
        case steps = "걸음수"
        
        var unit: String {
            switch self {
            case .speed: return "km/h"
            case .stride: return "cm"
            case .steps: return "steps"
            }
        }
        
        var color: Color {
            switch self {
            case .speed: return .blue
            case .stride: return .green
            case .steps: return .purple
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Metric selector
            HStack {
                ForEach(GraphMetric.allCases, id: \.self) { metric in
                    Button(action: { selectedMetric = metric }) {
                        Text(metric.rawValue)
                            .font(.subheadline)
                            .fontWeight(selectedMetric == metric ? .semibold : .regular)
                            .foregroundColor(selectedMetric == metric ? .white : metric.color)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(selectedMetric == metric ? metric.color : Color.clear)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(metric.color, lineWidth: 1)
                                    )
                            )
                    }
                }
                
                Spacer()
            }
            
            // Graph
            if graphDataService.realtimeDataPoints.isEmpty {
                // Empty state
                VStack(spacing: 12) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    
                    Text("측정이 시작되면 실시간 그래프가 표시됩니다")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.tertiarySystemBackground))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(.separator), style: StrokeStyle(lineWidth: 1, dash: [5]))
                        )
                )
            } else {
                // Chart
                Chart(getDataForSelectedMetric()) { dataPoint in
                    LineMark(
                        x: .value("시간", dataPoint.timeInMinutes),
                        y: .value(selectedMetric.rawValue, getValueForMetric(dataPoint))
                    )
                    .foregroundStyle(selectedMetric.color)
                    .interpolationMethod(.catmullRom)
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    
                    // Add area fill
                    AreaMark(
                        x: .value("시간", dataPoint.timeInMinutes),
                        y: .value(selectedMetric.rawValue, getValueForMetric(dataPoint))
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [selectedMetric.color.opacity(0.3), selectedMetric.color.opacity(0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)
                }
                .chartXScale(domain: getXAxisDomain())
                .chartYScale(domain: getYAxisDomain())
                .chartXAxis {
                    AxisMarks(values: .stride(by: 1)) { _ in
                        AxisGridLine()
                        AxisTick()
                        AxisValueLabel()
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { _ in
                        AxisGridLine()
                        AxisTick()
                        AxisValueLabel()
                    }
                }
                .chartXAxisLabel("시간 (분)", alignment: .center)
                .chartYAxisLabel("\(selectedMetric.rawValue) (\(selectedMetric.unit))", alignment: .center)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemBackground))
                )
                .overlay(
                    // Current value indicator
                    VStack {
                        HStack {
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("현재")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                
                                Text(getCurrentValueText())
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(selectedMetric.color)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color(.secondarySystemBackground))
                                    .shadow(radius: 2)
                            )
                        }
                        Spacer()
                    }
                    .padding(8)
                )
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func getDataForSelectedMetric() -> [GraphDataService.GraphPoint] {
        switch selectedMetric {
        case .speed:
            return graphDataService.getSpeedGraphData()
        case .stride:
            return graphDataService.getStrideGraphData()
        case .steps:
            return graphDataService.getStepProgressionData()
        }
    }
    
    private func getValueForMetric(_ dataPoint: GraphDataService.GraphPoint) -> Double {
        switch selectedMetric {
        case .speed:
            return dataPoint.speed
        case .stride:
            return dataPoint.stride
        case .steps:
            return Double(dataPoint.stepCount)
        }
    }
    
    private func getCurrentValueText() -> String {
        switch selectedMetric {
        case .speed:
            return String(format: "%.1f %@", graphDataService.latestSpeed, selectedMetric.unit)
        case .stride:
            return String(format: "%.0f %@", graphDataService.latestStride, selectedMetric.unit)
        case .steps:
            return "\(graphDataService.latestStepCount) \(selectedMetric.unit)"
        }
    }
    
    private func getXAxisDomain() -> ClosedRange<Double> {
        let timeBounds = graphDataService.calculateTimeBounds()
        return timeBounds.start...timeBounds.end
    }
    
    private func getYAxisDomain() -> ClosedRange<Double> {
        switch selectedMetric {
        case .speed:
            let bounds = graphDataService.calculateSpeedBounds()
            return bounds.min...bounds.max
        case .stride:
            let bounds = graphDataService.calculateStrideBounds()
            return bounds.min...bounds.max
        case .steps:
            let bounds = graphDataService.calculateStepBounds()
            return bounds.min...bounds.max
        }
    }
}

#Preview {
    let graphDataService = GraphDataService()
    
    // Add some sample data
    let startTime = Date()
    for i in 0..<50 {
        let time = startTime.addingTimeInterval(TimeInterval(i * 2))
        graphDataService.addDataPoint(
            timestamp: time,
            stepCount: i * 25,
            speed: 4.0 + sin(Double(i) * 0.2) * 2.0,
            stride: 70.0 + cos(Double(i) * 0.15) * 10.0,
            sessionStartTime: startTime
        )
    }
    
    return RealTimeGraphView(graphDataService: graphDataService)
        .frame(height: 300)
        .padding()
        .background(Color(.systemGroupedBackground))
}