//
//  DataManager.swift
//  StepAnalysisApp
//
//  Created by AI on 2025-11-16.
//

import Foundation
import CoreData
import Combine

class DataManager: ObservableObject {
    
    // MARK: - Published Properties
    @Published var isSaving: Bool = false
    @Published var lastSaveError: Error?
    
    // MARK: - Private Properties
    private let persistentContainer: NSPersistentContainer
    private var backgroundContext: NSManagedObjectContext
    
    // Auto-save configuration
    private let autoSaveInterval: TimeInterval = 30.0 // 30초마다 자동 저장
    private var autoSaveTimer: Timer?
    
    // MARK: - Initialization
    init(persistentContainer: NSPersistentContainer) {
        self.persistentContainer = persistentContainer
        self.backgroundContext = persistentContainer.newBackgroundContext()
        
        setupBackgroundContext()
        setupAutoSave()
        setupNotificationObserver()
    }
    
    convenience init() {
        // 기본 Persistent Container 사용
        self.init(persistentContainer: PersistenceController.shared.container)
    }
    
    // MARK: - Context Management
    var viewContext: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    func newBackgroundContext() -> NSManagedObjectContext {
        return persistentContainer.newBackgroundContext()
    }
    
    // MARK: - Save Operations
    func save() {
        save(context: viewContext)
    }
    
    func save(context: NSManagedObjectContext) {
        guard context.hasChanges else { return }
        
        DispatchQueue.main.async {
            self.isSaving = true
        }
        
        context.perform { [weak self] in
            do {
                try context.save()
                
                DispatchQueue.main.async {
                    self?.isSaving = false
                    self?.lastSaveError = nil
                }
                
                print("데이터 저장 성공")
                
            } catch {
                DispatchQueue.main.async {
                    self?.isSaving = false
                    self?.lastSaveError = error
                    self?.handleSaveError(error)
                }
                
                print("데이터 저장 실패: \(error)")
            }
        }
    }
    
    func saveInBackground() {
        save(context: backgroundContext)
    }
    
    // MARK: - Auto Save
    private func setupAutoSave() {
        autoSaveTimer = Timer.scheduledTimer(withTimeInterval: autoSaveInterval, repeats: true) { [weak self] _ in
            self?.autoSave()
        }
    }
    
    private func autoSave() {
        guard viewContext.hasChanges else { return }
        
        print("자동 저장 실행")
        save()
    }
    
    func enableAutoSave() {
        guard autoSaveTimer == nil else { return }
        setupAutoSave()
    }
    
    func disableAutoSave() {
        autoSaveTimer?.invalidate()
        autoSaveTimer = nil
    }
    
    // MARK: - Error Handling
    private func handleSaveError(_ error: Error) {
        // 에러 종류에 따른 처리
        if let nsError = error as NSError? {
            switch nsError.code {
            case NSValidationMissingMandatoryPropertyError:
                print("필수 속성이 누락되었습니다.")
            case NSValidationDateTooLateError, NSValidationDateTooSoonError:
                print("날짜 값이 올바르지 않습니다.")
            case NSManagedObjectValidationError:
                print("데이터 유효성 검사 실패")
            default:
                print("알 수 없는 저장 오류: \(error.localizedDescription)")
            }
        }
        
        // 사용자 알림
        NotificationCenter.default.post(
            name: NSNotification.Name("DataSaveError"),
            object: nil,
            userInfo: ["error": error]
        )
        
        // 재시도 로직
        scheduleRetry()
    }
    
