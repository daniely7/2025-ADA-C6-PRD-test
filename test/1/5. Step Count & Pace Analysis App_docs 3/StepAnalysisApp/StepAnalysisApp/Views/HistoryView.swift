import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \WalkingSession.startTime, order: .reverse) private var sessions: [WalkingSession]
    
    @State private var showingDeleteAlert = false
    @State private var sessionToDelete: WalkingSession?
    @State private var navigateToDetail: WalkingSession?
    
    var body: some View {
        NavigationStack {
            Group {
                if sessions.isEmpty {
                    emptyStateView
                } else {
                    sessionListView
                }
            }
            .navigationTitle("지난 기록")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("뒤로") {
                        dismiss()
                    }
                }
                
                if !sessions.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Menu {
                            Button(action: { /* TODO: Export functionality */ }) {
                                Label("내보내기", systemImage: "square.and.arrow.up")
                            }
                            .disabled(true) // Disabled for v1.0
                            
                            Button(role: .destructive, action: deleteAllSessions) {
                                Label("모든 기록 삭제", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
            }
            .navigationDestination(item: $navigateToDetail) { session in
                SessionDetailView(session: session)
            }
        }
        .alert("세션 삭제", isPresented: $showingDeleteAlert) {
            Button("삭제", role: .destructive) {
                if let session = sessionToDelete {
                    deleteSession(session)
                }
            }
            Button("취소", role: .cancel) { }
        } message: {
            Text("이 운동 기록을 삭제하시겠습니까? 삭제된 기록은 복구할 수 없습니다.")
        }
    }
    
    // MARK: - Empty State View
    
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.1))
                        .frame(width: 120, height: 120)
                    
                    Image(systemName: "figure.walk")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                }
                
                VStack(spacing: 12) {
                    Text("아직 기록이 없습니다")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text("첫 운동을 시작하여\n걷기 데이터를 기록해보세요!")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                
                Button(action: { dismiss() }) {
                    HStack {
                        Image(systemName: "play.fill")
                            .font(.headline)
                        Text("첫 운동 시작하기")
                            .font(.headline)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.blue)
                    )
                }
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
    
    // MARK: - Session List View
    
    private var sessionListView: some View {
        List {
            ForEach(sessions) { session in
                SessionRowView(
                    session: session,
                    onTap: { navigateToDetail = session },
                    onDelete: { 
                        sessionToDelete = session
                        showingDeleteAlert = true
                    }
                )
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            }
            
            // Auto-delete notice
            if sessions.count > 0 {
                Section {
                    AutoDeleteNoticeView()
                        .listRowInsets(EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                }
            }
        }
        .listStyle(.plain)
        .background(Color(.systemGroupedBackground))
    }
    
    // MARK: - Actions
    
    private func deleteSession(_ session: WalkingSession) {
        withAnimation {
            modelContext.delete(session)
            try? modelContext.save()
        }
    }
    
    private func deleteAllSessions() {
        withAnimation {
            sessions.forEach { session in
                modelContext.delete(session)
            }
            try? modelContext.save()
        }
    }
}

// MARK: - Session Row View

struct SessionRowView: View {
    let session: WalkingSession
    let onTap: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 16) {
                // Header with date and duration
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(formatDate(session.startTime))
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text(formatTime(session.startTime))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("운동 시간")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(formatDuration(session.duration))
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.blue)
                    }
                }
                
                // Statistics grid
                HStack(spacing: 16) {
                    StatMini(
                        icon: "figure.walk",
                        value: "\(session.totalSteps)",
                        label: "걸음",
                        color: .blue
                    )
                    
                    StatMini(
                        icon: "speedometer",
                        value: String(format: "%.1f", session.averageSpeed),
                        label: "km/h",
                        color: .green
                    )
                    
                    StatMini(
                        icon: "ruler",
                        value: String(format: "%.0f", session.averageStride),
                        label: "cm",
                        color: .orange
                    )
                    
                    StatMini(
                        icon: "map",
                        value: String(format: "%.2f", estimatedDistance),
                        label: "km",
                        color: .purple
                    )
                }
                
                // Quick action bar
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.caption)
                            .foregroundColor(.blue)
                        
                        Text("상세 보기")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.blue)
                    }
                    
                    Spacer()
                    
                    Button(action: onDelete) {
                        HStack(spacing: 4) {
                            Image(systemName: "trash")
                                .font(.caption)
                            Text("삭제")
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                        .foregroundColor(.red)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.red.opacity(0.1))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
            )
        }
        .buttonStyle(.plain)
    }
    
    private var estimatedDistance: Double {
        Double(session.totalSteps) * session.averageStride / 100000.0
    }
    
    private func StatMini(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(color)
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M월 d일"
        return formatter.string(from: date)
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)시간 \(minutes)분"
        } else {
            return "\(minutes)분"
        }
    }
}

// MARK: - Auto Delete Notice View

struct AutoDeleteNoticeView: View {
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "info.circle.fill")
                .foregroundColor(.blue)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("자동 삭제 안내")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("30일이 지난 운동 기록은 자동으로 삭제됩니다.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.blue.opacity(0.1))
        )
    }
}

#Preview {
    // Create sample sessions
    let container = DataContainer.preview
    
    let session1 = WalkingSession(startTime: Date().addingTimeInterval(-86400))
    session1.completeSession(totalSteps: 1250, averageSpeed: 4.5, averageStride: 75.0)
    
    let session2 = WalkingSession(startTime: Date().addingTimeInterval(-172800))
    session2.completeSession(totalSteps: 980, averageSpeed: 3.8, averageStride: 72.0)
    
    container.mainContext.insert(session1)
    container.mainContext.insert(session2)
    try? container.mainContext.save()
    
    return HistoryView()
        .modelContainer(container)
}