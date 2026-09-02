//
//  PromptStudioApp.swift
//  PromptStudio
//

import SwiftUI
import SwiftData

@main
struct PromptStudioApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([Prompt.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.light)
                .tint(Theme.burgundy)
        }
        .modelContainer(sharedModelContainer)
    }
}
