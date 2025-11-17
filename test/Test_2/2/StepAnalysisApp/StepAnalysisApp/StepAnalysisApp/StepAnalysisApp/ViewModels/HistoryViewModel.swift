import Foundation
import Combine

@MainActor
class HistoryViewModel: ObservableObject {
    @Published var sessions: [WalkingSession] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let sessionRepository: WalkingSessionRepository
    private let graphDataService = GraphDataService()
    
    init(sessionRepository: WalkingSessionRepository = WalkingSessionRepository()) {
        self.sessionRepository = sessionRepository
        loadSessions()
    }
    
    func loadSessions() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let fetchedSessions = sessionRepository.fetchRecentSessions(limit: 50)
                    .filter { !$0.isActive }
                
                await MainActor.run {
                    self.sessions = fetchedSessions
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "세션을 불러오는 중 오류가 발생했습니다."
                    self.isLoading = false
                }
            }
        }
    }
    
    func deleteSession(_ session: WalkingSession) {
        sessionRepository.deleteSession(session)
        loadSessions()
    }
    
    func deleteOldSessions() {
        sessionRepository.deleteOldSessions(olderThan: 30)
        loadSessions()
    }
    
    func refreshSessions() {
        loadSessions()
    }
    
    var hasSessions: Bool {
        return !sessions.isEmpty
    }
    
    var totalSessions: Int {
        return sessions.count
    }
    
    var totalStepsAllTime: Int {
        return sessions.reduce(0) { $0 + Int($1.totalSteps) }
    }
    
    var averageSessionDuration: TimeInterval {
        guard !sessions.isEmpty else { return 0 }
        let totalDuration = sessions.reduce(0) { $0 + $1.duration }
        return totalDuration / Double(sessions.count)
    }
    
    var formattedTotalSteps: String {
        return ValidationHelper.formatStepCount(Int32(totalStepsAllTime))
    }
    
    var formattedAverageSessionDuration: String {
        return DateHelper.formatDuration(averageSessionDuration)
    }
}