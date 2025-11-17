import SwiftUI
import Charts

struct WalkingView: View {
    @StateObject private var viewModel = WalkingViewModel()
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Text("걷기 분석")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text(viewModel.sessionDuration)
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                .padding(.top)
                
                // Main Stats Display
                if viewModel.hasActiveSession {
                    statsDisplayView
                        .frame(maxHeight: 150)
                } else {
                    startPromptView
                        .frame(maxHeight: 150)
                }
                
                // Real-time Chart
                if viewModel.isSessionActive {
                    realTimeChartView
                        .frame(height: 200)
                        .padding(.horizontal)
                } else {
                    placeholderChartView
                        .frame(height: 200)
                        .padding(.horizontal)
                }
                
                Spacer()
                
                // Control Buttons
                controlButtonsView
                    .padding(.bottom, geometry.safeAreaInsets.bottom + 20)
            }
        }
        .alert("세션 완료", isPresented: $viewModel.showingSessionComplete) {
            Button("확인") {
                viewModel.resetAfterCompletion()
            }
        } message: {
            if let summary = viewModel.sessionSummary {
                Text("총 걸음수: \(summary.formattedTotalSteps)\n평균 속도: \(summary.formattedAverageSpeed)\n평균 보폭: \(summary.formattedAverageStride)\n운동 시간: \(summary.formattedDuration)")
            }
        }
        .alert("오류", isPresented: $viewModel.showingError) {
            Button("확인") {
                viewModel.dismissError()
            }
        } message: {
            Text(viewModel.errorMessage)
        }
    }
    
    // MARK: - Subviews
    
    private var statsDisplayView: some View {
        HStack(spacing: 30) {
            statItem("걸음수", value: viewModel.currentStepCount, unit: "")
            statItem("속도", value: ValidationHelper.formatSpeed(viewModel.sessionService.currentSpeed), unit: "km/h")
            statItem("보폭", value: ValidationHelper.formatStride(viewModel.sessionService.currentStride), unit: "cm")
        }
        .padding(.horizontal)
    }
    
    private func statItem(_ title: String, value: String, unit: String) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
            
            if !unit.isEmpty {
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    private var startPromptView: some View {
        VStack(spacing: 16) {
            Image(systemName: "figure.walk")
                .font(.system(size: 50))
                .foregroundColor(.blue)
            
            Text("걷기 측정을 시작하세요")
                .font(.title2)
                .fontWeight(.medium)
            
            Text("시작 버튼을 눌러 실시간으로\n걸음수, 속도, 보폭을 측정해보세요")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    private var realTimeChartView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("걸음수 변화")
                .font(.headline)
                .padding(.leading)
            
            Chart(viewModel.graphDataService.stepCountChartData) { dataPoint in
                LineMark(
                    x: .value("시간", dataPoint.timeOffset),
                    y: .value("걸음수", dataPoint.stepCount)
                )
                .foregroundStyle(.blue)
                .lineStyle(StrokeStyle(lineWidth: 3))
            }
            .chartXAxis {
                AxisMarks(values: .automatic) { value in
                    AxisValueLabel {
                        if let seconds = value.as(Double.self) {
                            Text("\(Int(seconds / 60))분")
                        }
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisValueLabel {
                        if let steps = value.as(Int.self) {
                            Text("\(steps)")
                        }
                    }
                }
            }
            .frame(height: 150)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    private var placeholderChartView: some View {
        VStack {
            Text("실시간 그래프")
                .font(.headline)
                .foregroundColor(.secondary)
            
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.1))
                .overlay(
                    VStack(spacing: 8) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                        
                        Text("측정 시작 시 실시간 그래프가\n여기에 표시됩니다")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                )
        }
    }
    
    private var controlButtonsView: some View {
        VStack(spacing: 16) {
            if viewModel.canStartSession {
                Button(action: viewModel.startWalkingSession) {
                    HStack(spacing: 12) {
                        Image(systemName: "play.fill")
                        Text("시작")
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(.blue)
                    .cornerRadius(28)
                }
                .disabled(!viewModel.isStartButtonEnabled)
            } else {
                HStack(spacing: 16) {
                    if viewModel.canPauseSession {
                        Button(action: viewModel.pauseSession) {
                            HStack(spacing: 8) {
                                Image(systemName: "pause.fill")
                                Text("일시정지")
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(.orange)
                            .cornerRadius(24)
                        }
                    }
                    
                    if viewModel.canResumeSession {
                        Button(action: viewModel.resumeSession) {
                            HStack(spacing: 8) {
                                Image(systemName: "play.fill")
                                Text("재개")
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(.blue)
                            .cornerRadius(24)
                        }
                    }
                    
                    if viewModel.canFinishSession {
                        Button(action: viewModel.finishSession) {
                            HStack(spacing: 8) {
                                Image(systemName: "stop.fill")
                                Text("완료")
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(.red)
                            .cornerRadius(24)
                        }
                    }
                }
            }
        }
        .padding(.horizontal)
    }
}

#Preview {
    WalkingView()
}