import SwiftUI

struct PermissionView: View {
    @EnvironmentObject private var permissionService: PermissionService
    @State private var animateIcon = false
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // 아이콘 섹션
            iconSection
            
            // 제목 및 설명
            titleSection
            
            // 기능 설명
            featuresSection
            
            // 프라이버시 안내
            privacySection
            
            Spacer()
            
            // 액션 버튼
            actionButtons
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .background(Color(.systemBackground))
        .onAppear {
            startIconAnimation()
        }
    }
    
    // MARK: - Icon Section
    private var iconSection: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 120, height: 120)
                    .scaleEffect(animateIcon ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true), value: animateIcon)
                
                Image(systemName: "figure.walk.motion")
                    .font(.system(size: 50))
                    .foregroundColor(.blue)
                    .rotationEffect(.degrees(animateIcon ? 5 : -5))
                    .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: animateIcon)
            }
            
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.title)
                .foregroundColor(.orange)
        }
    }
    
    // MARK: - Title Section
    private var titleSection: some View {
        VStack(spacing: 16) {
            Text("Motion & Fitness 권한이 필요합니다")
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text(permissionService.getPermissionExplanationMessage())
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
        }
    }
    
    // MARK: - Features Section
    private var featuresSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("제공하는 기능")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(alignment: .leading, spacing: 12) {
                FeatureRow(
                    icon: "figure.walk",
                    title: "걸음수 측정",
                    description: "실시간으로 정확한 걸음수를 측정합니다"
                )
                
                FeatureRow(
                    icon: "speedometer",
                    title: "속도 계산",
                    description: "현재 걷기 속도를 km/h로 표시합니다"
                )
                
                FeatureRow(
                    icon: "ruler",
                    title: "보폭 분석",
                    description: "개인의 보폭 패턴을 분석합니다"
                )
                
                FeatureRow(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "실시간 그래프",
                    description: "속도 변화를 실시간으로 시각화합니다"
                )
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
    
    // MARK: - Privacy Section
    private var privacySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lock.shield.fill")
                    .foregroundColor(.green)
                Text("개인정보 보호")
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                PrivacyPoint(text: "모든 데이터는 기기 내에서만 처리됩니다")
                PrivacyPoint(text: "외부 서버로 데이터를 전송하지 않습니다")
                PrivacyPoint(text: "위치 정보는 수집하지 않습니다")
                PrivacyPoint(text: "언제든지 앱을 삭제하여 데이터를 제거할 수 있습니다")
            }
        }
        .padding()
        .background(Color.green.opacity(0.1))
        .cornerRadius(16)
    }
    
    // MARK: - Action Buttons
    private var actionButtons: some View {
        VStack(spacing: 16) {
            // 메인 액션 버튼
            Button(action: handleMainAction) {
                HStack {
                    Image(systemName: mainActionIcon)
                        .font(.headline)
                    Text(mainActionText)
                        .font(.headline)
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(mainActionColor)
                .cornerRadius(16)
            }
            
            // 서브 액션 버튼 (해당하는 경우)
            if let subActionText = subActionText {
                Button(action: handleSubAction) {
                    Text(subActionText)
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
            }
            
            // 권한 상태 표시
            permissionStatusView
        }
    }
    
    // MARK: - Permission Status View
    private var permissionStatusView: some View {
        HStack(spacing: 8) {
            Image(systemName: statusIcon)
                .foregroundColor(statusColor)
            
            Text(permissionService.statusDescription)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(statusColor.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Computed Properties
    private var mainActionText: String {
        switch permissionService.motionPermissionStatus {
        case .notDetermined:
            return "권한 허용하기"
        case .denied, .restricted:
            return "설정에서 권한 허용"
        case .unavailable:
            return "기기가 지원되지 않음"
        case .authorized:
            return "권한이 허용됨"
        }
    }
    
    private var mainActionIcon: String {
        switch permissionService.motionPermissionStatus {
        case .notDetermined:
            return "checkmark.circle.fill"
        case .denied, .restricted:
            return "gearshape.fill"
        case .unavailable:
            return "xmark.circle.fill"
        case .authorized:
            return "checkmark.circle.fill"
        }
    }
    
    private var mainActionColor: Color {
        switch permissionService.motionPermissionStatus {
        case .notDetermined, .authorized:
            return .blue
        case .denied, .restricted:
            return .orange
        case .unavailable:
            return .gray
        }
    }
    
    private var subActionText: String? {
        switch permissionService.motionPermissionStatus {
        case .denied, .restricted:
            return "나중에 하기"
        default:
            return nil
        }
    }
    
    private var statusIcon: String {
        switch permissionService.motionPermissionStatus {
        case .notDetermined:
            return "questionmark.circle.fill"
        case .authorized:
            return "checkmark.circle.fill"
        case .denied:
            return "xmark.circle.fill"
        case .restricted:
            return "minus.circle.fill"
        case .unavailable:
            return "exclamationmark.triangle.fill"
        }
    }
    
    private var statusColor: Color {
        switch permissionService.motionPermissionStatus {
        case .notDetermined:
            return .orange
        case .authorized:
            return .green
        case .denied, .restricted:
            return .red
        case .unavailable:
            return .gray
        }
    }
    
    // MARK: - Action Methods
    private func handleMainAction() {
        switch permissionService.motionPermissionStatus {
        case .notDetermined:
            permissionService.requestMotionPermission()
        case .denied, .restricted:
            permissionService.openAppSettings()
        case .unavailable, .authorized:
            break
        }
    }
    
    private func handleSubAction() {
        // 나중에 하기 - 현재는 아무 작업 안 함
        // 추후 필요시 온보딩 스킵 로직 추가 가능
    }
    
    private func startIconAnimation() {
        withAnimation {
            animateIcon = true
        }
    }
}

// MARK: - Feature Row Component
struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

// MARK: - Privacy Point Component
struct PrivacyPoint: View {
    let text: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.caption)
                .foregroundColor(.green)
            
            Text(text)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
        }
    }
}

#Preview {
    Group {
        // 권한 미결정 상태
        PermissionView()
            .environment(PermissionService())
        
        // 권한 거부 상태
        PermissionView()
            .environment({
                let service = PermissionService()
                // 실제 앱에서는 권한 상태를 시뮬레이션하기 위해 별도 방법 필요
                return service
            }())
    }
}