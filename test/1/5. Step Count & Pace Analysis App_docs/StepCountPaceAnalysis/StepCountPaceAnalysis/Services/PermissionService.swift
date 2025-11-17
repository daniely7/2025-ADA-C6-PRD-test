import Foundation
import CoreMotion
import UIKit
import Combine

class PermissionService: ObservableObject {
    @Published var motionPermissionStatus: PermissionStatus = .notDetermined
    @Published var shouldShowPermissionAlert = false
    @Published var permissionDeniedCount = 0
    
    private var cancellables = Set<AnyCancellable>()
    private let motionManager = CMMotionActivityManager()
    
    enum PermissionStatus {
        case notDetermined
        case authorized
        case denied
        case restricted
        case unavailable
        
        var isAuthorized: Bool {
            return self == .authorized
        }
        
        var displayText: String {
            switch self {
            case .notDetermined:
                return "권한 확인 중"
            case .authorized:
                return "권한 허용됨"
            case .denied:
                return "권한 거부됨"
            case .restricted:
                return "권한 제한됨"
            case .unavailable:
                return "사용 불가"
            }
        }
        
        var description: String {
            switch self {
            case .notDetermined:
                return "아직 Motion & Fitness 권한을 확인하지 않았습니다."
            case .authorized:
                return "Motion & Fitness 데이터에 접근할 수 있습니다."
            case .denied:
                return "Motion & Fitness 권한이 거부되었습니다. 설정에서 권한을 허용해주세요."
            case .restricted:
                return "기기 설정으로 인해 Motion & Fitness를 사용할 수 없습니다."
            case .unavailable:
                return "이 기기에서는 Motion & Fitness 기능을 사용할 수 없습니다."
            }
        }
    }
    
    init() {
        checkInitialPermissionStatus()
        setupNotifications()
    }
    
    // MARK: - Permission Status Checking
    
    /// 초기 권한 상태 확인
    func checkInitialPermissionStatus() {
        switch CMMotionActivityManager.authorizationStatus() {
        case .authorized:
            motionPermissionStatus = .authorized
        case .denied:
            motionPermissionStatus = .denied
            permissionDeniedCount = UserDefaults.standard.integer(forKey: "PermissionDeniedCount")
        case .restricted:
            motionPermissionStatus = .restricted
        case .notDetermined:
            motionPermissionStatus = .notDetermined
        @unknown default:
            motionPermissionStatus = .notDetermined
        }
        
        // 센서 가용성 확인
        if !CMMotionActivityManager.isActivityAvailable() {
            motionPermissionStatus = .unavailable
        }
    }
    
    /// 권한 상태 실시간 모니터링
    func startMonitoringPermissionStatus() {
        // 주기적으로 권한 상태 확인 (앱이 활성 상태일 때)
        Timer.publish(every: 2.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updatePermissionStatus()
            }
            .store(in: &cancellables)
    }
    
    private func updatePermissionStatus() {
        let currentStatus = CMMotionActivityManager.authorizationStatus()
        let newStatus: PermissionStatus
        
        switch currentStatus {
        case .authorized:
            newStatus = .authorized
        case .denied:
            newStatus = .denied
        case .restricted:
            newStatus = .restricted
        case .notDetermined:
            newStatus = .notDetermined
        @unknown default:
            newStatus = .notDetermined
        }
        
        if !CMMotionActivityManager.isActivityAvailable() {
            motionPermissionStatus = .unavailable
        } else if motionPermissionStatus != newStatus {
            motionPermissionStatus = newStatus
            handlePermissionStatusChange(newStatus)
        }
    }
    
    // MARK: - Permission Request
    
    /// Motion & Fitness 권한 요청
    func requestMotionPermission() {
        guard motionPermissionStatus == .notDetermined else {
            if motionPermissionStatus == .denied {
                showSettingsAlert()
            }
            return
        }
        
        // CMPedometer를 사용하여 권한 요청 트리거
        let pedometer = CMPedometer()
        let now = Date()
        let oneSecondAgo = now.addingTimeInterval(-1)
        
        pedometer.queryPedometerData(from: oneSecondAgo, to: now) { [weak self] (_, error) in
            DispatchQueue.main.async {
                self?.handlePermissionResponse(error: error)
            }
        }
    }
    
    private func handlePermissionResponse(error: Error?) {
        if let error = error as? CMError {
            switch error.code {
            case .motionActivityNotAuthorized:
                motionPermissionStatus = .denied
                incrementDeniedCount()
                handlePermissionDenied()
            case .motionActivityNotAvailable:
                motionPermissionStatus = .unavailable
            default:
                // 다른 에러의 경우 권한이 허용된 것으로 간주
                motionPermissionStatus = .authorized
            }
        } else {
            // 에러가 없으면 권한이 허용된 것
            motionPermissionStatus = .authorized
        }
    }
    
    // MARK: - Permission Denied Handling
    
    private func incrementDeniedCount() {
        permissionDeniedCount += 1
        UserDefaults.standard.set(permissionDeniedCount, forKey: "PermissionDeniedCount")
    }
    
