import SwiftUI
import Charts

struct SummaryView: View {
    let completedSession: WalkingSession
    @Environment(\.dismiss) private var dismiss
    @StateObject private var graphDataService = GraphDataService()
    @State private var showSaveSuccess = true
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 16) {
                    // Success icon
                    ZStack {
                        Circle()
                            .fill(Color.green.opacity(0.1))
                            .frame(width: 80, height: 80)
                        
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.green)
                    }
                    
                    VStack(spacing: 8) {
                        Text("운동 완료!")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("수고하셨습니다")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    
                    // Session duration
                    VStack(spacing: 4) {
                        Text("총 운동 시간")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text(formatDuration(completedSession.duration))
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.secondarySystemBackground))
                    )
                }
                .padding(.top)
                
                // Statistics cards
                VStack(spacing: 16) {
                    Text("운동 결과")
                        .font(.title2)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 2), spacing: 16) {
                        StatCard(
                            icon: "figure.walk",
                            title: "총 걸음수",
                            value: "\(completedSession.totalSteps)",
                            unit: "걸음",
                            color: .blue
                        )
                        
                        StatCard(
                            icon: "speedometer",
                            title: "평균 속도",
                            value: String(format: "%.1f", completedSession.averageSpeed),
                            unit: "km/h",
                            color: .green
                        )
                        
                        StatCard(
                            icon: "ruler",
                            title: "평균 보폭",
                            value: String(format: "%.0f", completedSession.averageStride),
                            unit: "cm",
                            color: .orange
                        )
                        
                        StatCard(
                            icon: "map",
                            title: "예상 거리",
                            value: String(format: "%.2f", estimatedDistance),
                            unit: "km",
                            color: .purple
                        )
                    }
                }
                
                // Session graph
                VStack(spacing: 16) {
                    HStack {
                        Text("세션 그래프")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Spacer()
                        
                        Text("전체 구간")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color(.tertiarySystemBackground))
                            )
                    }
                    
                    if graphPoints.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "chart.line.uptrend.xyaxis")
                                .font(.largeTitle)
                                .foregroundColor(.secondary)
                            
                            Text("그래프 데이터가 없습니다")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .frame(height: 200)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.tertiarySystemBackground))
                        )
                    } else {
                        SessionGraphView(graphPoints: graphPoints)
                            .frame(height: 200)
                    }
                }
                
                // Additional insights
                if !graphPoints.isEmpty {
                    VStack(spacing: 16) {
                        Text("운동 분석")
                            .font(.title2)
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        VStack(spacing: 12) {
                            InsightRow(
                                icon: "arrow.up.circle.fill",
                                title: "최고 속도",
                                value: String(format: "%.1f km/h", maxSpeed),
                                color: .green
                            )
                            
                            InsightRow(
                                icon: "target",
                                title: "최대 보폭",
                                value: String(format: "%.0f cm", maxStride),
                                color: .orange
                            )
                            
                            InsightRow(
                                icon: "clock.fill",
                                title: "분당 평균 걸음수",
                                value: String(format: "%.0f 걸음/분", stepsPerMinute),
                                color: .blue
                            )
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.secondarySystemBackground))
                        )
                    }
                }
                
                // Save success message
                if showSaveSuccess {
                    HStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        
                        Text("운동 기록이 자동으로 저장되었습니다")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.green.opacity(0.1))
                    )
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                            withAnimation {
                                showSaveSuccess = false
                            }
                        }
                    }
                }
                
                // Home button
                Button(action: { dismiss() }) {
                    HStack {
                        Image(systemName: "house.fill")
                            .font(.title2)
                        Text("홈으로 돌아가기")
                            .font(.headline)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(Color.blue)
                    )
                }
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
            .padding(.horizontal)
        }
        .navigationTitle("운동 완료")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            setupGraphData()
        }
    }
    
    // MARK: - Helper Views
    
    private func StatCard(icon: String, title: String, value: String, unit: String, color: Color) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            VStack(spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                VStack(spacing: 2) {
                    Text(value)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text(unit)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    private func InsightRow(icon: String, title: String, value: String, color: Color) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 30)
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Computed Properties
    
    private var graphPoints: [GraphDataService.GraphPoint] {
        graphDataService.convertToGraphPoints(
            from: completedSession.sessionDataPoints,
            sessionStartTime: completedSession.startTime
        )
    }
    
    private var estimatedDistance: Double {
        // Distance = steps * stride / 100000 (to convert cm to km)
        return Double(completedSession.totalSteps) * completedSession.averageStride / 100000.0
    }
    
    private var maxSpeed: Double {
        graphPoints.map { $0.speed }.max() ?? 0.0
    }
    
    private var maxStride: Double {
        graphPoints.map { $0.stride }.max() ?? 0.0
    }
    
    private var stepsPerMinute: Double {
        let durationInMinutes = completedSession.duration / 60.0
        return durationInMinutes > 0 ? Double(completedSession.totalSteps) / durationInMinutes : 0.0
    }
    
    // MARK: - Private Methods
    
    private func setupGraphData() {
        // Graph data is computed from session data points
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%d시간 %d분 %d초", hours, minutes, seconds)
        } else {
            return String(format: "%d분 %d초", minutes, seconds)
        }
    }
}

