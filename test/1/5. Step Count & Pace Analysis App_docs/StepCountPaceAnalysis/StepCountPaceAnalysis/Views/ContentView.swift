//
//  ContentView.swift
//  StepCountPaceAnalysis
//
//  Created by 여강수 on 11/16/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var permissionService = PermissionService()
    @State private var selectedTab = 0
    
    var body: some View {
        Group {
            if permissionService.motionPermissionStatus.isAuthorized {
                MainTabView(selectedTab: $selectedTab)
                    .environmentObject(permissionService)
            } else {
                PermissionView()
                    .environmentObject(permissionService)
            }
        }
        .onAppear {
            permissionService.checkInitialPermissionStatus()
            
            // 권한이 확인되지 않은 경우 요청
            if permissionService.shouldRequestPermission {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    permissionService.requestMotionPermission()
                }
            }
        }
        .alert("권한이 필요합니다", isPresented: $permissionService.shouldShowPermissionAlert) {
            Button("설정으로 이동") {
                permissionService.openAppSettings()
                permissionService.dismissPermissionAlert()
            }
            Button("취소", role: .cancel) {
                permissionService.dismissPermissionAlert()
            }
        } message: {
            Text(permissionService.getPermissionDeniedMessage())
        }
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @Binding var selectedTab: Int
    @EnvironmentObject private var permissionService: PermissionService
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("홈")
                }
                .tag(0)
            
            HistoryView()
                .tabItem {
                    Image(systemName: "clock.fill")
                    Text("기록")
                }
                .tag(1)
        }
        .accentColor(.blue)
        .onAppear {
            // 서비스들에 ModelContext 주입
            setupServices()
        }
    }
    
    private func setupServices() {
        // 추후 서비스들이 구현되면 여기서 ModelContext를 주입
    }
}

#Preview {
    ContentView()
        .modelContainer(DataContainer.preview)
}
