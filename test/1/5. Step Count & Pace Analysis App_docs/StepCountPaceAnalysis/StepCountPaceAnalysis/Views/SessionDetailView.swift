import SwiftUI

struct SessionDetailView: View {
    let session: WalkingSession
    let onDismiss: () -> Void
    
    @StateObject private var statisticsService = StatisticsService()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // 헤더
                    headerSection
                    
                    // 주요 통계
                    mainStatistics
                    
                    // 그래프
                    sessionGraph
                    
                    // 상세 분석
                    detailedAnalysis
                    
                    // 시간 정보
                    timeInformation
                }
                .padding()
            }
            .navigationTitle("세션 상세")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("닫기") {
                        onDismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: {}) {
                            Label("공유", systemImage: "square.and.arrow.up")
                        }
                        
                        Button(role: .destructive, action: {}) {
                            Label("세션 삭제", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 12) {
            // 날짜 및 시간
            Text(formatSessionDate(session.startTime))
                .font(.title)
                .fontWeight(.bold)
            
            Text("\(formatTime(session.startTime)) - \(formatTime(session.endTime ?? Date()))")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            // 운동 시간 강조
            HStack {
                Image(systemName: "clock.fill")
                    .foregroundColor(.blue)
                Text(session.formattedDuration)
                    .font(.title2)
                    .fontWeight(.semibold)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.blue.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    // MARK: - Main Statistics
    private var mainStatistics: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            MainStatCard(
                icon: "figure.walk",
                title: "총 걸음수",
                value: "\(session.totalSteps)",
                unit: "보",
                color: .blue
            )
            
            MainStatCard(
                icon: "speedometer",
                title: "평균 속도",
                value: String(format: "%.1f", session.averageSpeed),
                unit: "km/h",
                color: .green
            )
            
            MainStatCard(
                icon: "ruler",
                title: "평균 보폭",
                value: String(format: "%.0f", session.averageStrideLength),
                unit: "cm",
                color: .orange
            )
            
            MainStatCard(
                icon: "location",
                title: "추정 거리",
                value: String(format: "%.2f", estimatedDistance),
                unit: "km",
                color: .purple
            )
        }
    }
    
    // MARK: - Session Graph
    private var sessionGraph: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("속도 변화 그래프")
                .font(.headline)
                .fontWeight(.semibold)
            
            if !session.dataPoints.isEmpty {
                RealTimeGraphView(dataPoints: session.dataPoints)
                    .frame(height: 250)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
                    .frame(height: 250)
                    .overlay(
                        VStack {
                            Image(systemName: "chart.line.uptrend.xyaxis")
                                .font(.largeTitle)
                                .foregroundColor(.gray)
                            Text("그래프 데이터 없음")
                                .foregroundColor(.secondary)
                        }
                    )
            }
        }
    }
    
    // MARK: - Detailed Analysis
    private var detailedAnalysis: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("상세 분석")
                .font(.headline)
                .fontWeight(.semibold)
            
            if !session.dataPoints.isEmpty {
                let speeds = session.dataPoints.map { $0.speed }
                let strides = session.dataPoints.map { $0.stride }
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    AnalysisCard(
                        title: "최고 속도",
                        value: String(format: "%.1f km/h", speeds.max() ?? 0),
                        icon: "arrow.up.circle.fill",
                        color: .green
                    )
                    
                    AnalysisCard(
                        title: "최저 속도",
                        value: String(format: "%.1f km/h", speeds.min() ?? 0),
                        icon: "arrow.down.circle.fill",
                        color: .red
                    )
                    
                    AnalysisCard(
                        title: "최대 보폭",
                        value: String(format: "%.0f cm", strides.max() ?? 0),
                        icon: "arrow.up.circle.fill",
                        color: .blue
                    )
                    
                    AnalysisCard(
                        title: "최소 보폭",
                        value: String(format: "%.0f cm", strides.min() ?? 0),
                        icon: "arrow.down.circle.fill",
                        color: .orange
                    )
                }
                
                // 추가 통계
                VStack(spacing: 12) {
                    DetailStatRow(
                        title: "속도 변동성",
                        value: String(format: "%.2f km/h", calculateVariability(speeds)),
                        description: "속도의 표준편차"
                    )
                    
                    DetailStatRow(
                        title: "보폭 변동성",
                        value: String(format: "%.1f cm", calculateVariability(strides)),
                        description: "보폭의 표준편차"
                    )
                    
                    DetailStatRow(
                        title: "데이터 포인트",
                        value: "\(session.dataPoints.count)개",
                        description: "수집된 측정 데이터 개수"
                    )
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
        }
    }
    
    // MARK: - Time Information
    private var timeInformation: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("시간 정보")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                TimeInfoRow(
                    title: "시작 시간",
                    value: formatDetailedTime(session.startTime)
                )
                
                TimeInfoRow(
                    title: "종료 시간",
                    value: formatDetailedTime(session.endTime ?? Date())
                )
                
                TimeInfoRow(
                    title: "총 운동 시간",
                    value: session.formattedDuration
                )
                
                TimeInfoRow(
                    title: "평균 페이스",
                    value: formatAveragePace()
                )
                
                TimeInfoRow(
                    title: "세션 날짜",
                    value: formatLongDate(session.startTime)
                )
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }
    
    // MARK: - Helper Methods
    private var estimatedDistance: Double {
        let strideInMeters = session.averageStrideLength / 100.0
        return Double(session.totalSteps) * strideInMeters / 1000.0
    }
    
    private func calculateVariability(_ values: [Double]) -> Double {
        guard values.count > 1 else { return 0.0 }
        
        let mean = values.reduce(0, +) / Double(values.count)
        let squaredDifferences = values.map { pow($0 - mean, 2) }
        let variance = squaredDifferences.reduce(0, +) / Double(values.count - 1)
        
        return sqrt(variance)
    }
    
    private func formatSessionDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .medium
        formatter.dateStyle = .none
        return formatter.string(from: date)
    }
    
    private func formatDetailedTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter.string(from: date)
    }
    
    private func formatLongDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy년 M월 d일 EEEE"
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: date)
    }
    
    private func formatAveragePace() -> String {
        guard session.totalSteps > 0 else { return "0 걸음/분" }
        
        let durationMinutes = session.duration / 60.0
        let stepsPerMinute = Double(session.totalSteps) / durationMinutes
        
        return String(format: "%.0f 걸음/분", stepsPerMinute)
    }
}

// MARK: - Main Stat Card Component
struct MainStatCard: View {
    let icon: String
    let title: String
    let value: String
    let unit: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text(value)
                    .font(.title)
                    .fontWeight(.bold)
                
                if !unit.isEmpty {
                    Text(unit)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 120)
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

// MARK: - Analysis Card Component
struct AnalysisCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Detail Stat Row Component
struct DetailStatRow: View {
    let title: String
    let value: String
    let description: String
    
    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.blue)
            }
            
            HStack {
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
        }
    }
}

// MARK: - Time Info Row Component
struct TimeInfoRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }
}

#Preview {
    let sampleSession = WalkingSession(startTime: Date().addingTimeInterval(-1800))
    sampleSession.endTime = Date()
    sampleSession.totalSteps = 2500
    sampleSession.averageSpeed = 4.5
    sampleSession.averageStrideLength = 75.0
    
    return SessionDetailView(session: sampleSession) {
        print("Detail view dismissed")
    }
}