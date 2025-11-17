import SwiftUI

struct MetricsView: View {
    @ObservedObject var motionManager: MotionManager
    
    var body: some View {
        VStack(spacing: 20) {
            HStack(spacing: 30) {
                MetricCard(
                    title: "걸음수",
                    value: "\(motionManager.totalSteps)",
                    unit: "걸음",
                    color: .blue
                )
                
                MetricCard(
                    title: "속도",
                    value: String(format: "%.1f", motionManager.currentSpeed),
                    unit: "km/h",
                    color: .green
                )
            }
            
            MetricCard(
                title: "보폭",
                value: String(format: "%.1f", motionManager.currentStrideLength),
                unit: "cm",
                color: .orange
            )
        }
        .padding(.horizontal)
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let unit: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.system(size: 36, weight: .bold, design: .default))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            
            Text(unit)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(color.opacity(0.1))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    MetricsView(motionManager: MotionManager())
}