import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            WalkingView()
                .tabItem {
                    Label("걷기 측정", systemImage: "figure.walk")
                }
            
            HistoryListView()
                .tabItem {
                    Label("기록", systemImage: "clock.arrow.circlepath")
                }
        }
        .accentColor(.blue)
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}