import SwiftUI
import Charts

struct SessionDetailView: View {
    let session: WalkingSession
    @StateObject private var graphDataService = GraphDataService()
    @State private var selectedGraphType: DetailGraphType = .speed
    @State private var showingShareSheet = false
    
    enum DetailGraphType: String, CaseIterable {
        case speed = "속도"
        case stride = "보폭"
        case pace = "페이스"
        
        var unit: String {
            switch self {
            case .speed: return "km/h"
            case .stride: return "cm" 
            case .pace: return "걸음/분"
            }
        }
        
        var color: Color {
            switch self {
            case .speed: return .blue
            case .stride: return .green
            case .pace: return .purple
            }
        }
        
        var icon: String {
            switch self {
            case .speed: return "speedometer"
            case .stride: return "ruler"
            case .pace: return "metronome"
            }
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Session Header
                VStack(spacing: 16) {
                    // Date and time
                    VStack(spacing: 8) {
                        Text(formatFullDate(session.startTime))
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        HStack(spacing: 16) {
                            Label(formatTime(session.startTime), systemImage: "clock")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            Label(formatDuration(session.duration), systemImage: "timer")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // Quick stats
                    HStack(spacing: 16) {
                        QuickStat(
                            title: "총 걸음수",
                            value: "\(session.totalSteps)",
                            icon: "figure.walk",
                            color: .blue
                        )
                        
                        QuickStat(
                            title: "평균 속도",
                            value: String(format: "%.1f km/h", session.averageSpeed),
                            icon: "speedometer",
                            color: .green
                        )
                        
                        QuickStat(
                            title: "평균 보폭",
                            value: String(format: "%.0f cm", session.averageStride),
                            icon: "ruler",
                            color: .orange
                        )
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.secondarySystemBackground))
                )
                
                // Detailed Graph Section
                VStack(spacing: 16) {
                    HStack {
                        Text("상세 그래프")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Spacer()
                        
                        Menu {
                            Button(action: { /* TODO: Export graph */ }) {
                                Label("그래프 내보내기", systemImage: "square.and.arrow.up")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                                .foregroundColor(.blue)
                        }
                    }
                    
                    // Graph type selector
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(DetailGraphType.allCases, id: \.self) { type in
                                Button(action: { selectedGraphType = type }) {
                                    HStack(spacing: 8) {
                                        Image(systemName: type.icon)
                                            .font(.caption)
                                        
                                        Text(type.rawValue)
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                    }
                                    .foregroundColor(selectedGraphType == type ? .white : type.color)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(selectedGraphType == type ? type.color : Color.clear)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 16)
                                                    .stroke(type.color, lineWidth: 1.5)
                                            )
                                    )
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Graph
                    DetailGraphView(
                        graphPoints: graphPoints,
                        selectedType: selectedGraphType
                    )
                    .frame(height: 300)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.secondarySystemBackground))
                )
                
                // Advanced Statistics
                VStack(spacing: 16) {
                    HStack {
                        Text("상세 통계")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Spacer()
                    }
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 2), spacing: 16) {
                        AdvancedStatCard(
                            title: "최고 속도",
                            value: String(format: "%.1f km/h", maxSpeed),
                            icon: "arrow.up.circle.fill",
                            color: .green
                        )
                        
                        AdvancedStatCard(
                            title: "최저 속도",
                            value: String(format: "%.1f km/h", minSpeed),
                            icon: "arrow.down.circle.fill",
                            color: .orange
                        )
                        
                        AdvancedStatCard(
                            title: "최대 보폭",
                            value: String(format: "%.0f cm", maxStride),
                            icon: "ruler.fill",
                            color: .blue
                        )
                        
                        AdvancedStatCard(
                            title: "예상 거리",
                            value: String(format: "%.2f km", estimatedDistance),
                            icon: "map.fill",
                            color: .purple
                        )
                        
                        AdvancedStatCard(
                            title: "분당 걸음수",
                            value: String(format: "%.0f", stepsPerMinute),
                            icon: "metronome.fill",
                            color: .red
                        )
                        
                        AdvancedStatCard(
                            title: "소모 칼로리",
                            value: String(format: "%.0f kcal", estimatedCalories),
                            icon: "flame.fill",
                            color: .orange
                        )
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.secondarySystemBackground))
                )
                
                // Session Timeline
                if !graphPoints.isEmpty {
                    VStack(spacing: 16) {
                        HStack {
                            Text("운동 구간 분석")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Spacer()
                        }
                        
                        TimelineView(graphPoints: graphPoints, session: session)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.secondarySystemBackground))
                    )
                }
            }
            .padding()
        }
        .navigationTitle("운동 상세")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingShareSheet = true }) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .onAppear {
            setupGraphData()
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(items: [createShareText()])
        }
    }
    
    // MARK: - Helper Views
    
    private func QuickStat(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            VStack(spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.tertiarySystemBackground))
        )
    }
    
    private func AdvancedStatCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Text(value)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.tertiarySystemBackground))
        )
    }
    
    // MARK: - Computed Properties
    
    private var graphPoints: [GraphDataService.GraphPoint] {
        graphDataService.convertToGraphPoints(
            from: session.sessionDataPoints.sorted { $0.timestamp < $1.timestamp },
            sessionStartTime: session.startTime
        )
    }
    
    private var maxSpeed: Double {
        graphPoints.map { $0.speed }.max() ?? 0.0
    }
    
    private var minSpeed: Double {
        let speeds = graphPoints.compactMap { $0.speed > 0 ? $0.speed : nil }
        return speeds.min() ?? 0.0
    }
    
    private var maxStride: Double {
        graphPoints.map { $0.stride }.max() ?? 0.0
    }
    
    private var estimatedDistance: Double {
        Double(session.totalSteps) * session.averageStride / 100000.0
    }
    
    private var stepsPerMinute: Double {
        let durationInMinutes = session.duration / 60.0
        return durationInMinutes > 0 ? Double(session.totalSteps) / durationInMinutes : 0.0
    }
    
    private var estimatedCalories: Double {
        // Rough estimation: 0.04 calories per step for average person
        return Double(session.totalSteps) * 0.04
    }
    
    // MARK: - Private Methods
    
    private func setupGraphData() {
        // Graph data is computed from session data points
    }
    
    private func formatFullDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        return formatter.string(from: date)
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    private func createShareText() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        
        return """
        🚶‍♂️ 걷기 운동 기록
        📅 \(dateFormatter.string(from: session.startTime))
        ⏱️ 운동 시간: \(formatDuration(session.duration))
        
        📊 운동 결과:
        👣 총 걸음수: \(session.totalSteps)걸음
        🏃‍♂️ 평균 속도: \(String(format: "%.1f", session.averageSpeed))km/h
        📏 평균 보폭: \(String(format: "%.0f", session.averageStride))cm
        🗺️ 예상 거리: \(String(format: "%.2f", estimatedDistance))km
        🔥 소모 칼로리: \(String(format: "%.0f", estimatedCalories))kcal
        
        걷기 분석 앱으로 기록된 데이터입니다.
        """
    }
}

