import SwiftUI

struct MeasurementView: View {
    @ObservedObject var coreMotionService: CoreMotionService
    @StateObject private var sessionService: SessionService
    @StateObject private var graphDataService = GraphDataService()
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var navigateToSummary = false
    @State private var showingStopAlert = false
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    
    init(coreMotionService: CoreMotionService) {
        self.coreMotionService = coreMotionService
        // We'll initialize sessionService in onAppear since we need modelContext
        self._sessionService = StateObject(wrappedValue: SessionService(
            coreMotionService: coreMotionService,
            modelContext: ModelContext(DataContainer.shared.container)
        ))
    }
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Top metrics section
                VStack(spacing: 20) {
                    HStack(spacing: 30) {
                        MetricCard(
                            title: "걸음수",
                            value: "\(coreMotionService.currentSteps)",
                            unit: "steps"
                        )
                        
                        MetricCard(
                            title: "속도",
                            value: String(format: "%.1f", coreMotionService.currentSpeed),
                            unit: "km/h"
                        )
                        
                        MetricCard(
                            title: "보폭",
                            value: String(format: "%.0f", coreMotionService.currentStride),
                            unit: "cm"
                        )
                    }
                    
                    // Session duration
                    VStack(spacing: 4) {
                        Text("운동 시간")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text(formatDuration(sessionService.sessionDuration))
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 20)
                .background(Color(.systemBackground))
                
                // Real-time graph section
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("실시간 그래프")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Spacer()
                        
                        // Pace indicator
                        HStack(spacing: 8) {
                            Circle()
                                .fill(graphDataService.calculatePaceChange().color)
                                .frame(width: 8, height: 8)
                            
                            Text(graphDataService.calculatePaceChange().description)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    RealTimeGraphView(graphDataService: graphDataService)
                        .frame(height: geometry.size.height * 0.4)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(16)
                .padding(.horizontal)
                .padding(.top, 20)
                
                Spacer()
                
                // Control buttons
                HStack(spacing: 30) {
                    // Pause/Resume button
                    Button(action: togglePause) {
                        HStack {
                            Image(systemName: sessionService.sessionState == .paused ? "play.fill" : "pause.fill")
                                .font(.title2)
                            Text(sessionService.sessionState == .paused ? "재개" : "일시정지")
                                .font(.headline)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(width: 120, height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(sessionService.sessionState == .paused ? Color.green : Color.orange)
                        )
                    }
                    
                    // Stop button
                    Button(action: { showingStopAlert = true }) {
                        HStack {
                            Image(systemName: "stop.fill")
                                .font(.title2)
                            Text("종료")
                                .font(.headline)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(width: 120, height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(Color.red)
                        )
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle("측정 중")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            setupSessionService()
            startSession()
        }
        .onReceive(Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()) {
            _ in updateGraphData()
        }
        .navigationDestination(isPresented: $navigateToSummary) {
            if let session = sessionService.currentSession {
                SummaryView(completedSession: session)
            }
        }
        .alert("측정 종료", isPresented: $showingStopAlert) {
            Button("계속 측정", role: .cancel) { }
            Button("종료", role: .destructive) {
                stopSession()
            }
        } message: {
            Text("측정을 종료하시겠습니까? 현재까지의 데이터가 저장됩니다.")
        }
        .alert("오류", isPresented: $showingErrorAlert) {
            Button("확인", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Helper Views
    
    private func MetricCard(title: String, value: String, unit: String) -> some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            VStack(spacing: 2) {
                Text(value)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.tertiarySystemBackground))
        )
    }
    
    // MARK: - Private Methods
    
    private func setupSessionService() {
        // Reinitialize with proper modelContext
        // sessionService is already initialized in init()
    }
    
    private func startSession() {
        Task {
            do {
                try await sessionService.startSession()
            } catch {
                errorMessage = "세션 시작에 실패했습니다: \(error.localizedDescription)"
                showingErrorAlert = true
            }
        }
    }
    
    private func togglePause() {
        Task {
            do {
                if sessionService.sessionState == .paused {
                    try await sessionService.resumeSession()
                } else {
                    sessionService.pauseSession()
                }
            } catch {
                errorMessage = "세션 제어에 실패했습니다: \(error.localizedDescription)"
                showingErrorAlert = true
            }
        }
    }
    
    private func stopSession() {
        Task {
            do {
                try sessionService.completeSession()
                navigateToSummary = true
            } catch {
                errorMessage = "세션 종료에 실패했습니다: \(error.localizedDescription)"
                showingErrorAlert = true
            }
        }
    }
    
    private func updateGraphData() {
        guard sessionService.sessionState == .running,
              let session = sessionService.currentSession else { return }
        
        graphDataService.addDataPoint(
            stepCount: coreMotionService.currentSteps,
            speed: coreMotionService.currentSpeed,
            stride: coreMotionService.currentStride,
            sessionStartTime: session.startTime
        )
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
}

#Preview {
    let coreMotionService = CoreMotionService()
    return MeasurementView(coreMotionService: coreMotionService)
        .modelContainer(DataContainer.preview)
}