import SwiftUI

struct HomeView: View {
    @StateObject private var coreMotionService = CoreMotionService()
    @StateObject private var validationService = ValidationService()
    @Environment(\.modelContext) private var modelContext
    
    @State private var showingPermissionAlert = false
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    @State private var isStartingSession = false
    
    // Navigation states
    @State private var navigateToMeasurement = false
    @State private var navigateToHistory = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color.blue.opacity(0.1), Color.cyan.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 50) {
                    Spacer()
                    
                    // App Title
                    VStack(spacing: 20) {
                        Image(systemName: "figure.walk")
                            .font(.system(size: 80))
                            .foregroundColor(.blue)
                        
                        Text("걷기 분석")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("실시간 걸음수·속도·보폭 측정")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    Spacer()
                    
                    // Start Button
                    Button(action: startMeasurement) {
                        HStack {
                            if isStartingSession {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: "play.fill")
                                    .font(.title2)
                            }
                            
                            Text(isStartingSession ? "시작 중..." : "측정 시작")
                                .font(.title2)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: 60)
                        .background(
                            RoundedRectangle(cornerRadius: 30)
                                .fill(isStartingSession ? Color.gray : Color.blue)
                        )
                        .scaleEffect(isStartingSession ? 0.95 : 1.0)
                    }
                    .disabled(isStartingSession)
                    .padding(.horizontal, 40)
                    
                    Spacer()
                    
                    // History Button
                    Button(action: { navigateToHistory = true }) {
                        HStack {
                            Image(systemName: "clock.arrow.circlepath")
                                .font(.title3)
                            Text("지난 기록 보기")
                                .font(.headline)
                        }
                        .foregroundColor(.blue)
                        .padding(.vertical, 16)
                        .padding(.horizontal, 24)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.blue, lineWidth: 2)
                        )
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .navigationDestination(isPresented: $navigateToMeasurement) {
                MeasurementView(coreMotionService: coreMotionService)
            }
            .navigationDestination(isPresented: $navigateToHistory) {
                HistoryView()
            }
        }
        .alert("권한 필요", isPresented: $showingPermissionAlert) {
            Button("설정으로 이동") {
                validationService.openSettings()
            }
            Button("취소", role: .cancel) { }
        } message: {
            Text("걸음 측정을 위해 Motion & Fitness 권한이 필요합니다. 설정에서 권한을 허용해주세요.")
        }
        .alert("오류", isPresented: $showingErrorAlert) {
            Button("확인", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
        .onAppear {
            validationService.checkPermissionStatus()
            validationService.checkDeviceCapability()
        }
    }
    
    // MARK: - Actions
    
    private func startMeasurement() {
        Task {
            await handleStartMeasurement()
        }
    }
    
    @MainActor
    private func handleStartMeasurement() async {
        // Check if measurement can start
        let (canStart, reason) = validationService.canStartMeasurement()
        
        if !canStart {
            if validationService.shouldShowPermissionAlert() {
                showingPermissionAlert = true
            } else {
                errorMessage = reason ?? "측정을 시작할 수 없습니다."
                showingErrorAlert = true
            }
            return
        }
        
        isStartingSession = true
        
        do {
            // Request permission if needed
            if validationService.permissionStatus.needsRequest {
                let granted = await validationService.requestPermission()
                if !granted {
                    showingPermissionAlert = true
                    isStartingSession = false
                    return
                }
            }
            
            // Start CoreMotion measurement
            try await coreMotionService.startMeasurement()
            
            // Navigate to measurement view
            navigateToMeasurement = true
            
        } catch {
            errorMessage = validationService.generateErrorMessage(for: error)
            showingErrorAlert = true
        }
        
        isStartingSession = false
    }
}

#Preview {
    HomeView()
        .modelContainer(DataContainer.preview)
}