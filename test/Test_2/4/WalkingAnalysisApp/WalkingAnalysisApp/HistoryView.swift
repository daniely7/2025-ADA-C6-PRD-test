import SwiftUI
import CoreData

struct HistoryView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \WalkingSession.startTime, ascending: false)],
        animation: .default)
    private var sessions: FetchedResults<WalkingSession>
    
    var body: some View {
        NavigationView {
            Group {
                if sessions.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "figure.walk.circle")
                            .font(.system(size: 80))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        Text("아직 기록이 없습니다.")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        
                        Text("첫 운동을 시작해보세요!")
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(sessions, id: \.self) { session in
                            NavigationLink(destination: SessionDetailView(session: session)) {
                                SessionRowView(session: session)
                            }
                        }
                        .onDelete(perform: deleteSessions)
                    }
                }
            }
            .navigationTitle("운동 기록")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func deleteSessions(offsets: IndexSet) {
        withAnimation {
            offsets.map { sessions[$0] }.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                print("Error deleting session: \(error)")
            }
        }
    }
}

struct SessionRowView: View {
    let session: WalkingSession
    
    private var sessionDate: String {
        guard let startTime = session.startTime else { return "" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: startTime)
    }
    
    private var sessionDuration: String {
        guard let startTime = session.startTime,
              let endTime = session.endTime else { return "0분" }
        let duration = endTime.timeIntervalSince(startTime)
        let minutes = Int(duration / 60)
        return "\(minutes)분"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(sessionDate)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text(sessionDuration)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            HStack(spacing: 20) {
                VStack(alignment: .leading) {
                    Text("\(session.totalSteps) 걸음")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                    Text("걸음수")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack(alignment: .leading) {
                    Text(String(format: "%.1f km/h", session.averageSpeed))
                        .font(.subheadline)
                        .foregroundColor(.green)
                    Text("평균 속도")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack(alignment: .leading) {
                    Text(String(format: "%.1f cm", session.averageStrideLength))
                        .font(.subheadline)
                        .foregroundColor(.orange)
                    Text("평균 보폭")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
        }
        .padding(.vertical, 4)
    }
}

struct SessionDetailView: View {
    let session: WalkingSession
    @Environment(\.managedObjectContext) private var viewContext
    
    private var sessionDate: String {
        guard let startTime = session.startTime else { return "" }
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.timeStyle = .short
        return formatter.string(from: startTime)
    }
    
    private var sessionDuration: TimeInterval {
        guard let startTime = session.startTime,
              let endTime = session.endTime else { return 0 }
        return endTime.timeIntervalSince(startTime)
    }
    
    private var formattedDuration: String {
        let minutes = Int(sessionDuration / 60)
        let seconds = Int(sessionDuration.truncatingRemainder(dividingBy: 60))
        return String(format: "%d분 %d초", minutes, seconds)
    }
    
    private var dataPoints: [WalkingDataPointData] {
        guard let points = session.dataPoints as? Set<WalkingDataPoint> else { return [] }
        return points.compactMap { point in
            guard let timestamp = point.timestamp else { return nil }
            return WalkingDataPointData(
                timestamp: timestamp,
                stepCount: Int(point.stepCount),
                speed: point.speed,
                strideLength: point.strideLength
            )
        }.sorted { $0.timestamp < $1.timestamp }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                Text(sessionDate)
                    .font(.title2)
                    .foregroundColor(.secondary)
                    .padding(.top)
                
                VStack(spacing: 20) {
                    SummaryCard(
                        title: "운동 시간",
                        value: formattedDuration,
                        icon: "clock",
                        color: .blue
                    )
                    
                    HStack(spacing: 15) {
                        SummaryCard(
                            title: "총 걸음수",
                            value: "\(session.totalSteps)",
                            icon: "figure.walk",
                            color: .green
                        )
                        
                        SummaryCard(
                            title: "평균 속도",
                            value: String(format: "%.1f km/h", session.averageSpeed),
                            icon: "speedometer",
                            color: .orange
                        )
                    }
                    
                    SummaryCard(
                        title: "평균 보폭",
                        value: String(format: "%.1f cm", session.averageStrideLength),
                        icon: "ruler",
                        color: .purple
                    )
                }
                .padding(.horizontal)
                
                if !dataPoints.isEmpty {
                    VStack(spacing: 15) {
                        Text("속도 변화")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        SpeedLineChart(dataPoints: dataPoints)
                            .frame(height: 200)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(.ultraThinMaterial)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 15)
                                    .stroke(.blue.opacity(0.3), lineWidth: 1)
                            )
                    }
                    .padding(.horizontal)
                }
                
                Spacer(minLength: 50)
            }
        }
        .navigationTitle("운동 상세")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    HistoryView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}