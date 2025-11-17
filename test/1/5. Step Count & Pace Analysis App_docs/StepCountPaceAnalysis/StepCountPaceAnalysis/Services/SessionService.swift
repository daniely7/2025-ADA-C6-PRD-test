import Foundation
import SwiftData
import Combine

class SessionService: ObservableObject {
    private let coreMotionService: CoreMotionService
    private var cancellables = Set<AnyCancellable>()
    private var dataCollectionTimer: Timer?
    private var modelContext: ModelContext?
    
    @Published var currentSession: WalkingSession?
    @Published var sessionState: SessionState = .idle
    @Published var collectedDataPoints: [DataPoint] = []
    
    var onSessionCompleted: ((WalkingSession) -> Void)?
    
    enum SessionState {
        case idle
        case running
        case paused
        case completed
    }
    
    init(coreMotionService: CoreMotionService) {
        self.coreMotionService = coreMotionService
        setupObservers()
    }
    
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }
    
    private func setupObservers() {
        // 백그라운드/포그라운드 상태 변화 감지
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appWillResignActive),
            name: UIApplication.willResignActiveNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }
    
    // MARK: - Session Control
    func startSession() {
        guard sessionState == .idle else { return }
        guard coreMotionService.isAuthorized else {
            print("Motion & Fitness 권한이 필요합니다.")
            return
        }
        
        // 새 세션 생성
        currentSession = WalkingSession()
        collectedDataPoints.removeAll()
        sessionState = .running
        
        // CoreMotion 센서 시작
        coreMotionService.startMonitoring()
        
        // 데이터 수집 타이머 시작 (0.5초마다)
        startDataCollection()
        
        print("세션 시작: \(currentSession?.startTime ?? Date())")
    }
    
    func pauseSession() {
        guard sessionState == .running else { return }
        
        sessionState = .paused
        currentSession?.isPaused = true
        
        // CoreMotion 센서 일시정지
        coreMotionService.pauseMonitoring()
        
        // 데이터 수집 중단
        stopDataCollection()
        
        print("세션 일시정지")
    }
    
    func resumeSession() {
        guard sessionState == .paused else { return }
        guard coreMotionService.isAuthorized else { return }
        
        sessionState = .running
        currentSession?.isPaused = false
        
        // CoreMotion 센서 재개
        coreMotionService.resumeMonitoring()
        
        // 데이터 수집 재개
        startDataCollection()
        
        print("세션 재개")
    }
    
    func stopSession() {
        guard sessionState == .running || sessionState == .paused else { return }
        
        sessionState = .completed
        
        // CoreMotion 센서 중단
        coreMotionService.stopMonitoring()
        
        // 데이터 수집 중단
        stopDataCollection()
        
        // 세션 완료 처리
        if let session = currentSession {
            finishSession(session)
        }
        
        print("세션 종료")
    }
    
    // MARK: - Data Collection
    private func startDataCollection() {
        dataCollectionTimer?.invalidate()
        
        dataCollectionTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.collectDataPoint()
        }
    }
    
    private func stopDataCollection() {
        dataCollectionTimer?.invalidate()
        dataCollectionTimer = nil
    }
    
    private func collectDataPoint() {
        guard sessionState == .running,
              let dataPoint = coreMotionService.getCurrentDataPoint() else { return }
        
        // 데이터 포인트를 현재 세션에 연결
        if let session = currentSession {
            dataPoint.session = session
        }
        
        // 수집된 데이터 포인트에 추가
        collectedDataPoints.append(dataPoint)
        
        // 실시간 통계 업데이트
        updateRealTimeStatistics()
    }
    
    private func updateRealTimeStatistics() {
        guard let session = currentSession, !collectedDataPoints.isEmpty else { return }
        
        // 현재까지의 통계 업데이트
        session.totalSteps = collectedDataPoints.last?.stepCount ?? 0
        
        // 평균 속도 계산
        let speeds = collectedDataPoints.map { $0.speed }
        session.averageSpeed = speeds.reduce(0, +) / Double(speeds.count)
        
        // 평균 보폭 계산
        let strides = collectedDataPoints.map { $0.stride }
        session.averageStrideLength = strides.reduce(0, +) / Double(strides.count)
    }
    
    // MARK: - Session Completion
    private func finishSession(_ session: WalkingSession) {
        session.endTime = Date()
        session.isActive = false
        
        // 최종 통계 계산
        session.finishSession(with: collectedDataPoints)
        
        // SwiftData에 저장
        saveSession(session)
        
        // 완료 콜백 호출
        onSessionCompleted?(session)
        
        // 세션 상태 리셋 (UI에서 요약 화면 표시 후)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.resetSessionState()
        }
    }
    
    private func saveSession(_ session: WalkingSession) {
        guard let context = modelContext else {
            print("ModelContext가 설정되지 않았습니다.")
            return
        }
        
        do {
            // 세션 저장
            context.insert(session)
            
            // 데이터 포인트들 저장
            for dataPoint in collectedDataPoints {
                context.insert(dataPoint)
            }
            
            try context.save()
            print("세션이 성공적으로 저장되었습니다.")
            
        } catch {
            print("세션 저장 실패: \(error.localizedDescription)")
            
            // 저장 실패 시 재시도
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.retrySaveSession(session)
            }
        }
    }
    
    private func retrySaveSession(_ session: WalkingSession) {
        guard let context = modelContext else { return }
        
        do {
            try context.save()
            print("세션 재저장 성공")
        } catch {
            print("세션 재저장 실패: \(error.localizedDescription)")
            // 사용자에게 에러 알림 (추후 UI에서 처리)
        }
    }
    
    func resetToNewSession() {
        resetSessionState()
    }
    
    private func resetSessionState() {
        currentSession = nil
        collectedDataPoints.removeAll()
        sessionState = .idle
    }
    
    // MARK: - Background Handling
    @objc private func appWillResignActive() {
        if sessionState == .running {
            pauseSession()
            print("앱이 백그라운드로 전환되어 세션을 자동 일시정지했습니다.")
        }
    }
    
    @objc private func appDidBecomeActive() {
        if sessionState == .paused, let session = currentSession, session.isPaused {
            // 사용자에게 재개할지 물어보는 로직은 UI에서 처리
            print("앱이 포그라운드로 복귀했습니다. 세션을 재개하시겠습니까?")
        }
    }
    
    // MARK: - Session Recovery
    func recoverActiveSession() {
        guard let context = modelContext else { return }
        
        // 활성 세션이 있는지 확인
        let fetchDescriptor = FetchDescriptor<WalkingSession>(
            predicate: #Predicate { $0.isActive == true },
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        
        do {
            let activeSessions = try context.fetch(fetchDescriptor)
            
            if let activeSession = activeSessions.first {
                // 활성 세션 복구
                currentSession = activeSession
                sessionState = activeSession.isPaused ? .paused : .running
                
                // 기존 데이터 포인트 로드
                collectedDataPoints = activeSession.dataPoints
                
                print("활성 세션을 복구했습니다: \(activeSession.startTime)")
                
                // 세션이 실행 중이었다면 자동 일시정지 상태로 전환
                if sessionState == .running {
                    pauseSession()
                }
            }
        } catch {
            print("활성 세션 복구 실패: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Session Statistics
    func getCurrentSessionStatistics() -> (steps: Int, speed: Double, stride: Double, duration: String) {
        guard let session = currentSession else {
            return (steps: 0, speed: 0.0, stride: 0.0, duration: "00:00")
        }
        
        return (
            steps: session.totalSteps,
            speed: session.averageSpeed,
            stride: session.averageStrideLength,
            duration: session.formattedDuration
        )
    }
    
    // MARK: - Error Handling
    func handleSessionError(_ error: Error) {
        print("세션 오류: \(error.localizedDescription)")
        
        // 세션 상태에 따른 오류 처리
        switch sessionState {
        case .running, .paused:
            // 진행 중인 세션이 있으면 안전하게 일시정지
            pauseSession()
        default:
            break
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
        stopDataCollection()
    }
}