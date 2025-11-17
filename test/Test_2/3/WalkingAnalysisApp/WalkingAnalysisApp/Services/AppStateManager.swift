import Foundation
import Combine

class AppStateManager: ObservableObject {
    @Published var isAppActive = true
    @Published var shouldShowResumePrompt = false
    @Published var wasSessionActiveWhenBackgrounded = false
    
    private var sessionManagerRef: SessionManager?
    private var cancellables = Set<AnyCancellable>()
    
    func setSessionManager(_ sessionManager: SessionManager) {
        self.sessionManagerRef = sessionManager
        
        sessionManager.$currentSession
            .receive(on: DispatchQueue.main)
            .sink { [weak self] session in
                if session == nil {
                    self?.shouldShowResumePrompt = false
                    self?.wasSessionActiveWhenBackgrounded = false
                }
            }
            .store(in: &cancellables)
    }
    
    func appWillResignActive() {
        isAppActive = false
        
        guard let sessionManager = sessionManagerRef else { return }
        
        if let currentSession = sessionManager.currentSession, currentSession.isActive {
            wasSessionActiveWhenBackgrounded = true
            sessionManager.pauseSession()
        }
    }
    
    func appDidBecomeActive() {
        isAppActive = true
        
        if wasSessionActiveWhenBackgrounded {
            shouldShowResumePrompt = true
        }
    }
    
    func resumeSession() {
        guard let sessionManager = sessionManagerRef else { return }
        sessionManager.resumeSession()
        shouldShowResumePrompt = false
        wasSessionActiveWhenBackgrounded = false
    }
    
    func dismissResumePrompt() {
        shouldShowResumePrompt = false
        wasSessionActiveWhenBackgrounded = false
    }
}