    private func handlePermissionDenied() {
        // 권한 거부 횟수에 따른 다른 접근 방식
        if permissionDeniedCount == 1 {
            // 첫 번째 거부: 권한의 중요성 설명
            showPermissionEducationAlert()
        } else if permissionDeniedCount >= 2 {
            // 두 번째 이후 거부: 바로 설정으로 안내
            showSettingsAlert()
        }
    }
    
    // MARK: - Settings Navigation
    
    /// 설정 앱으로 이동
    func openAppSettings() {
        guard let settingsURL = URL(string: UIApplication.openSettingsURLString) else {
            return
        }
        
        if UIApplication.shared.canOpenURL(settingsURL) {
            UIApplication.shared.open(settingsURL, options: [:]) { [weak self] success in
                if success {
                    self?.trackSettingsOpen()
                }
            }
        }
    }
    
    private func trackSettingsOpen() {
        UserDefaults.standard.set(Date(), forKey: "LastSettingsOpenTime")
    }
    
    // MARK: - Alert Management
    
    private func showPermissionEducationAlert() {
        shouldShowPermissionAlert = true
    }
    
    private func showSettingsAlert() {
        shouldShowPermissionAlert = true
    }
    
    /// 권한 알림 해제
    func dismissPermissionAlert() {
        shouldShowPermissionAlert = false
    }
    
    // MARK: - Permission Status Change Handling
    
    private func handlePermissionStatusChange(_ newStatus: PermissionStatus) {
        switch newStatus {
        case .authorized:
            handlePermissionGranted()
        case .denied:
            handlePermissionDenied()
        case .restricted:
            handlePermissionRestricted()
        case .unavailable:
            handleDeviceUnsupported()
        case .notDetermined:
            break
        }
    }
    
    private func handlePermissionGranted() {
        print("Motion & Fitness 권한이 허용되었습니다.")
        // 권한 허용 시 필요한 추가 작업 수행
        NotificationCenter.default.post(name: .motionPermissionGranted, object: nil)
    }
    
    private func handlePermissionRestricted() {
        print("Motion & Fitness 권한이 제한되었습니다.")
        // 제한된 권한에 대한 처리
    }
    
    private func handleDeviceUnsupported() {
        print("기기가 Motion & Fitness를 지원하지 않습니다.")
    }
    
    // MARK: - App Lifecycle Management
    
    private func setupNotifications() {
        // 앱이 포그라운드로 돌아올 때 권한 상태 재확인
        NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.checkInitialPermissionStatus()
        }
    }
    
    // MARK: - User Education
    
    /// 권한의 필요성 설명 메시지
    func getPermissionExplanationMessage() -> String {
        return """
        걷기 분석 앱이 정상적으로 작동하려면 Motion & Fitness 권한이 필요합니다.
        
        이 권한으로 다음 기능을 제공합니다:
        • 걸음수 실시간 측정
        • 속도 계산 및 표시
        • 보폭 분석
        • 운동 기록 저장
        
        개인정보는 기기 내에서만 처리되며, 외부로 전송되지 않습니다.
        """
    }
    
    /// 권한 거부 시 안내 메시지
    func getPermissionDeniedMessage() -> String {
        return """
        Motion & Fitness 권한이 거부되어 앱의 핵심 기능을 사용할 수 없습니다.
        
        권한을 허용하려면:
        1. '설정' 버튼을 눌러 설정 앱으로 이동
        2. 'Motion & Fitness' 항목을 찾아 활성화
        3. 앱으로 돌아와 다시 시도
        
        권한 없이는 걸음수, 속도, 보폭 측정이 불가능합니다.
        """
    }
    
    /// 기기 지원 불가 메시지
    func getUnsupportedDeviceMessage() -> String {
        return """
        죄송합니다. 현재 기기에서는 Motion & Fitness 기능을 사용할 수 없습니다.
        
        이 앱은 다음 기기에서 정상 작동합니다:
        • iPhone 5s 이후 모델
        • M7 모션 코프로세서 이상 탑재 기기
        
        기기가 지원 대상에 포함되는지 확인해주세요.
        """
    }
    
    // MARK: - Utility Methods
    
    /// 권한 요청이 필요한지 확인
    var shouldRequestPermission: Bool {
        return motionPermissionStatus == .notDetermined
    }
    
    /// 권한이 영구적으로 거부되었는지 확인
    var isPermanentlyDenied: Bool {
        return motionPermissionStatus == .denied && permissionDeniedCount >= 2
    }
    
    /// 권한 상태를 사용자 친화적 문자열로 반환
    var statusDisplayText: String {
        return motionPermissionStatus.displayText
    }
    
    /// 권한 상태 설명
    var statusDescription: String {
        return motionPermissionStatus.description
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let motionPermissionGranted = Notification.Name("motionPermissionGranted")
    static let motionPermissionDenied = Notification.Name("motionPermissionDenied")
    static let motionPermissionStatusChanged = Notification.Name("motionPermissionStatusChanged")
}