import SwiftUI
import CoreData

struct SessionSummaryView: View {
    let session: WalkingSession
    @Environment(\.dismiss) private var dismiss
    
    private var sessionDuration: TimeInterval {
        guard let startTime = session.startTime,
              let endTime = session.endTime else { return 0 }
        return endTime.timeIntervalSince(startTime)
    }
    
    private var formattedDuration: String {
        let minutes = Int(sessionDuration / 60)
        let seconds = Int(sessionDuration.truncatingRemainder(dividingBy: 60))
        return String(format: "%d분 %d초", minutes, seconds)
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Text("운동 완료!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                    .padding(.top, 40)
                
                VStack(spacing: 20) {
                    SummaryCard(
                        title: "운동 시간",
                        value: formattedDuration,
                        icon: "clock",
                        color: .blue
                    )
                    
                    HStack(spacing: 15) {
                        SummaryCard(
                            title: "총 걸음수",
                            value: "\(session.totalSteps)",
                            icon: "figure.walk",
                            color: .green
                        )
                        
                        SummaryCard(
                            title: "평균 속도",
                            value: String(format: "%.1f km/h", session.averageSpeed),
                            icon: "speedometer",
                            color: .orange
                        )
                    }
                    
                    SummaryCard(
                        title: "평균 보폭",
                        value: String(format: "%.1f cm", session.averageStrideLength),
                        icon: "ruler",
                        color: .purple
                    )
                }
                
                Spacer()
                
                Button(action: {
                    dismiss()
                }) {
                    Text("완료")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(.blue)
                        .cornerRadius(25)
                }
                .padding(.horizontal)
                .padding(.bottom, 40)
            }
            .navigationBarHidden(true)
        }
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(color)
            
            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
        }
        .padding()
        .frame(maxWidth: .infinity)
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
    let context = PersistenceController.preview.container.viewContext
    let session = WalkingSession(context: context)
    session.startTime = Date().addingTimeInterval(-1800)
    session.endTime = Date()
    session.totalSteps = 2500
    session.averageSpeed = 5.2
    session.averageStrideLength = 68.5
    
    return SessionSummaryView(session: session)
}