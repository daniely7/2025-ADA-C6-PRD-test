import SwiftUI

struct SummaryView: View {
    let session: WalkingSession
    let onDismiss: () -> Void
    
    @StateObject private var statisticsService = StatisticsService()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // 헤더
                    headerSection
                    
                    // 주요 통계 카드들
                    statisticsCards
                    
                    // 세션 그래프
                    sessionGraph
                    
                    // 상세 통계
                    detailStatistics
                    
                    // 홈으로 돌아가기 버튼
                    dismissButton
                }
                .padding()
            }
            .navigationTitle("운동 완료")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("완료") {
                        onDismiss()
                    }
                }
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)
            
            Text("운동을 완료했습니다!")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("세션 시간: \(session.formattedDuration)")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Statistics Cards
    private var statisticsCards: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            StatisticCard(
                icon: "figure.walk",
                title: "총 걸음수",
                value: "\(session.totalSteps)",
                unit: "보",
                color: .blue
            )
            
            StatisticCard(
                icon: "speedometer",
                title: "평균 속도",
                value: String(format: "%.1f", session.averageSpeed),
                unit: "km/h",
                color: .green
            )
            
            StatisticCard(
                icon: "ruler",
                title: "평균 보폭",
                value: String(format: "%.0f", session.averageStrideLength),
                unit: "cm",
                color: .orange
            )
            
            StatisticCard(
                icon: "clock",
                title: "운동 시간",
                value: session.formattedDuration,
                unit: "",
                color: .purple
            )
        }
    }
    
    // MARK: - Session Graph
    private var sessionGraph: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("속도 변화")
                .font(.headline)
                .fontWeight(.semibold)
            
            if !session.dataPoints.isEmpty {
                RealTimeGraphView(dataPoints: session.dataPoints)
                    .frame(height: 200)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
                    .frame(height: 200)
                    .overlay(
                        Text("그래프 데이터 없음")
                            .foregroundColor(.secondary)
                    )
            }
        }
    }
    
    // MARK: - Detail Statistics
    private var detailStatistics: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("상세 통계")
                .font(.headline)
                .fontWeight(.semibold)
            
            if !session.dataPoints.isEmpty {
                let speeds = session.dataPoints.map { $0.speed }
                let strides = session.dataPoints.map { $0.stride }
                
                VStack(spacing: 12) {
                    DetailRow(
                        title: "최고 속도",
                        value: String(format: "%.1f km/h", speeds.max() ?? 0)
                    )
                    
                    DetailRow(
                        title: "최저 속도",
                        value: String(format: "%.1f km/h", speeds.min() ?? 0)
                    )
                    
                    DetailRow(
                        title: "최대 보폭",
                        value: String(format: "%.0f cm", strides.max() ?? 0)
                    )
                    
                    DetailRow(
                        title: "최소 보폭",
                        value: String(format: "%.0f cm", strides.min() ?? 0)
                    )
                    
                    DetailRow(
                        title: "추정 거리",
                        value: String(format: "%.2f km", estimatedDistance)
                    )
                    
                    DetailRow(
                        title: "시작 시간",
                        value: formatTime(session.startTime)
                    )
                    
                    DetailRow(
                        title: "종료 시간",
                        value: formatTime(session.endTime ?? Date())
                    )
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
        }
    }
    
    // MARK: - Dismiss Button
    private var dismissButton: some View {
        Button(action: onDismiss) {
            HStack {
                Image(systemName: "house.fill")
                Text("홈으로 돌아가기")
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Color.blue)
            .cornerRadius(12)
        }
        .padding(.top)
    }
    
    // MARK: - Helper Methods
    private var estimatedDistance: Double {
        let strideInMeters = session.averageStrideLength / 100.0 // cm를 m로 변환
        return Double(session.totalSteps) * strideInMeters / 1000.0 // km로 변환
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .medium
        formatter.dateStyle = .none
        return formatter.string(from: date)
    }
}

// MARK: - Statistic Card Component
struct StatisticCard: View {
    let icon: String
    let title: String
    let value: String
    let unit: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                
                if !unit.isEmpty {
                    Text(unit)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 100)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Detail Row Component
struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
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
    
    // 샘플 데이터 포인트 추가
    let dataPoints = (0..<10).map { i in
        DataPoint(
            timestamp: sampleSession.startTime.addingTimeInterval(Double(i * 180)),
            stepCount: 250 * (i + 1),
            speed: 4.0 + Double.random(in: -1...1),
            stride: 75.0 + Double.random(in: -5...5)
        )
    }
    sampleSession.dataPoints = dataPoints
    
    return SummaryView(session: sampleSession) {
        print("Summary dismissed")
    }
    .modelContainer(DataContainer.preview)
}