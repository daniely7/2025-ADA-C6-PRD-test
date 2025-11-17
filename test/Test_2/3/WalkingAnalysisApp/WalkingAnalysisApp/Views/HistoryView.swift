import SwiftUI

struct HistoryView: View {
    @ObservedObject var sessionManager: SessionManager
    @Environment(\.dismiss) private var dismiss
    @State private var sessions: [WalkingSession] = []
    
    var body: some View {
        NavigationView {
            Group {
                if sessions.isEmpty {
                    EmptyHistoryView()
                } else {
                    List {
                        ForEach(sessions, id: \.startTime) { session in
                            NavigationLink(destination: SessionDetailView(session: session)) {
                                SessionRowView(session: session)
                            }
                        }
                        .onDelete(perform: deleteSessions)
                    }
                }
            }
            .navigationTitle("지난 기록")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("닫기") {
                        dismiss()
                    }
                }
                
                if !sessions.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        EditButton()
                    }
                }
            }
            .onAppear {
                loadSessions()
            }
        }
    }
    
    private func loadSessions() {
        sessions = sessionManager.getSavedSessions()
    }
    
    private func deleteSessions(offsets: IndexSet) {
        for index in offsets {
            sessionManager.deleteSession(sessions[index])
        }
        loadSessions()
    }
}

struct EmptyHistoryView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("아직 기록이 없습니다")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text("첫 운동을 시작해보세요!")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
}

struct SessionRowView: View {
    let session: WalkingSession
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }
    
    private var durationFormatter: DateComponentsFormatter {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute, .second]
        formatter.unitsStyle = .abbreviated
        return formatter
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(dateFormatter.string(from: session.startTime))
                    .font(.headline)
                
                Spacer()
                
                Text(durationFormatter.string(from: session.duration) ?? "")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack(spacing: 20) {
                MetricPill(icon: "figure.walk", value: "\(session.totalSteps)", label: "걸음")
                MetricPill(icon: "speedometer", value: String(format: "%.1f", session.averageSpeed), label: "km/h")
                MetricPill(icon: "ruler", value: String(format: "%.0f", session.averageStrideLength), label: "cm")
            }
        }
        .padding(.vertical, 4)
    }
}

struct MetricPill: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundColor(.blue)
            
            Text(value)
                .font(.caption)
                .fontWeight(.medium)
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.blue.opacity(0.1))
        .cornerRadius(8)
    }
}