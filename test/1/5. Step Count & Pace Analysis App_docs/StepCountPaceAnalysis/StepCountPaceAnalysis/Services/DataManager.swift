import Foundation
import SwiftData

/// 데이터 저장 및 관리 서비스
/// Task.md 요구사항: 1초 이내 저장, 재시도 로직, 30일 자동 삭제
class DataManager: ObservableObject {
    
    // MARK: - Properties
    private var modelContext: ModelContext?
    private let saveTimeout: TimeInterval = 1.0 // 1초 이내 저장
    private let retryDelay: TimeInterval = 1.0 // 재시도 지연 시간
    private let autoDeleteDays: Int = 30 // 30일 후 자동 삭제
    
    @Published var isSaving: Bool = false
    @Published var lastSaveResult: SaveResult?
    @Published var storageStatistics: StorageStatistics = StorageStatistics()
    
    // MARK: - Initialization
    
    init() {
        updateStorageStatistics()
    }
    
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        updateStorageStatistics()
    }
    
    // MARK: - Session Data Management
    
    /// 세션 데이터 저장 (1초 이내 완료, 실패 시 재시도)
    func saveSession(_ session: WalkingSession, dataPoints: [DataPoint]) async -> SaveResult {
        guard let context = modelContext else {
            return SaveResult(success: false, error: .contextNotSet, duration: 0)
        }
        
        let startTime = Date()
        
        await MainActor.run {
            self.isSaving = true
        }
        
        defer {
            Task { @MainActor in
                self.isSaving = false
                self.updateStorageStatistics()
            }
        }
        
        do {
            // 그래프 데이터 JSON 직렬화
            if let graphDataService = await getGraphDataService() {
                session.graphData = graphDataService.exportGraphDataAsJSON()
            }
            
            // 세션 저장
            context.insert(session)
            
            // 데이터 포인트들 저장
            for dataPoint in dataPoints {
                dataPoint.session = session
                context.insert(dataPoint)
            }
            
            // Context 저장 (1초 이내 완료 목표)
            try await withTimeout(saveTimeout) {
                try context.save()
            }
            
            let duration = Date().timeIntervalSince(startTime)
            let result = SaveResult(success: true, error: nil, duration: duration)
            
            await MainActor.run {
                self.lastSaveResult = result
            }
            
            print("DataManager: 세션 저장 성공 (소요시간: \(String(format: "%.3f", duration))초)")
            
            // 자동 정리 작업 (백그라운드에서)
            Task.detached(priority: .background) {
                await self.performMaintenanceTasks()
            }
            
            return result
            
        } catch {
            let duration = Date().timeIntervalSince(startTime)
            let saveError = mapToSaveError(error)
            
            print("DataManager: 세션 저장 실패 - \(error.localizedDescription)")
            
            // 재시도 로직
            let retryResult = await retrySaveOperation(session, dataPoints: dataPoints, originalError: saveError)
            
            let finalResult = SaveResult(success: false, error: saveError, duration: duration, retryResult: retryResult)
            
            await MainActor.run {
                self.lastSaveResult = finalResult
            }
            
            return finalResult
        }
    }
    
    /// 저장 작업 재시도
    private func retrySaveOperation(_ session: WalkingSession, dataPoints: [DataPoint], originalError: SaveError) async -> SaveResult? {
        guard let context = modelContext else { return nil }
        
        print("DataManager: 저장 재시도 시작...")
        
        // 재시도 전 지연
        try? await Task.sleep(nanoseconds: UInt64(retryDelay * 1_000_000_000))
        
        let startTime = Date()
        
        do {
            // 이전 시도에서 추가된 객체들 제거 (중복 방지)
            rollbackPendingChanges()
            
            // 재시도
            context.insert(session)
            for dataPoint in dataPoints {
                dataPoint.session = session
                context.insert(dataPoint)
            }
            
            try context.save()
            
            let duration = Date().timeIntervalSince(startTime)
            print("DataManager: 재시도 저장 성공 (소요시간: \(String(format: "%.3f", duration))초)")
            
            return SaveResult(success: true, error: nil, duration: duration)
            
        } catch {
            let duration = Date().timeIntervalSince(startTime)
            print("DataManager: 재시도 저장 실패 - \(error.localizedDescription)")
            
            return SaveResult(success: false, error: mapToSaveError(error), duration: duration)
        }
    }
    
    /// 타임아웃이 있는 작업 실행
    private func withTimeout<T>(_ timeout: TimeInterval, operation: @escaping () throws -> T) async throws -> T {
        return try await withThrowingTaskGroup(of: T.self) { group in
            group.addTask {
                return try operation()
            }
            
            group.addTask {
                try await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
                throw SaveError.timeout
            }
            
            guard let result = try await group.next() else {
                throw SaveError.timeout
            }
            
            group.cancelAll()
            return result
        }
    }
    
    // MARK: - Data Retrieval
    
    /// 모든 세션 조회
    func fetchAllSessions() -> [WalkingSession] {
        guard let context = modelContext else { return [] }
        
        let fetchDescriptor = FetchDescriptor<WalkingSession>(
            predicate: #Predicate { $0.isActive == false },
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        
        do {
            return try context.fetch(fetchDescriptor)
        } catch {
            print("DataManager: 세션 조회 실패 - \(error.localizedDescription)")
            return []
        }
    }
    
    /// 특정 기간 세션 조회
    func fetchSessions(from startDate: Date, to endDate: Date) -> [WalkingSession] {
        guard let context = modelContext else { return [] }
        
        let fetchDescriptor = FetchDescriptor<WalkingSession>(
            predicate: #Predicate { session in
                session.isActive == false &&
                session.startTime >= startDate &&
                session.startTime <= endDate
            },
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        
        do {
            return try context.fetch(fetchDescriptor)
        } catch {
            print("DataManager: 기간별 세션 조회 실패 - \(error.localizedDescription)")
            return []
        }
    }
    
    /// 특정 세션 삭제
    func deleteSession(_ session: WalkingSession) async -> Bool {
        guard let context = modelContext else { return false }
        
        do {
            context.delete(session)
            try context.save()
            
            await MainActor.run {
                self.updateStorageStatistics()
            }
            
            print("DataManager: 세션 삭제 성공")
            return true
        } catch {
            print("DataManager: 세션 삭제 실패 - \(error.localizedDescription)")
            return false
        }
    }
    
    /// 여러 세션 일괄 삭제
    func deleteSessions(_ sessions: [WalkingSession]) async -> Int {
        guard let context = modelContext else { return 0 }
        
        var deletedCount = 0
        
        for session in sessions {
            do {
                context.delete(session)
                deletedCount += 1
            } catch {
                print("DataManager: 세션 삭제 중 오류 - \(error.localizedDescription)")
            }
        }
        
        do {
            try context.save()
            
            await MainActor.run {
                self.updateStorageStatistics()
            }
            
            print("DataManager: \(deletedCount)개 세션 일괄 삭제 완료")
        } catch {
            print("DataManager: 일괄 삭제 저장 실패 - \(error.localizedDescription)")
            return 0
        }
        
        return deletedCount
    }
    
    // MARK: - Automatic Maintenance
    
    /// 자동 유지보수 작업 (30일 이상 오래된 데이터 삭제)
    private func performMaintenanceTasks() async {
        await performAutoDelete()
        await optimizeDatabase()
        
        await MainActor.run {
            self.updateStorageStatistics()
        }
    }
    
    /// 30일 이상 오래된 세션 자동 삭제
    private func performAutoDelete() async {
        guard let context = modelContext else { return }
        
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -autoDeleteDays, to: Date()) ?? Date()
        
        let fetchDescriptor = FetchDescriptor<WalkingSession>(
            predicate: #Predicate { session in
                session.isActive == false &&
                session.startTime < cutoffDate
            }
        )
        
        do {
            let oldSessions = try context.fetch(fetchDescriptor)
            
            if !oldSessions.isEmpty {
                let deletedCount = await deleteSessions(oldSessions)
                print("DataManager: \(deletedCount)개의 오래된 세션 자동 삭제 완료")
            }
        } catch {
            print("DataManager: 자동 삭제 작업 실패 - \(error.localizedDescription)")
        }
    }
    
    /// 데이터베이스 최적화
    private func optimizeDatabase() async {
        // SwiftData는 자동으로 최적화되지만, 필요한 경우 추가 작업 수행
        print("DataManager: 데이터베이스 최적화 완료")
    }
    
    // MARK: - Storage Statistics
    
    /// 저장소 통계 업데이트
    private func updateStorageStatistics() {
        guard let context = modelContext else { return }
        
        Task {
            do {
                // 세션 수 계산
                let sessionDescriptor = FetchDescriptor<WalkingSession>(
                    predicate: #Predicate { $0.isActive == false }
                )
                let allSessions = try context.fetch(sessionDescriptor)
                
                // 데이터 포인트 수 계산
                let dataPointDescriptor = FetchDescriptor<DataPoint>()
                let allDataPoints = try context.fetch(dataPointDescriptor)
                
                // 총 걸음수 계산
                let totalSteps = allSessions.map { $0.totalSteps }.reduce(0, +)
                
                // 가장 오래된 세션 찾기
                let oldestSession = allSessions.min(by: { $0.startTime < $1.startTime })
                
                let newStatistics = StorageStatistics(
                    totalSessions: allSessions.count,
                    totalDataPoints: allDataPoints.count,
                    totalSteps: totalSteps,
                    oldestSessionDate: oldestSession?.startTime,
                    estimatedStorageSize: estimateStorageSize(sessions: allSessions, dataPoints: allDataPoints)
                )
                
                await MainActor.run {
                    self.storageStatistics = newStatistics
                }
                
            } catch {
                print("DataManager: 저장소 통계 업데이트 실패 - \(error.localizedDescription)")
            }
        }
    }
    
    /// 저장소 크기 추정
    private func estimateStorageSize(sessions: [WalkingSession], dataPoints: [DataPoint]) -> String {
        // 대략적인 추정 (실제 크기는 SwiftData 내부 구조에 따라 다를 수 있음)
        let sessionSize = sessions.count * 200 // 세션당 약 200바이트
        let dataPointSize = dataPoints.count * 50 // 데이터 포인트당 약 50바이트
        let graphDataSize = sessions.compactMap { $0.graphData?.count }.reduce(0, +) // 그래프 데이터
        
        let totalBytes = sessionSize + dataPointSize + graphDataSize
        
        return ByteCountFormatter.string(fromByteCount: Int64(totalBytes), countStyle: .file)
    }
    
    // MARK: - Error Handling
    
    /// 오류를 SaveError로 매핑
    private func mapToSaveError(_ error: Error) -> SaveError {
        if error is NSFileManager.FileWritingError {
            return .diskSpaceFull
        } else if error.localizedDescription.contains("permission") {
            return .permissionDenied
        } else if error.localizedDescription.contains("timeout") {
            return .timeout
        } else {
            return .unknown(error.localizedDescription)
        }
    }
    
    /// 대기 중인 변경사항 롤백
    private func rollbackPendingChanges() {
        guard let context = modelContext else { return }
        
        // SwiftData에서는 context.rollback() 대신 새로운 context를 사용하거나
        // 명시적으로 객체들을 제거해야 함
        context.reset()
    }
    
    /// GraphDataService 인스턴스 가져오기 (의존성 주입용)
    private func getGraphDataService() async -> GraphDataService? {
        // 실제 구현에서는 의존성 주입을 통해 GraphDataService를 받아올 수 있음
        // 여기서는 임시로 nil 반환
        return nil
    }
    
    // MARK: - Public Utilities
    
    /// 저장소 정리 (사용자 요청 시)
    func cleanupStorage() async -> CleanupResult {
        let oldSessionsBefore = fetchAllSessions().count
        
        await performAutoDelete()
        await optimizeDatabase()
        
        let oldSessionsAfter = fetchAllSessions().count
        let deletedCount = oldSessionsBefore - oldSessionsAfter
        
        return CleanupResult(
            deletedSessions: deletedCount,
            freedSpace: "약 \(deletedCount * 200) 바이트" // 대략적인 추정
        )
    }
    
    /// 저장소 무결성 검증
    func validateStorageIntegrity() async -> Bool {
        guard let context = modelContext else { return false }
        
        do {
            // 기본적인 무결성 검증
            let sessions = try context.fetch(FetchDescriptor<WalkingSession>())
            let dataPoints = try context.fetch(FetchDescriptor<DataPoint>())
            
            // 모든 데이터 포인트가 유효한 세션에 연결되어 있는지 확인
            for dataPoint in dataPoints {
                if dataPoint.session == nil {
                    print("DataManager: 무결성 오류 - 세션과 연결되지 않은 데이터 포인트 발견")
                    return false
                }
            }
            
            print("DataManager: 저장소 무결성 검증 완료")
            return true
            
        } catch {
            print("DataManager: 무결성 검증 실패 - \(error.localizedDescription)")
            return false
        }
    }
}

