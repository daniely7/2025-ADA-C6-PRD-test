import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var appStateManager: AppStateManager
    @StateObject private var motionManager = MotionManager()
    @StateObject private var sessionManager: SessionManager
    @State private var showingMeasurement = false
    @State private var showingHistory = false
    @State private var showingPermissionAlert = false
    
    init() {
        let motionManager = MotionManager()
        _sessionManager = StateObject(wrappedValue: SessionManager(motionManager: motionManager))
        _motionManager = StateObject(wrappedValue: motionManager)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 40) {
                VStack(spacing: 20) {
                    Image(systemName: "figure.walk")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text("걷기 분석")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("실시간으로 걸음수, 속도, 보폭을\n그래프로 확인하세요")
                        .font(.headline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                
                Spacer()
                
                VStack(spacing: 20) {
                    Button("운동 시작") {
                        startMeasurement()
                    }
                    .buttonStyle(StartButtonStyle())
                    
                    Button("지난 기록 보기") {
                        showingHistory = true
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
            }
            .padding()
            .onAppear {
                sessionManager.setModelContext(modelContext)
                appStateManager.setSessionManager(sessionManager)
            }
            .alert("Motion & Fitness 권한 필요", isPresented: $showingPermissionAlert) {
                Button("설정으로 이동") {
                    openSettings()
                }
                Button("취소", role: .cancel) { }
            } message: {
                Text("Motion & Fitness 권한이 필요합니다. 설정에서 권한을 허용해주세요.")
            }
            .sheet(isPresented: $showingMeasurement) {
                NavigationView {
                    MeasurementView(motionManager: motionManager, sessionManager: sessionManager)
                }
            }
            .sheet(isPresented: $showingHistory) {
                NavigationView {
                    HistoryView(sessionManager: sessionManager)
                }
            }
            .alert("세션 재개", isPresented: $appStateManager.shouldShowResumePrompt) {
                Button("재개") {
                    appStateManager.resumeSession()
                    showingMeasurement = true
                }
                Button("종료") {
                    sessionManager.endSession()
                    appStateManager.dismissResumePrompt()
                }
            } message: {
                Text("백그라운드에서 일시정지된 세션이 있습니다. 운동을 계속하시겠습니까?")
            }
        }
    }
    
    private func startMeasurement() {
        if let errorMessage = motionManager.errorMessage, !errorMessage.isEmpty {
            showingPermissionAlert = true
        } else {
            sessionManager.startNewSession()
            showingMeasurement = true
        }
    }
    
    private func openSettings() {
        if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsUrl)
        }
    }
}

struct StartButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 24, weight: .bold))
            .foregroundColor(.white)
            .frame(width: 200, height: 60)
            .background(Color.blue)
            .cornerRadius(30)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: WalkingSession.self, inMemory: true)
}