// MARK: - Detail Graph View

struct DetailGraphView: View {
    let graphPoints: [GraphDataService.GraphPoint]
    let selectedType: SessionDetailView.DetailGraphType
    
    var body: some View {
        Chart(graphPoints) { point in
            LineMark(
                x: .value("시간", point.timeInMinutes),
                y: .value(selectedType.rawValue, getValue(for: point))
            )
            .foregroundStyle(selectedType.color)
            .interpolationMethod(.catmullRom)
            .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
        }
        .chartXAxisLabel("시간 (분)", alignment: .center)
        .chartYAxisLabel("\(selectedType.rawValue) (\(selectedType.unit))", alignment: .center)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
        )
    }
    
    private func getValue(for point: GraphDataService.GraphPoint) -> Double {
        switch selectedType {
        case .speed:
            return point.speed
        case .stride:
            return point.stride
        case .pace:
            // Calculate pace as steps per minute
            return point.timeFromStart > 0 ? Double(point.stepCount) / (point.timeFromStart / 60.0) : 0
        }
    }
}

// MARK: - Timeline View

struct TimelineView: View {
    let graphPoints: [GraphDataService.GraphPoint]
    let session: WalkingSession
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(timelineItems, id: \.time) { item in
                HStack(spacing: 12) {
                    // Time marker
                    VStack(spacing: 4) {
                        Circle()
                            .fill(item.color)
                            .frame(width: 12, height: 12)
                        
                        Rectangle()
                            .fill(Color(.separator))
                            .frame(width: 2, height: 20)
                    }
                    
                    // Content
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.time)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text(item.description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    Spacer()
                }
            }
        }
    }
    
    private var timelineItems: [(time: String, description: String, color: Color)] {
        guard !graphPoints.isEmpty else { return [] }
        
        var items: [(time: String, description: String, color: Color)] = []
        
        // Start
        items.append((
            time: "시작",
            description: "운동을 시작했습니다",
            color: .green
        ))
        
        // Middle milestones
        let quarterPoint = graphPoints.count / 4
        let halfPoint = graphPoints.count / 2
        let threeQuarterPoint = (graphPoints.count * 3) / 4
        
        if quarterPoint < graphPoints.count {
            let point = graphPoints[quarterPoint]
            items.append((
                time: String(format: "%.0f분", point.timeInMinutes),
                description: String(format: "속도: %.1f km/h, 걸음: %d", point.speed, point.stepCount),
                color: .blue
            ))
        }
        
        if halfPoint < graphPoints.count {
            let point = graphPoints[halfPoint]
            items.append((
                time: String(format: "%.0f분", point.timeInMinutes),
                description: String(format: "중간 지점 - 속도: %.1f km/h", point.speed),
                color: .orange
            ))
        }
        
        if threeQuarterPoint < graphPoints.count {
            let point = graphPoints[threeQuarterPoint]
            items.append((
                time: String(format: "%.0f분", point.timeInMinutes),
                description: String(format: "속도: %.1f km/h, 보폭: %.0f cm", point.speed, point.stride),
                color: .blue
            ))
        }
        
        // End
        items.append((
            time: "종료",
            description: "운동을 완료했습니다",
            color: .red
        ))
        
        return items
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    let session = WalkingSession()
    session.completeSession(totalSteps: 1500, averageSpeed: 4.8, averageStride: 78.0)
    
    // Add sample data points
    for i in 0..<30 {
        let dataPoint = SessionDataPoint(
            timestamp: session.startTime.addingTimeInterval(TimeInterval(i * 60)),
            stepCount: i * 50,
            currentSpeed: 4.0 + sin(Double(i) * 0.2) * 2.0,
            currentStride: 70.0 + cos(Double(i) * 0.15) * 15.0
        )
        dataPoint.session = session
        session.sessionDataPoints.append(dataPoint)
    }
    
    return SessionDetailView(session: session)
        .modelContainer(DataContainer.preview)
}