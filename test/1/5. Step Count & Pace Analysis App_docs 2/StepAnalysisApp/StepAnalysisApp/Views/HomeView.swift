//
//  HomeView.swift
//  StepAnalysisApp
//
//  Created by AI on 2025-11-16.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var motionService = MotionService()
    @State private var showingMeasurementView = false
    @State private var showingHistoryView = false
    @State private var showingPermissionAlert = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 40) {
                Spacer()
                
                // 앱 제목
                VStack(spacing: 16) {
                    Image(systemName: "figure.walk.motion")
                        .font(.system(size: 64))
                        .foregroundColor(.blue)
                    
                    Text("걷기 분석")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text("걸음수·속도·보폭을 실시간으로")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // 메인 버튼들
                VStack(spacing: 24) {
                    // 시작 버튼
                    Button(action: startMeasurement) {
                        HStack {
                            Image(systemName: "play.fill")
                                .font(.title2)
                            Text("측정 시작")
                                .font(.title2)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.blue)
                        )
                        .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .disabled(!motionService.isAuthorized)
                    
                    // 지난 기록 보기 버튼
                    Button(action: { showingHistoryView = true }) {
                        HStack {
                            Image(systemName: "clock.arrow.circlepath")
                                .font(.title3)
                            Text("지난 기록 보기")
                                .font(.title3)
                                .fontWeight(.medium)
                        }
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.blue, lineWidth: 2)
                        )
                    }
                }
                .padding(.horizontal, 32)
                
                Spacer()
                
                // 권한 상태 표시
                if !motionService.isAuthorized {
                    VStack(spacing: 8) {
                        Text("Motion & Fitness 권한이 필요합니다")
                            .font(.caption)
                            .foregroundColor(.orange)
                        
                        Button("권한 설정") {
                            showingPermissionAlert = true
                        }
                        .font(.caption)
                        .foregroundColor(.blue)
                    }
                    .padding()
                    .background(.orange.opacity(0.1))
                    .cornerRadius(8)
                    .padding(.horizontal)
                }
            }
            .padding()
            .navigationTitle("")
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingMeasurementView) {
            MeasurementView()
        }
        .sheet(isPresented: $showingHistoryView) {
            HistoryView()
        }
        .alert("권한 설정", isPresented: $showingPermissionAlert) {
            Button("설정으로 이동") {
                openSettings()
            }
            Button("취소", role: .cancel) { }
        } message: {
            Text("Motion & Fitness 권한을 허용해주세요. 설정 > 개인정보 보호 및 보안 > Motion & Fitness에서 설정할 수 있습니다.")
        }
        .onAppear {
            checkPermissions()
        }
    }
    
    // MARK: - Actions
    private func startMeasurement() {
        if motionService.isAuthorized {
            showingMeasurementView = true
        } else {
            motionService.requestAuthorization()
        }
    }
    
    private func checkPermissions() {
        if !motionService.isAuthorized {
            motionService.requestAuthorization()
        }
    }
    
    private func openSettings() {
        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsURL)
        }
    }
}

#Preview {
    HomeView()
}