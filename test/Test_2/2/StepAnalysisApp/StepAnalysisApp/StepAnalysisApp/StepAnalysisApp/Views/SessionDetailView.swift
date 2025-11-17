import SwiftUI
import Charts

struct SessionDetailView: View {
    let session: WalkingSession
    @StateObject private var graphDataService = GraphDataService()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                sessionHeaderView
                
                // Summary Stats
                summaryStatsView
                
                // Charts Section
                chartsSection
                
                Spacer(minLength: 100)
            }
            .padding()
        }
        .navigationTitle("세션 상세")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            graphDataService.loadSessionData(for: session)
        }
    }
    
    private var sessionHeaderView: some View {
        VStack(spacing: 12) {
            Text(DateHelper.formatDate(session.startTime))
                .font(.title)
                .fontWeight(.bold)
            
            Text("\(DateHelper.formatTime(session.startTime)) - \(session.endTime.map(DateHelper.formatTime) ?? "진행중")")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Text(session.formattedDuration)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.blue)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var summaryStatsView: some View {
        VStack(spacing: 16) {
            Text("운동 요약")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                summaryStatItem(
                    title: "총 걸음수",
                    value: ValidationHelper.formatStepCount(session.totalSteps),
                    unit: "걸음",
                    color: .blue
                )
                
                summaryStatItem(
                    title: "평균 속도",
                    value: ValidationHelper.formatSpeed(session.averageSpeed),
                    unit: "km/h",
                    color: .green
                )
                
                summaryStatItem(
                    title: "평균 보폭",
                    value: ValidationHelper.formatStride(session.averageStride),
                    unit: "cm",
                    color: .orange
                )
            }
        }
    }
    
    private func summaryStatItem(title: String, value: String, unit: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(unit)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var chartsSection: some View {
        VStack(spacing: 20) {
            Text("운동 분석")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Step Count Chart
            chartView(
                title: "걸음수 변화",
                data: graphDataService.stepCountChartData,
                color: .blue,
                valueKeyPath: \.stepCount,
                formatValue: { "\(Int($0))" }
            )
            
            // Speed Chart
            if !graphDataService.speedChartData.isEmpty {
                chartView(
                    title: "속도 변화",
                    data: graphDataService.speedChartData,
                    color: .green,
                    valueKeyPath: \.speed,
                    formatValue: { String(format: "%.1f", $0) }
                )
            }
            
            // Stride Chart
            if !graphDataService.strideChartData.isEmpty {
                chartView(
                    title: "보폭 변화",
                    data: graphDataService.strideChartData,
                    color: .orange,
                    valueKeyPath: \.stride,
                    formatValue: { String(format: "%.0f", $0) }
                )
            }
        }
    }
    
    private func chartView<T: Comparable & BinaryFloatingPoint>(
        title: String,
        data: [ChartDataPoint],
        color: Color,
        valueKeyPath: KeyPath<ChartDataPoint, T>,
        formatValue: @escaping (T) -> String
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Chart(data) { dataPoint in
                LineMark(
                    x: .value("시간", dataPoint.timeOffset),
                    y: .value("값", dataPoint[keyPath: valueKeyPath])
                )
                .foregroundStyle(color)
                .lineStyle(StrokeStyle(lineWidth: 2))
            }
            .chartXAxis {
                AxisMarks(values: .automatic) { value in
                    AxisValueLabel {
                        if let seconds = value.as(Double.self) {
                            Text("\(Int(seconds / 60))분")
                        }
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisValueLabel {
                        if let val = value.as(T.self) {
                            Text(formatValue(val))
                        }
                    }
                }
            }
            .frame(height: 120)
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }
}

#Preview {
    NavigationView {
        SessionDetailView(session: WalkingSession(context: PersistenceController.preview.container.viewContext))
    }
}