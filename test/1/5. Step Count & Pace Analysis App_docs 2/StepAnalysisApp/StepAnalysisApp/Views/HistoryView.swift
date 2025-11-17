//
//  HistoryView.swift
//  StepAnalysisApp
//
//  Created by AI on 2025-11-16.
//

import SwiftUI

struct HistoryView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \WalkingSession.startTime, ascending: false)],
        animation: .default
    )
    private var sessions: FetchedResults<WalkingSession>
    
    var body: some View {
        NavigationStack {
            Group {
                if sessions.isEmpty {
                    emptyStateView
                } else {
                    sessionListView
                }
            }
            .navigationTitle("지난 기록")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("완료") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    // MARK: - View Components
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            VStack(spacing: 8) {
                Text("아직 기록이 없습니다")
                    .font(.title3)
                    .fontWeight(.medium)
                
                Text("첫 운동을 시작해보세요!")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button("운동 시작하기") {
                dismiss()
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(.blue)
            .cornerRadius(12)
            .padding(.horizontal)
        }
    }
    
    private var sessionListView: some View {
        List {
            ForEach(sessions, id: \.id) { session in
                SessionRowView(session: session)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
            }
            .onDelete(perform: deleteSessions)
        }
        .listStyle(PlainListStyle())
    }
    
    // MARK: - Actions
    private func deleteSessions(offsets: IndexSet) {
        withAnimation {
            offsets.map { sessions[$0] }.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                print("세션 삭제 실패: \(error)")
            }
        }
    }
}

// MARK: - Supporting Views
struct SessionRowView: View {
    let session: WalkingSession
    @State private var showingDetail = false
    
    var body: some View {
        Button(action: { showingDetail = true }) {
            HStack {
                // 날짜 및 시간
                VStack(alignment: .leading, spacing: 4) {
                    Text(dateFormatter.string(from: session.startTime))
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(timeFormatter.string(from: session.startTime))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // 주요 지표들
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 12) {
                        VStack(alignment: .center, spacing: 2) {
                            Text("\(session.totalSteps)")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.blue)
                            Text("걸음")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        
                        VStack(alignment: .center, spacing: 2) {
                            Text(String(format: "%.1f", session.averageSpeed))
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.green)
                            Text("km/h")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        
                        VStack(alignment: .center, spacing: 2) {
                            Text(session.formattedDuration)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.purple)
                            Text("시간")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showingDetail) {
            SessionDetailView(session: session)
        }
    }
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()
    
    private let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }()
}

#Preview("기록 있음") {
    let context = PersistenceController.preview.container.viewContext
    
    // 샘플 데이터 생성
    let session1 = WalkingSession(context: context)
    session1.id = UUID()
    session1.totalSteps = 3547
    session1.averageSpeed = 4.2
    session1.averageStride = 67.5
    session1.startTime = Date().addingTimeInterval(-86400) // 어제
    session1.endTime = Date().addingTimeInterval(-84600)
    
    let session2 = WalkingSession(context: context)
    session2.id = UUID()
    session2.totalSteps = 2856
    session2.averageSpeed = 3.8
    session2.averageStride = 64.0
    session2.startTime = Date().addingTimeInterval(-172800) // 이틀 전
    session2.endTime = Date().addingTimeInterval(-171000)
    
    return HistoryView()
        .environment(\.managedObjectContext, context)
}

#Preview("기록 없음") {
    HistoryView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}