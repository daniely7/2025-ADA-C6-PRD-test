//
//  SummaryView.swift
//  StepAnalysisApp
//
//  Created by AI on 2025-11-16.
//

import SwiftUI

struct SummaryView: View {
    let session: WalkingSession
    let onDismiss: () -> Void
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 축하 메시지
                    celebrationSection
                    
                    // 측정 결과 카드들
                    metricsSection
                    
                    // 세션 그래프 (간단한 버전)
                    sessionGraphSection
                    
                    // 완료 버튼
                    completeButton
                }
                .padding()
            }
            .navigationTitle("측정 완료!")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("완료") {
                        onDismiss()
                    }
                }
            }
        }
    }
    
    // MARK: - View Components
    private var celebrationSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)
            
            Text("측정 완료!")
                .font(.title)
                .fontWeight(.bold)
            
            Text("훌륭합니다! 걷기 운동이 완료되었습니다.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
    
    private var metricsSection: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            
            SummaryCard(
                title: "총 걸음수",
                value: "\(session.totalSteps)",
                unit: "steps",
                icon: "figure.walk",
                color: .blue
            )
            
            SummaryCard(
                title: "평균 속도",
                value: String(format: "%.1f", session.averageSpeed),
                unit: "km/h",
                icon: "speedometer",
                color: .green
            )
            
            SummaryCard(
                title: "평균 보폭",
                value: String(format: "%.0f", session.averageStride),
                unit: "cm",
                icon: "ruler",
                color: .orange
            )
            
            SummaryCard(
                title: "소요 시간",
                value: session.formattedDuration,
                unit: "",
                icon: "clock",
                color: .purple
            )
        }
    }
    
    private var sessionGraphSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("세션 그래프")
                .font(.headline)
                .fontWeight(.semibold)
            
            // 간단한 그래프 표시 (실제 데이터가 있다면)
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemBackground))
                .frame(height: 120)
                .overlay(
                    VStack {
                        Image(systemName: "chart.xyaxis.line")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        Text("세션 그래프")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                )
        }
    }
    
    private var completeButton: some View {
        Button(action: onDismiss) {
            Text("완료")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.blue)
                )
        }
        .padding(.top)
    }
}

// MARK: - Supporting Views
struct SummaryCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }
            
            VStack(spacing: 4) {
                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    Text(value)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(color)
                    
                    if !unit.isEmpty {
                        Text(unit)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
    }
}

#Preview {
    // 샘플 세션 데이터 생성
    let sampleSession = WalkingSession(context: PersistenceController.preview.container.viewContext)
    sampleSession.totalSteps = 3547
    sampleSession.averageSpeed = 4.2
    sampleSession.averageStride = 67.5
    sampleSession.startTime = Date().addingTimeInterval(-1800) // 30분 전
    sampleSession.endTime = Date()
    
    return SummaryView(session: sampleSession) {
        print("Summary dismissed")
    }
}