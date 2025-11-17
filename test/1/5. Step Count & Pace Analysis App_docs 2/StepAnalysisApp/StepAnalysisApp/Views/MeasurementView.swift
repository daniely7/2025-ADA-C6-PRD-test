//
//  MeasurementView.swift
//  StepAnalysisApp
//
//  Created by AI on 2025-11-16.
//

import SwiftUI

struct MeasurementView: View {
    @StateObject private var viewModel = MeasurementViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showingCancelAlert = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 상단 메트릭스
                metricsSection
                
                // 중앙 그래프
                chartSection
                
                Spacer()
                
                // 하단 컨트롤
                controlSection
            }
            .padding()
            .navigationTitle("걷기 측정")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("취소") {
                        if viewModel.isSessionActive {
                            showingCancelAlert = true
                        } else {
                            dismiss()
                        }
                    }
                }
            }
        }
        .onAppear {
            startMeasurementIfReady()
        }
        .sheet(isPresented: $viewModel.showingSummary) {
            if let session = viewModel.completedSession {
                SummaryView(session: session) {
                    dismiss()
                }
            }
        }
        .alert("측정 취소", isPresented: $showingCancelAlert) {
            Button("계속 측정", role: .cancel) { }
            Button("취소", role: .destructive) {
                viewModel.cancelMeasurement()
                dismiss()
            }
        } message: {
            Text("현재 측정을 취소하시겠습니까? 지금까지의 데이터는 저장되지 않습니다.")
        }
    }
    
    // MARK: - View Components
    private var metricsSection: some View {
        VStack(spacing: 16) {
            // 경과 시간
            Text(viewModel.formattedElapsedTime)
                .font(.system(size: 24, weight: .medium, design: .monospaced))
                .foregroundColor(.secondary)
            
            // 3대 핵심 지표
            HStack(spacing: 30) {
                MetricCard(
                    title: "걸음수",
                    value: "\(viewModel.currentStepCount)",
                    unit: "steps",
                    color: .blue
                )
                
                MetricCard(
                    title: "속도",
                    value: String(format: "%.1f", viewModel.currentSpeed),
                    unit: "km/h",
                    color: .green
                )
                
                MetricCard(
                    title: "보폭",
                    value: String(format: "%.0f", viewModel.currentStride),
                    unit: "cm",
                    color: .orange
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    private var chartSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("실시간 속도 그래프")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                if viewModel.isSessionActive {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(.red)
                            .frame(width: 8, height: 8)
                        Text("측정 중")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            RealtimeChart(
                dataPoints: viewModel.graphDataService.smoothedDataPoints,
                isRealTime: viewModel.isSessionActive
            )
            
            if !viewModel.graphDataService.smoothedDataPoints.isEmpty {
                ChartSummaryView(dataPoints: viewModel.graphDataService.smoothedDataPoints)
            }
        }
        .padding(.top)
    }
    
    private var controlSection: some View {
        VStack(spacing: 16) {
            // 상태 표시
            statusIndicator
            
            // 컨트롤 버튼들
            HStack(spacing: 20) {
                if viewModel.isPaused {
                    // 재개 버튼
                    ControlButton(
                        title: "재개",
                        systemImage: "play.fill",
                        color: .green,
                        action: viewModel.resumeMeasurement
                    )
                    .disabled(!viewModel.canResumeMeasurement)
                } else {
                    // 일시정지 버튼
                    ControlButton(
                        title: "일시정지",
                        systemImage: "pause.fill",
                        color: .orange,
                        action: viewModel.pauseMeasurement
                    )
                    .disabled(!viewModel.canPauseMeasurement)
                }
                
                // 종료 버튼
                ControlButton(
                    title: "종료",
                    systemImage: "stop.fill",
                    color: .red,
                    action: viewModel.stopMeasurement
                )
                .disabled(!viewModel.canStopMeasurement)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.tertiarySystemBackground))
        )
    }
    
    private var statusIndicator: some View {
        HStack {
            Group {
                if viewModel.isPaused {
                    Label("일시정지됨", systemImage: "pause.circle.fill")
                        .foregroundColor(.orange)
                } else if viewModel.isSessionActive {
                    Label("측정 중", systemImage: "play.circle.fill")
                        .foregroundColor(.green)
                } else {
                    Label("대기 중", systemImage: "clock.circle.fill")
                        .foregroundColor(.gray)
                }
            }
            .font(.subheadline)
            .fontWeight(.medium)
            
            Spacer()
        }
    }
    
    // MARK: - Actions
    private func startMeasurementIfReady() {
        if viewModel.canStartMeasurement {
            viewModel.startMeasurement()
        }
    }
}

// MARK: - Supporting Views
struct MetricCard: View {
    let title: String
    let value: String
    let unit: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            
            Text(unit)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
        )
    }
}

struct ControlButton: View {
    let title: String
    let systemImage: String
    let color: Color
    let action: () -> Void
    
    @Environment(\.isEnabled) private var isEnabled
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.title2)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .foregroundColor(isEnabled ? color : .gray)
            .frame(width: 80, height: 60)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isEnabled ? color.opacity(0.1) : Color(.systemGray5))
            )
        }
        .disabled(!isEnabled)
    }
}

#Preview {
    MeasurementView()
}