import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var motionManager = MotionManager()
    @State private var showingSummary = false
    @State private var completedSession: WalkingSession?
    @State private var showingResumeAlert = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("걷기 분석")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top, 40)
                
                Spacer()
                
                if motionManager.isTracking {
                    VStack(spacing: 30) {
                        MetricsView(motionManager: motionManager)
                        RealTimeGraphView(motionManager: motionManager)
                        
                        HStack(spacing: 20) {
                            Button(action: {
                                motionManager.pauseTracking()
                            }) {
                                Text(motionManager.isPaused ? "재개" : "일시정지")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 30)
                                    .padding(.vertical, 15)
                                    .background(motionManager.isPaused ? .green : .orange)
                                    .cornerRadius(25)
                            }
                            
                            Button(action: {
                                motionManager.stopTracking()
                                saveSessionAndShowSummary()
                            }) {
                                Text("종료")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 30)
                                    .padding(.vertical, 15)
                                    .background(.red)
                                    .cornerRadius(25)
                            }
                        }
                    }
                } else {
                    VStack(spacing: 30) {
                        Button(action: {
                            motionManager.startTracking()
                        }) {
                            Text("운동 시작")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 50)
                                .padding(.vertical, 20)
                                .background(.blue)
                                .cornerRadius(30)
                        }
                        
                        NavigationLink(destination: HistoryView()) {
                            Text("지난 기록 보기")
                                .font(.title2)
                                .foregroundColor(.blue)
                                .padding(.horizontal, 30)
                                .padding(.vertical, 15)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 25)
                                        .stroke(.blue, lineWidth: 2)
                                )
                        }
                    }
                }
                
                Spacer()
            }
            .padding()
        }
        .sheet(isPresented: $showingSummary) {
            if let session = completedSession {
                SessionSummaryView(session: session)
            }
        }
        .alert("오류", isPresented: .constant(motionManager.errorMessage != nil)) {
            Button("확인") {
                motionManager.errorMessage = nil
            }
        } message: {
            Text(motionManager.errorMessage ?? "")
        }
        .alert("운동 재개", isPresented: $showingResumeAlert) {
            Button("재개") {
                motionManager.pauseTracking() // This will resume since it's currently paused
            }
            Button("종료", role: .destructive) {
                motionManager.stopTracking()
                saveSessionAndShowSummary()
            }
        } message: {
            Text("백그라운드에서 돌아왔습니다. 운동을 계속하시겠습니까?")
        }
        .onAppear {
            NotificationCenter.default.addObserver(
                forName: UIApplication.willEnterForegroundNotification,
                object: nil,
                queue: .main
            ) { _ in
                if motionManager.isTracking && motionManager.isPaused {
                    showingResumeAlert = true
                }
            }
        }
    }
    
    private func saveSessionAndShowSummary() {
        let session = WalkingSession(context: viewContext)
        session.id = UUID()
        session.startTime = motionManager.sessionStartTime
        session.endTime = Date()
        session.totalSteps = Int32(motionManager.totalSteps)
        session.averageSpeed = motionManager.averageSpeed
        session.averageStrideLength = motionManager.averageStrideLength
        
        for dataPoint in motionManager.dataPoints {
            let coreDataPoint = WalkingDataPoint(context: viewContext)
            coreDataPoint.timestamp = dataPoint.timestamp
            coreDataPoint.stepCount = Int32(dataPoint.stepCount)
            coreDataPoint.speed = dataPoint.speed
            coreDataPoint.strideLength = dataPoint.strideLength
            coreDataPoint.session = session
        }
        
        do {
            try viewContext.save()
            completedSession = session
            showingSummary = true
        } catch {
            print("Error saving session: \(error)")
            motionManager.errorMessage = "데이터 저장에 실패했습니다. 다시 시도해주세요."
        }
    }
}