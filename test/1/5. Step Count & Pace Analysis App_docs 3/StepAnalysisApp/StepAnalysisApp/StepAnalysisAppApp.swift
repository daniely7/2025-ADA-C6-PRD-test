//
//  StepAnalysisAppApp.swift
//  StepAnalysisApp
//
//  Created by 여강수 on 11/16/25.
//

import SwiftUI
import SwiftData

@main
struct StepAnalysisAppApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(DataContainer.shared.container)
    }
}
