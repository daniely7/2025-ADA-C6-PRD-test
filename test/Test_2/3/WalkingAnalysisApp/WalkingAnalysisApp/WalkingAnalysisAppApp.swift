import SwiftUI
import SwiftData

@main
struct WalkingAnalysisAppApp: App {
    @StateObject private var appStateManager = AppStateManager()
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            WalkingSession.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appStateManager)
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
                    appStateManager.appWillResignActive()
                }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                    appStateManager.appDidBecomeActive()
                }
        }
        .modelContainer(sharedModelContainer)
    }
}