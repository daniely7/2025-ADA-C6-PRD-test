//
//  SessionDetailView.swift
//  StepAnalysisApp
//
//  Created by AI on 2025-11-16.
//

import SwiftUI

struct SessionDetailView: View {
    let session: WalkingSession
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 세션 정보 헤더
                    sessionHeaderView
                    
                    // 세션 통계
                    sessionStatsView
                    
                    // 세션 그래프 (향후 구현)
                    sessionGraphView
                }
                .padding()
            }
            .navigationTitle("세션 상세")
            .navigationBarTitleDisplayMode(.inline)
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
    private var sessionHeaderView: some View {
        VStack(spacing: 12) {
            Image(systemName: "figure.walk.circle.fill")
                .font(.system(size: 48))
                .foregroundColor(.blue)
            
            Text(dateFormatter.string(from: session.startTime))
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("\(timeFormatter.string(from: session.startTime)) - \(timeFormatter.string(from: session.endTime))")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    private var sessionStatsView: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            
            StatCard(
                title: "총 걸음수",
                value: "\(session.totalSteps)",
                unit: "steps",
                icon: "figure.walk",
                color: .blue
            )
            
            StatCard(
                title: "평균 속도",
                value: String(format: "%.1f", session.averageSpeed),
                unit: "km/h",
                icon: "speedometer",
                color: .green
            )
            
            StatCard(
                title: "평균 보폭",
                value: String(format: "%.0f", session.averageStride),
                unit: "cm",
                icon: "ruler",
                color: .orange
            )
            
            StatCard(
                title: "소요 시간",
                value: session.formattedDuration,
                unit: "",
                icon: "clock",
                color: .purple
            )
        }
    }
    
    private var sessionGraphView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("세션 그래프")
                .font(.headline)
                .fontWeight(.semibold)
            
            // 임시 그래프 표시
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.tertiarySystemBackground))
                .frame(height: 200)
                .overlay(
                    VStack(spacing: 8) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 32))
                            .foregroundColor(.secondary)
                        
                        Text("세션 그래프")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("실시간 속도 변화")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                )
        }
    }
    
    // MARK: - Formatters
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        return formatter
    }()
    
    private let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }()
}

// MARK: - Supporting Views
struct StatCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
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
                .frame(maxWidth: .infinity, alignment: .leading)
                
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
    let context = PersistenceController.preview.container.viewContext
    
    let session = WalkingSession(context: context)
    session.id = UUID()
    session.totalSteps = 3547
    session.averageSpeed = 4.2
    session.averageStride = 67.5
    session.startTime = Date().addingTimeInterval(-1800) // 30분 전
    session.endTime = Date()
    
    return SessionDetailView(session: session)
}