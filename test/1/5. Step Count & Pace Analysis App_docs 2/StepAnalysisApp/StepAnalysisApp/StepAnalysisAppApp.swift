//
//  StepAnalysisAppApp.swift
//  StepAnalysisApp
//
//  Created by 여강수 on 11/16/25.
//

import SwiftUI

@main
struct StepAnalysisAppApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
