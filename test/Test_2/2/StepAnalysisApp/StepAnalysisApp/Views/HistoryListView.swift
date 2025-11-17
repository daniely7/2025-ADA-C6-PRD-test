import SwiftUI

struct HistoryListView: View {
    @StateObject private var viewModel = HistoryViewModel()
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationView {
            VStack {
                if viewModel.hasSessions {
                    sessionsList
                } else if viewModel.isLoading {
                    loadingView
                } else {
                    emptyStateView
                }
            }
            .navigationTitle("걷기 기록")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("새로고침") {
                            viewModel.refreshSessions()
                        }
                        Button("오래된 기록 삭제", role: .destructive) {
                            showingDeleteAlert = true
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .alert("기록 삭제", isPresented: $showingDeleteAlert) {
                Button("취소", role: .cancel) { }
                Button("삭제", role: .destructive) {
                    viewModel.deleteOldSessions()
                }
            } message: {
                Text("30일 이상 된 기록을 모두 삭제하시겠습니까?")
            }
        }
        .onAppear {
            viewModel.loadSessions()
        }
    }
    
    private var sessionsList: some View {
        List {
            summarySection
            
            Section("최근 기록") {
                ForEach(viewModel.sessions, id: \.id) { session in
                    NavigationLink(destination: SessionDetailView(session: session)) {
                        SessionRowView(session: session)
                    }
                }
                .onDelete(perform: deleteSessions)
            }
        }
        .refreshable {
            viewModel.refreshSessions()
        }
    }
    
    private var summarySection: some View {
        Section("통계") {
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("총 걸음수")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(viewModel.formattedTotalSteps)
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("평균 운동시간")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(viewModel.formattedAverageSessionDuration)
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                }
                
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("총 세션")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(viewModel.totalSessions)회")
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    
                    Spacer()
                }
            }
            .padding(.vertical, 8)
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            Text("기록을 불러오는 중...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Image(systemName: "figure.walk.circle")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            VStack(spacing: 8) {
                Text("아직 기록이 없습니다")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("첫 걷기 세션을 시작해보세요!")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Button("첫 세션 시작하기") {
                // This would typically navigate to the walking view
                // For now, we'll just show a message
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    private func deleteSessions(offsets: IndexSet) {
        for index in offsets {
            let session = viewModel.sessions[index]
            viewModel.deleteSession(session)
        }
    }
}

struct SessionRowView: View {
    let session: WalkingSession
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(DateHelper.formatDate(session.startTime))
                    .font(.headline)
                
                Text("\(DateHelper.formatTime(session.startTime)) - \(session.endTime.map(DateHelper.formatTime) ?? "진행중")")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 16) {
                    statView(
                        value: ValidationHelper.formatStepCount(session.totalSteps),
                        label: "걸음",
                        color: .blue
                    )
                    
                    statView(
                        value: ValidationHelper.formatSpeed(session.averageSpeed),
                        label: "km/h",
                        color: .green
                    )
                }
                
                Text(session.formattedDuration)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
    
    private func statView(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(color)
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    HistoryListView()
}