// MARK: - Session Graph View

struct SessionGraphView: View {
    let graphPoints: [GraphDataService.GraphPoint]
    @State private var selectedMetric: SummaryGraphMetric = .speed
    
    enum SummaryGraphMetric: String, CaseIterable {
        case speed = "속도"
        case stride = "보폭"
        
        var color: Color {
            switch self {
            case .speed: return .blue
            case .stride: return .green
            }
        }
        
        var unit: String {
            switch self {
            case .speed: return "km/h"
            case .stride: return "cm"
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 12) {
            // Metric selector
            HStack {
                ForEach(SummaryGraphMetric.allCases, id: \.self) { metric in
                    Button(action: { selectedMetric = metric }) {
                        Text(metric.rawValue)
                            .font(.caption)
                            .fontWeight(selectedMetric == metric ? .semibold : .regular)
                            .foregroundColor(selectedMetric == metric ? .white : metric.color)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(selectedMetric == metric ? metric.color : Color.clear)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(metric.color, lineWidth: 1)
                                    )
                            )
                    }
                }
                
                Spacer()
            }
            
            // Chart
            Chart(graphPoints) { point in
                LineMark(
                    x: .value("시간", point.timeInMinutes),
                    y: .value(selectedMetric.rawValue, getValue(for: point))
                )
                .foregroundStyle(selectedMetric.color)
                .interpolationMethod(.catmullRom)
                .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round))
            }
            .chartXAxisLabel("시간 (분)", alignment: .center)
            .chartYAxisLabel("\(selectedMetric.rawValue) (\(selectedMetric.unit))", alignment: .center)
            .frame(height: 150)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    private func getValue(for point: GraphDataService.GraphPoint) -> Double {
        switch selectedMetric {
        case .speed: return point.speed
        case .stride: return point.stride
        }
    }
}

#Preview {
    let session = WalkingSession()
    session.completeSession(totalSteps: 1250, averageSpeed: 4.5, averageStride: 75.0)
    
    // Add some sample data points
    let startTime = session.startTime
    for i in 0..<20 {
        let dataPoint = SessionDataPoint(
            timestamp: startTime.addingTimeInterval(TimeInterval(i * 60)),
            stepCount: i * 60,
            currentSpeed: 4.0 + sin(Double(i) * 0.3) * 1.5,
            currentStride: 70.0 + cos(Double(i) * 0.2) * 8.0
        )
        dataPoint.session = session
        session.sessionDataPoints.append(dataPoint)
    }
    
    return SummaryView(completedSession: session)
        .modelContainer(DataContainer.preview)
}