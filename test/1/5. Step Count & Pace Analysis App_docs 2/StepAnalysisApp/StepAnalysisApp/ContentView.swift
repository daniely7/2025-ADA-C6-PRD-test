//
//  ContentView.swift
//  StepAnalysisApp
//
//  Created by 여강수 on 11/16/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        HomeView()
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
