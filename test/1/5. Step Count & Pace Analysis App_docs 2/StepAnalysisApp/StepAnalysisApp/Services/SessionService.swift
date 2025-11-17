//
//  SessionService.swift
//  StepAnalysisApp
//
//  Created by AI on 2025-11-16.
//

import Foundation
import CoreData
import Combine

class SessionService: ObservableObject {
    
    // MARK: - Published Properties
    @Published var currentSession: WalkingSession?
    @Published var allSessions: [WalkingSession] = []
    
    // MARK: - Private Properties
    private let viewContext: NSManagedObjectContext
    private var stepDataBuffer: [StepData] = []
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init(viewContext: NSManagedObjectContext) {
        self.viewContext = viewContext
        loadAllSessions()
    }
    
    // MARK: - Session Management
    func createNewSession() -> WalkingSession {
        let session = WalkingSession(context: viewContext)
        session.id = UUID()
        session.startTime = Date()
        session.endTime = Date() // 임시값, 종료시 업데이트
        session.totalSteps = 0
        session.averageSpeed = 0.0
        session.averageStride = 0.0
        
        self.currentSession = session
        stepDataBuffer.removeAll()
        
        return session
    }
    
    func updateCurrentSession(with motionData: MotionData) {
        guard let session = currentSession else { return }
        
        // StepData 생성
        let stepData = StepData(context: viewContext)
        stepData.id = UUID()
        stepData.timestamp = motionData.timestamp
        stepData.stepCount = motionData.stepCount
        stepData.currentSpeed = motionData.speed
        stepData.currentStride = motionData.stride
        stepData.walkingSession = session
        
        // 버퍼에 추가
        stepDataBuffer.append(stepData)
        
        // 세션 업데이트
        session.totalSteps = motionData.stepCount
        session.endTime = motionData.timestamp
        
        // 실시간 평균 계산
        updateAverages()
    }
    
    func finishCurrentSession() -> WalkingSession? {
        guard let session = currentSession else { return nil }
        
        // 최종 평균값 계산
        updateAverages()
        
        // 세션 검증
        guard ValidationRules.isValidSessionTime(startTime: session.startTime, endTime: session.endTime),
              session.totalSteps > 0 else {
            // 유효하지 않은 세션은 삭제
            viewContext.delete(session)
            currentSession = nil
            return nil
        }
        
        // 데이터 저장
        saveContext()
        
        // 완료된 세션
        let finishedSession = session
        currentSession = nil
        stepDataBuffer.removeAll()
        
        // 세션 목록 업데이트
        loadAllSessions()
        
        return finishedSession
    }
    
    func cancelCurrentSession() {
        guard let session = currentSession else { return }
        
        // 세션 삭제
        viewContext.delete(session)
        
        // 관련 StepData도 삭제 (Cascade로 자동 삭제되지만 명시적 처리)
        stepDataBuffer.forEach { viewContext.delete($0) }
        
        currentSession = nil
        stepDataBuffer.removeAll()
        
        saveContext()
    }
    
    // MARK: - Session Query
    func loadAllSessions() {
        let request: NSFetchRequest<WalkingSession> = WalkingSession.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "startTime", ascending: false)]
        
        do {
            allSessions = try viewContext.fetch(request)
        } catch {
            print("세션 로딩 실패: \(error)")
            allSessions = []
        }
    }
    
    func deleteSession(_ session: WalkingSession) {
        viewContext.delete(session)
        saveContext()
        loadAllSessions()
    }
    
    func getSessionsForDateRange(from startDate: Date, to endDate: Date) -> [WalkingSession] {
        let request: NSFetchRequest<WalkingSession> = WalkingSession.fetchRequest()
        request.predicate = NSPredicate(format: "startTime >= %@ AND startTime <= %@", startDate as NSDate, endDate as NSDate)
        request.sortDescriptors = [NSSortDescriptor(key: "startTime", ascending: false)]
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("날짜 범위 세션 조회 실패: \(error)")
            return []
        }
    }
    
    func getTodaySessions() -> [WalkingSession] {
        let calendar = Calendar.current
        let today = Date()
        let startOfDay = calendar.startOfDay(for: today)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? today
        
        return getSessionsForDateRange(from: startOfDay, to: endOfDay)
    }
    
    // MARK: - Statistics
    func getTotalStepsToday() -> Int32 {
        return getTodaySessions().reduce(0) { total, session in
            total + session.totalSteps
        }
    }
    
    func getAverageSpeedToday() -> Double {
        let todaySessions = getTodaySessions()
        guard !todaySessions.isEmpty else { return 0.0 }
        
        let totalSpeed = todaySessions.reduce(0.0) { total, session in
            total + session.averageSpeed
        }
        
        return totalSpeed / Double(todaySessions.count)
    }
    
    func getTotalSessionsCount() -> Int {
        return allSessions.count
    }
    
    // MARK: - Private Methods
    private func updateAverages() {
        guard let session = currentSession, !stepDataBuffer.isEmpty else { return }
        
        // 속도 평균 계산
        let totalSpeed = stepDataBuffer.reduce(0.0) { total, stepData in
            total + stepData.currentSpeed
        }
        session.averageSpeed = totalSpeed / Double(stepDataBuffer.count)
        
        // 보폭 평균 계산
        let totalStride = stepDataBuffer.reduce(0.0) { total, stepData in
            total + stepData.currentStride
        }
        session.averageStride = totalStride / Double(stepDataBuffer.count)
    }
    
    private func saveContext() {
        do {
            try viewContext.save()
        } catch {
            print("데이터 저장 실패: \(error)")
            
            // 사용자에게 에러 알림 (NotificationCenter 사용)
            NotificationCenter.default.post(
                name: NSNotification.Name("DataSaveError"),
                object: nil,
                userInfo: ["error": error]
            )
        }
    }
    
    // MARK: - Data Cleanup
    func deleteOldSessions(olderThan days: Int = 30) {
        let calendar = Calendar.current
        let cutoffDate = calendar.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        
        let request: NSFetchRequest<WalkingSession> = WalkingSession.fetchRequest()
        request.predicate = NSPredicate(format: "startTime < %@", cutoffDate as NSDate)
        
        do {
            let oldSessions = try viewContext.fetch(request)
            oldSessions.forEach { viewContext.delete($0) }
            
            if !oldSessions.isEmpty {
                saveContext()
                loadAllSessions()
                print("\(oldSessions.count)개의 오래된 세션이 삭제되었습니다.")
            }
        } catch {
            print("오래된 세션 삭제 실패: \(error)")
        }
    }
}