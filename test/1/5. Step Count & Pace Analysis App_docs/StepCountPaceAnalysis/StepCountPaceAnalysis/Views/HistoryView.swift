import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var statisticsService = StatisticsService()
    
    @Query(
        filter: #Predicate<WalkingSession> { $0.isActive == false },
        sort: \WalkingSession.startTime,
        order: .reverse
    ) private var sessions: [WalkingSession]
    
    @State private var selectedSession: WalkingSession?
    @State private var showingSessionDetail = false
    
    var body: some View {
        NavigationView {
            Group {
                if sessions.isEmpty {
                    emptyStateView
                } else {
                    sessionsList
                }
            }
            .navigationTitle("운동 기록")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                statisticsService.setModelContext(modelContext)
            }
        }
        .sheet(isPresented: $showingSessionDetail) {
            if let session = selectedSession {
                SessionDetailView(session: session) {
                    showingSessionDetail = false
                    selectedSession = nil
                }
            }
        }
    }
    
    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "clock.badge.exclamationmark")
                .font(.system(size: 60))
                .foregroundColor(.gray)
                .opacity(0.6)
            
            VStack(spacing: 8) {
                Text("아직 기록이 없습니다")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("첫 운동을 시작해보세요!")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Button(action: {}) {
                HStack {
                    Image(systemName: "play.fill")
                    Text("첫 운동 시작하기")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: 200, minHeight: 50)
                .background(Color.blue)
                .cornerRadius(12)
            }
            
            Spacer()
            Spacer()
        }
        .padding()
    }
    
    // MARK: - Sessions List
    private var sessionsList: some View {
        List {
            // 전체 통계 요약
            statisticsSummarySection
            
            // 세션 목록
            sessionsSection
        }
        .listStyle(InsetGroupedListStyle())
    }
    
    // MARK: - Statistics Summary Section
    private var statisticsSummarySection: some View {
        Section {
            VStack(spacing: 16) {
                HStack {
                    SummaryMetric(
                        title: "총 세션",
                        value: "\(sessions.count)",
                        icon: "list.number"
                    )
                    
                    Divider()
                        .frame(height: 40)
                    
                    SummaryMetric(
                        title: "총 걸음수",
                        value: "\(totalSteps)",
                        icon: "figure.walk"
                    )
                    
                    Divider()
                        .frame(height: 40)
                    
                    SummaryMetric(
                        title: "평균 속도",
                        value: String(format: "%.1f km/h", averageSpeed),
                        icon: "speedometer"
                    )
                }
                
                if let lastSession = sessions.first {
                    HStack {
                        Text("마지막 운동:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text(formatRelativeTime(lastSession.startTime))
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                }
            }
            .padding(.vertical, 8)
        } header: {
            Text("전체 통계")
        }
    }
    
    // MARK: - Sessions Section
    private var sessionsSection: some View {
        Section {
            ForEach(sessions, id: \.id) { session in
                SessionRowView(session: session)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedSession = session
                        showingSessionDetail = true
                    }
            }
            .onDelete(perform: deleteSessions)
        } header: {
            Text("세션 목록")
        }
    }
    
    // MARK: - Computed Properties
    private var totalSteps: Int {
        sessions.map { $0.totalSteps }.reduce(0, +)
    }
    
    private var averageSpeed: Double {
        guard !sessions.isEmpty else { return 0.0 }
        let totalSpeed = sessions.map { $0.averageSpeed }.reduce(0, +)
        return totalSpeed / Double(sessions.count)
    }
    
    // MARK: - Helper Methods
    private func deleteSessions(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(sessions[index])
            }
            
            do {
                try modelContext.save()
            } catch {
                print("세션 삭제 실패: \(error)")
            }
        }
    }
    
    private func formatRelativeTime(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Summary Metric Component
struct SummaryMetric: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
            
            Text(value)
                .font(.headline)
                .fontWeight(.semibold)
            
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Session Row View
struct SessionRowView: View {
    let session: WalkingSession
    
    var body: some View {
        HStack(spacing: 12) {
            // 세션 아이콘
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.blue.opacity(0.1))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: "figure.walk.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                // 날짜와 시간
                Text(formatSessionDate(session.startTime))
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(formatSessionTime(session.startTime))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                // 주요 통계
                HStack(spacing: 16) {
                    SessionStat(icon: "figure.walk", value: "\(session.totalSteps)보")
                    SessionStat(icon: "speedometer", value: String(format: "%.1f km/h", session.averageSpeed))
                    SessionStat(icon: "clock", value: session.formattedDuration)
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // 화살표 아이콘
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
    
    private func formatSessionDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
    
    private func formatSessionTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Session Stat Component
struct SessionStat: View {
    let icon: String
    let value: String
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
            Text(value)
        }
    }
}

#Preview {
    HistoryView()
        .modelContainer(DataContainer.preview)
}