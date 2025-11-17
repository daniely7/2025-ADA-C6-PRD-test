import SwiftUI

struct MeasurementView: View {
    @ObservedObject var motionManager: MotionManager
    @ObservedObject var sessionManager: SessionManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 40) {
            VStack(spacing: 20) {
                Text("실시간 측정")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 40) {
                    MetricCard(
                        title: "걸음수",
                        value: "\(motionManager.stepCount)",
                        unit: "steps"
                    )
                    
                    MetricCard(
                        title: "속도",
                        value: String(format: "%.1f", motionManager.speed),
                        unit: "km/h"
                    )
                    
                    MetricCard(
                        title: "보폭",
                        value: String(format: "%.0f", motionManager.strideLength),
                        unit: "cm"
                    )
                }
            }
            
            RealTimeGraphView(dataPoints: sessionManager.graphDataPoints)
            
            Spacer()
            
            VStack(spacing: 20) {
                if motionManager.isActive {
                    HStack(spacing: 20) {
                        Button("일시정지") {
                            sessionManager.pauseSession()
                        }
                        .buttonStyle(SecondaryButtonStyle())
                        
                        Button("종료") {
                            sessionManager.endSession()
                            dismiss()
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                } else {
                    HStack(spacing: 20) {
                        Button("재개") {
                            sessionManager.resumeSession()
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        
                        Button("종료") {
                            sessionManager.endSession()
                            dismiss()
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    }
                }
            }
        }
        .padding()
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let unit: String
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.system(size: 36, weight: .bold, design: .default))
                .foregroundColor(.primary)
            
            Text(unit)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(minWidth: 80)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .medium))
            .foregroundColor(.white)
            .frame(minWidth: 100, minHeight: 50)
            .background(Color.blue)
            .cornerRadius(12)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .medium))
            .foregroundColor(.blue)
            .frame(minWidth: 100, minHeight: 50)
            .background(Color.blue.opacity(0.1))
            .cornerRadius(12)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}