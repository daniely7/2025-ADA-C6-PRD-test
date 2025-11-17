import SwiftUI

struct SessionDetailView: View {
    let session: WalkingSession
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.timeStyle = .short
        return formatter
    }
    
    private var durationFormatter: DateComponentsFormatter {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute, .second]
        formatter.unitsStyle = .full
        return formatter
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                VStack(spacing: 15) {
                    Text("운동 세션")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text(dateFormatter.string(from: session.startTime))
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                
                VStack(spacing: 20) {
                    HStack(spacing: 20) {
                        DetailMetricCard(
                            title: "총 걸음수",
                            value: "\(session.totalSteps)",
                            unit: "steps",
                            icon: "figure.walk"
                        )
                        
                        DetailMetricCard(
                            title: "평균 속도",
                            value: String(format: "%.1f", session.averageSpeed),
                            unit: "km/h",
                            icon: "speedometer"
                        )
                    }
                    
                    HStack(spacing: 20) {
                        DetailMetricCard(
                            title: "평균 보폭",
                            value: String(format: "%.0f", session.averageStrideLength),
                            unit: "cm",
                            icon: "ruler"
                        )
                        
                        DetailMetricCard(
                            title: "운동 시간",
                            value: durationFormatter.string(from: session.duration) ?? "0분",
                            unit: "",
                            icon: "clock"
                        )
                    }
                }
                
                if !session.graphData.isEmpty {
                    VStack(alignment: .leading, spacing: 15) {
                        Text("속도 변화 그래프")
                            .font(.headline)
                        
                        RealTimeGraphView(dataPoints: session.graphData)
                    }
                }
                
                Spacer(minLength: 50)
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DetailMetricCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(.blue)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            VStack(spacing: 2) {
                Text(value)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primary)
                
                if !unit.isEmpty {
                    Text(unit)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}