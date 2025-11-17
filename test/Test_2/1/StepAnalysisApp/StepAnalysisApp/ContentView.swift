import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var motionService = MotionService()
    @StateObject private var sessionService = SessionService()
    @State private var showingPermissionAlert = false
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemBackground)
                    .ignoresSafeArea()
                
                VStack(spacing: 40) {
                    Spacer()
                    
                    VStack(spacing: 16) {
                        Text("걷기 분석")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("실시간으로 걸음수, 속도, 보폭을 측정하세요")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    Spacer()
                    
                    if sessionService.isActive {
                        NavigationLink("측정 중...", destination: MeasurementView())
                            .buttonStyle(.borderedProminent)
                            .controlSize(.large)
                    } else {
                        Button(action: startSession) {
                            VStack(spacing: 8) {
                                Image(systemName: "figure.walk")
                                    .font(.system(size: 40))
                                Text("시작하기")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                            }
                            .frame(width: 200, height: 120)
                            .background(Color.accentColor)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                        }
                    }
                    
                    Spacer()
                    
                    NavigationLink("기록 보기", destination: HistoryView())
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                    
                    Spacer()
                }
                .padding()
            }
        }
        .environmentObject(motionService)
        .environmentObject(sessionService)
        .onAppear {
            sessionService.modelContext = modelContext
            sessionService.motionService = motionService
        }
        .alert("권한 필요", isPresented: $showingPermissionAlert) {
            Button("설정으로 이동") {
                if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(settingsUrl)
                }
            }
            Button("취소", role: .cancel) { }
        } message: {
            Text("Motion & Fitness 권한이 필요합니다. 설정에서 권한을 허용해주세요.")
        }
        .alert("오류", isPresented: $showingErrorAlert) {
            Button("확인") { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private func startSession() {
        Task {
            if await motionService.requestPermissions() {
                sessionService.startSession()
            } else {
                showingPermissionAlert = true
            }
        }
    }
}

struct MeasurementView: View {
    @EnvironmentObject var motionService: MotionService
    @EnvironmentObject var sessionService: SessionService
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 30) {
            VStack(spacing: 20) {
                HStack(spacing: 40) {
                    MetricCard(title: "걸음수", value: "\(motionService.stepCount)", unit: "steps")
                    MetricCard(title: "속도", value: String(format: "%.1f", motionService.speed), unit: "km/h")
                    MetricCard(title: "보폭", value: String(format: "%.0f", motionService.strideLength), unit: "cm")
                }
                .padding(.horizontal)
            }
            
            RealTimeGraphView()
                .frame(height: 300)
                .padding(.horizontal)
            
            Spacer()
            
            HStack(spacing: 20) {
                Button(action: pauseSession) {
                    Text(sessionService.isPaused ? "재개" : "일시정지")
                        .font(.headline)
                        .frame(width: 100, height: 50)
                }
                .buttonStyle(.bordered)
                
                Button(action: stopSession) {
                    Text("종료")
                        .font(.headline)
                        .frame(width: 100, height: 50)
                }
                .buttonStyle(.borderedProminent)
                .foregroundColor(.white)
            }
            .padding(.bottom)
        }
        .navigationTitle("측정 중")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            motionService.startTracking()
        }
        .onDisappear {
            motionService.stopTracking()
        }
    }
    
    private func pauseSession() {
        if sessionService.isPaused {
            sessionService.resumeSession()
            motionService.startTracking()
        } else {
            sessionService.pauseSession()
            motionService.stopTracking()
        }
    }
    
    private func stopSession() {
        motionService.stopTracking()
        sessionService.endSession()
        dismiss()
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let unit: String
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.system(size: 36, weight: .bold, design: .default))
                .foregroundColor(.primary)
            
            Text(unit)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(width: 100, height: 100)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct RealTimeGraphView: View {
    @EnvironmentObject var motionService: MotionService
    
    var body: some View {
        VStack {
            Text("속도 그래프")
                .font(.headline)
                .padding(.bottom)
            
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
                
                if !motionService.speedHistory.isEmpty {
                    GraphShape(dataPoints: motionService.speedHistory)
                        .stroke(Color.blue, lineWidth: 2)
                        .padding()
                } else {
                    Text("데이터 수집 중...")
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}

struct GraphShape: Shape {
    let dataPoints: [Double]
    
    func path(in rect: CGRect) -> Path {
        guard dataPoints.count > 1 else { return Path() }
        
        let maxValue = dataPoints.max() ?? 1
        let minValue = dataPoints.min() ?? 0
        let range = maxValue - minValue
        
        var path = Path()
        
        for (index, value) in dataPoints.enumerated() {
            let x = rect.minX + CGFloat(index) / CGFloat(dataPoints.count - 1) * rect.width
            let normalizedValue = range > 0 ? (value - minValue) / range : 0.5
            let y = rect.maxY - CGFloat(normalizedValue) * rect.height
            
            if index == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        
        return path
    }
}

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WalkingSession.startTime, order: .reverse) private var sessions: [WalkingSession]
    
    var body: some View {
        NavigationStack {
            if sessions.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    
                    Text("아직 기록이 없습니다")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Text("첫 운동을 시작해보세요!")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
            } else {
                List {
                    ForEach(sessions) { session in
                        SessionRow(session: session)
                    }
                    .onDelete(perform: deleteSessions)
                }
            }
        }
        .navigationTitle("기록")
        .navigationBarTitleDisplayMode(.large)
    }
    
    private func deleteSessions(offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(sessions[index])
        }
    }
}

struct SessionRow: View {
    let session: WalkingSession
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(session.startTime.formatted(date: .abbreviated, time: .shortened))
                    .font(.headline)
                
                HStack {
                    Text("\(session.totalSteps) 걸음")
                    Text("•")
                    Text(String(format: "%.1f km/h", session.averageSpeed))
                    Text("•")
                    Text(String(format: "%.0f cm", session.averageStrideLength))
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text(formatDuration(session.duration))
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
        }
        .padding(.vertical, 4)
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [WalkingSession.self, StepData.self], inMemory: true)
}