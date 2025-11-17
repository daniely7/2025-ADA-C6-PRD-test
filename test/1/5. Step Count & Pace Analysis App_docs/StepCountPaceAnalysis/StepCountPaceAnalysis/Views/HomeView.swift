import SwiftUI

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var coreMotionService = CoreMotionService()
    @StateObject private var sessionService: SessionService
    @StateObject private var statisticsService = StatisticsService()
    
    @State private var showingSummary = false
    @State private var completedSession: WalkingSession?
    
    init() {
        let coreMotion = CoreMotionService()
        let session = SessionService(coreMotionService: coreMotion)
        
        self._coreMotionService = StateObject(wrappedValue: coreMotion)
        self._sessionService = StateObject(wrappedValue: session)
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // 상단 제목
                Text("걷기 분석")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top)
                
                // 3대 핵심 지표 표시
                metricsSection
                
                // 실시간 그래프
                graphSection
                
                // 제어 버튼
                controlButtons
                
                Spacer()
            }
            .padding()
            .onAppear {
                setupServices()
            }
        }
        .sheet(isPresented: $showingSummary) {
            if let session = completedSession {
                SummaryView(session: session) {
                    showingSummary = false
                    completedSession = nil
                }
            }
        }
    }
    
    // MARK: - Metrics Section
    private var metricsSection: some View {
        VStack(spacing: 16) {
            HStack(spacing: 20) {
                MetricCard(
                    title: "걸음수",
                    value: "\(coreMotionService.currentSteps)",
                    unit: "보"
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
            
            // 세션 진행 시간 표시
            if sessionService.sessionState == .running || sessionService.sessionState == .paused {
                Text("진행 시간: \(formattedDuration)")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal)
    }
    
    // MARK: - Graph Section
    private var graphSection: some View {
        VStack {
            Text("속도 변화")
                .font(.headline)
                .padding(.bottom, 8)
            
            RealTimeGraphView(dataPoints: sessionService.collectedDataPoints)
                .frame(height: 200)
                .background(Color(.systemGray6))
                .cornerRadius(12)
        }
        .padding(.horizontal)
    }
    
    // MARK: - Control Buttons
    private var controlButtons: some View {
        VStack(spacing: 16) {
            switch sessionService.sessionState {
            case .idle:
                Button(action: startSession) {
                    HStack {
                        Image(systemName: "play.fill")
                            .font(.title2)
                        Text("시작")
                            .font(.title2)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, minHeight: 60)
                    .background(Color.blue)
                    .cornerRadius(12)
                }
                .disabled(!coreMotionService.isAuthorized)
                
                if !coreMotionService.isAuthorized {
                    Text("Motion & Fitness 권한이 필요합니다")
                        .font(.caption)
                        .foregroundColor(.red)
                }
                
            case .running:
                HStack(spacing: 12) {
                    Button(action: pauseSession) {
                        HStack {
                            Image(systemName: "pause.fill")
                            Text("일시정지")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color.orange)
                        .cornerRadius(12)
                    }
                    
                    Button(action: stopSession) {
                        HStack {
                            Image(systemName: "stop.fill")
                            Text("종료")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color.red)
                        .cornerRadius(12)
                    }
                }
                
            case .paused:
                HStack(spacing: 12) {
                    Button(action: resumeSession) {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("재개")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color.green)
                        .cornerRadius(12)
                    }
                    
                    Button(action: stopSession) {
                        HStack {
                            Image(systemName: "stop.fill")
                            Text("종료")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color.red)
                        .cornerRadius(12)
                    }
                }
                
            case .completed:
                Button(action: resetSession) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("새 운동 시작")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(Color.blue)
                    .cornerRadius(12)
                }
            }
        }
        .padding(.horizontal)
    }
    
    // MARK: - Helper Methods
    private func setupServices() {
        sessionService.setModelContext(modelContext)
        statisticsService.setModelContext(modelContext)
        
        // 세션 완료 콜백 설정
        sessionService.onSessionCompleted = { [weak self] session in
            DispatchQueue.main.async {
                self?.completedSession = session
                self?.showingSummary = true
            }
        }
    }
    
    private func startSession() {
        sessionService.startSession()
    }
    
    private func pauseSession() {
        sessionService.pauseSession()
    }
    
    private func resumeSession() {
        sessionService.resumeSession()
    }
    
    private func stopSession() {
        sessionService.stopSession()
    }
    
    private func resetSession() {
        // 세션 상태를 초기화하여 새 운동 시작 가능하게 함
        sessionService.resetToNewSession()
    }
    
    private var formattedDuration: String {
        guard let session = sessionService.currentSession else { return "00:00" }
        return session.formattedDuration
    }
}

// MARK: - Metric Card Component
struct MetricCard: View {
    let title: String
    let value: String
    let unit: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
            
            Text(unit)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    HomeView()
        .modelContainer(DataContainer.preview)
}