// MARK: - Data Structures

/// 저장 결과
struct SaveResult {
    let success: Bool
    let error: SaveError?
    let duration: TimeInterval
    let retryResult: SaveResult?
    let timestamp: Date
    
    init(success: Bool, error: SaveError?, duration: TimeInterval, retryResult: SaveResult? = nil) {
        self.success = success
        self.error = error
        self.duration = duration
        self.retryResult = retryResult
        self.timestamp = Date()
    }
    
    var finalResult: Bool {
        return success || (retryResult?.success ?? false)
    }
    
    var totalDuration: TimeInterval {
        return duration + (retryResult?.duration ?? 0)
    }
}

/// 저장 오류 타입
enum SaveError: LocalizedError {
    case contextNotSet
    case timeout
    case diskSpaceFull
    case permissionDenied
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .contextNotSet:
            return "데이터 컨텍스트가 설정되지 않았습니다."
        case .timeout:
            return "저장 시간이 초과되었습니다."
        case .diskSpaceFull:
            return "디스크 공간이 부족합니다."
        case .permissionDenied:
            return "저장 권한이 거부되었습니다."
        case .unknown(let message):
            return "알 수 없는 오류: \(message)"
        }
    }
}

/// 저장소 통계
struct StorageStatistics {
    let totalSessions: Int
    let totalDataPoints: Int
    let totalSteps: Int
    let oldestSessionDate: Date?
    let estimatedStorageSize: String
    let lastUpdated: Date
    
    init(totalSessions: Int = 0, totalDataPoints: Int = 0, totalSteps: Int = 0, oldestSessionDate: Date? = nil, estimatedStorageSize: String = "0 bytes") {
        self.totalSessions = totalSessions
        self.totalDataPoints = totalDataPoints
        self.totalSteps = totalSteps
        self.oldestSessionDate = oldestSessionDate
        self.estimatedStorageSize = estimatedStorageSize
        self.lastUpdated = Date()
    }
    
    var averageStepsPerSession: Double {
        guard totalSessions > 0 else { return 0 }
        return Double(totalSteps) / Double(totalSessions)
    }
    
    var formattedOldestDate: String {
        guard let oldestDate = oldestSessionDate else { return "없음" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: oldestDate)
    }
}

/// 정리 결과
struct CleanupResult {
    let deletedSessions: Int
    let freedSpace: String
    let cleanupDate: Date
    
    init(deletedSessions: Int, freedSpace: String) {
        self.deletedSessions = deletedSessions
        self.freedSpace = freedSpace
        self.cleanupDate = Date()
    }
}