    private func scheduleRetry() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) { [weak self] in
            self?.retryFailedSave()
        }
    }
    
    private func retryFailedSave() {
        guard viewContext.hasChanges else { return }
        
        print("저장 재시도 중...")
        save()
    }
    
    // MARK: - Data Cleanup
    func deleteOldData(olderThan days: Int = 30) {
        let context = newBackgroundContext()
        
        context.perform { [weak self] in
            let calendar = Calendar.current
            let cutoffDate = calendar.date(byAdding: .day, value: -days, to: Date()) ?? Date()
            
            // 오래된 세션 삭제
            let sessionRequest: NSFetchRequest<WalkingSession> = WalkingSession.fetchRequest()
            sessionRequest.predicate = NSPredicate(format: "startTime < %@", cutoffDate as NSDate)
            
            do {
                let oldSessions = try context.fetch(sessionRequest)
                
                for session in oldSessions {
                    context.delete(session)
                }
                
                if !oldSessions.isEmpty {
                    try context.save()
                    print("\(oldSessions.count)개의 오래된 세션이 삭제되었습니다.")
                    
                    // 메인 컨텍스트에 알림
                    DispatchQueue.main.async {
                        NotificationCenter.default.post(name: NSNotification.Name("DataCleanupCompleted"), object: nil)
                    }
                }
                
            } catch {
                print("오래된 데이터 삭제 실패: \(error)")
            }
        }
    }
    
    func getStorageSize() -> String {
        let storeURL = persistentContainer.persistentStoreDescriptions.first?.url
        
        guard let url = storeURL,
              let attributes = try? FileManager.default.attributesOfItem(atPath: url.path),
              let fileSize = attributes[FileAttributeKey.size] as? Int64 else {
            return "알 수 없음"
        }
        
        return ByteCountFormatter().string(fromByteCount: fileSize)
    }
    
    // MARK: - Batch Operations
    func performBatchUpdate<T: NSManagedObject>(
        entityName: String,
        predicate: NSPredicate? = nil,
        propertiesToUpdate: [String: Any],
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        let context = newBackgroundContext()
        
        context.perform {
            let batchUpdate = NSBatchUpdateRequest(entityName: entityName)
            batchUpdate.predicate = predicate
            batchUpdate.propertiesToUpdate = propertiesToUpdate
            batchUpdate.resultType = .updatedObjectsCountResultType
            
            do {
                let result = try context.execute(batchUpdate) as? NSBatchUpdateResult
                let count = result?.result as? Int ?? 0
                
                try context.save()
                
                DispatchQueue.main.async {
                    completion(.success(()))
                    print("\(count)개 항목이 업데이트되었습니다.")
                }
                
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    func performBatchDelete(
        entityName: String,
        predicate: NSPredicate,
        completion: @escaping (Result<Int, Error>) -> Void
    ) {
        let context = newBackgroundContext()
        
        context.perform {
            let batchDelete = NSBatchDeleteRequest(fetchRequest: NSFetchRequest(entityName: entityName))
            batchDelete.fetchRequest.predicate = predicate
            batchDelete.resultType = .resultTypeObjectIDs
            
            do {
                let result = try context.execute(batchDelete) as? NSBatchDeleteResult
                let objectIDs = result?.result as? [NSManagedObjectID] ?? []
                
                // 메인 컨텍스트에 변경사항 반영
                let changes = [NSDeletedObjectsKey: objectIDs]
                NSManagedObjectContext.mergeChanges(fromRemoteContextSave: changes, into: [self.viewContext])
                
                DispatchQueue.main.async {
                    completion(.success(objectIDs.count))
                }
                
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    // MARK: - Private Setup Methods
    private func setupBackgroundContext() {
        backgroundContext.automaticallyMergesChangesFromParent = true
        backgroundContext.mergePolicy = NSMergePolicy.mergeByPropertyObjectTrump
    }
    
    private func setupNotificationObserver() {
        NotificationCenter.default.addObserver(
            forName: UIApplication.willTerminateNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.save()
        }
        
        NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.save()
        }
    }
    
    deinit {
        autoSaveTimer?.invalidate()
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - Storage Statistics
extension DataManager {
    
    func getStorageStatistics() -> StorageStatistics {
        let sessionCount = getEntityCount(entityName: "WalkingSession")
        let stepDataCount = getEntityCount(entityName: "StepData")
        let storageSize = getStorageSize()
        
        return StorageStatistics(
            sessionCount: sessionCount,
            stepDataCount: stepDataCount,
            storageSize: storageSize
        )
    }
    
    private func getEntityCount(entityName: String) -> Int {
        let request = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
        request.resultType = .countResultType
        
        do {
            let count = try viewContext.count(for: request)
            return count
        } catch {
            print("엔티티 \(entityName) 개수 조회 실패: \(error)")
            return 0
        }
    }
}

struct StorageStatistics {
    let sessionCount: Int
    let stepDataCount: Int
    let storageSize: String
    
    var description: String {
        return "세션: \(sessionCount)개, 데이터 포인트: \(stepDataCount)개, 저장 용량: \(storageSize)"
    }
}