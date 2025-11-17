//
//  RealtimeChart.swift
//  StepAnalysisApp
//
//  Created by AI on 2025-11-16.
//

import SwiftUI
import Charts

struct RealtimeChart: View {
    let dataPoints: [ChartDataPoint]
    let isRealTime: Bool
    
    @State private var animationProgress: Double = 0
    
    var body: some View {
        Chart(dataPoints, id: \.timestamp) { dataPoint in
            LineMark(
                x: .value("시간", dataPoint.x),
                y: .value("속도", dataPoint.y)
            )
            .foregroundStyle(.blue)
            .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            .interpolationMethod(.catmullRom)
        }
        .chartXAxis {
            AxisMarks(position: .bottom) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let seconds = value.as(Double.self) {
                        Text(formatTimeAxis(seconds))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let speed = value.as(Double.self) {
                        Text("\(String(format: "%.1f", speed))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .chartXScale(domain: getXDomain())
        .chartYScale(domain: getYDomain())
        .frame(height: 200)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        )
        .overlay(
            // 그래프가 비어있을 때 표시할 내용
            Group {
                if dataPoints.isEmpty {
                    VStack {
                        Image(systemName: "chart.xyaxis.line")
                            .font(.system(size: 32))
                            .foregroundColor(.gray)
                        Text("측정을 시작하면\n실시간 그래프가 표시됩니다")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
            }
        )
        .onChange(of: dataPoints.count) { _ in
            if isRealTime {
                animateNewDataPoint()
            }
        }
    }
    
    // MARK: - Helper Methods
    private func formatTimeAxis(_ seconds: Double) -> String {
        let minutes = Int(seconds) / 60
        let remainingSeconds = Int(seconds) % 60
        return String(format: "%d:%02d", minutes, remainingSeconds)
    }
    
    private func getXDomain() -> ClosedRange<Double> {
        guard !dataPoints.isEmpty else { return 0...60 }
        
        let minX = dataPoints.map { $0.x }.min() ?? 0
        let maxX = dataPoints.map { $0.x }.max() ?? 60
        
        // 최소 60초 범위 보장
        let range = max(60, maxX - minX)
        let endX = maxX
        let startX = max(0, endX - range)
        
        return startX...endX
    }
    
    private func getYDomain() -> ClosedRange<Double> {
        guard !dataPoints.isEmpty else { return 0...10 }
        
        let speeds = dataPoints.map { $0.y }
        let minY = max(0, (speeds.min() ?? 0) - 1)
        let maxY = (speeds.max() ?? 10) + 2
        
        return minY...maxY
    }
    
    private func animateNewDataPoint() {
        withAnimation(.easeInOut(duration: 0.3)) {
            animationProgress = Double(dataPoints.count)
        }
    }
}

// MARK: - Chart Summary View
struct ChartSummaryView: View {
    let dataPoints: [ChartDataPoint]
    
    private var averageSpeed: Double {
        guard !dataPoints.isEmpty else { return 0 }
        let total = dataPoints.reduce(0) { $0 + $1.y }
        return total / Double(dataPoints.count)
    }
    
    private var maxSpeed: Double {
        dataPoints.map { $0.y }.max() ?? 0
    }
    
    private var speedTrend: String {
        guard dataPoints.count >= 2 else { return "안정" }
        
        let recentCount = min(5, dataPoints.count)
        let recentPoints = Array(dataPoints.suffix(recentCount))
        
        let firstSpeed = recentPoints.first?.y ?? 0
        let lastSpeed = recentPoints.last?.y ?? 0
        
        if lastSpeed > firstSpeed + 0.5 {
            return "증가"
        } else if lastSpeed < firstSpeed - 0.5 {
            return "감소"
        } else {
            return "안정"
        }
    }
    
    var body: some View {
        HStack(spacing: 20) {
            VStack {
                Text("평균 속도")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(String(format: "%.1f km/h", averageSpeed))
                    .font(.footnote)
                    .fontWeight(.medium)
            }
            
            VStack {
                Text("최대 속도")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(String(format: "%.1f km/h", maxSpeed))
                    .font(.footnote)
                    .fontWeight(.medium)
            }
            
            VStack {
                Text("속도 추이")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(speedTrend)
                    .font(.footnote)
                    .fontWeight(.medium)
                    .foregroundColor(speedTrend == "증가" ? .green : speedTrend == "감소" ? .red : .blue)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(8)
    }
}

#Preview("실시간 차트 - 데이터 있음") {
    let sampleData = [
        ChartDataPoint(x: 0, y: 3.2, timestamp: Date()),
        ChartDataPoint(x: 10, y: 4.1, timestamp: Date().addingTimeInterval(10)),
        ChartDataPoint(x: 20, y: 3.8, timestamp: Date().addingTimeInterval(20)),
        ChartDataPoint(x: 30, y: 4.5, timestamp: Date().addingTimeInterval(30)),
        ChartDataPoint(x: 40, y: 5.2, timestamp: Date().addingTimeInterval(40))
    ]
    
    VStack {
        RealtimeChart(dataPoints: sampleData, isRealTime: true)
        ChartSummaryView(dataPoints: sampleData)
    }
    .padding()
}

#Preview("실시간 차트 - 데이터 없음") {
    RealtimeChart(dataPoints: [], isRealTime: true)
        .padding()
}