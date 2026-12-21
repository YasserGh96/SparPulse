//
//  SparPulseApp.swift
//  SparPulse
//
//  Created by Yasser Ghannam on 06.12.26.
//

import SwiftUI
import SwiftData

@main
struct SparPulseApp: App {
    @State private var dependencies: DependencyContainer?
    @State private var failed = false

    var body: some Scene {
        WindowGroup {
            if let dependencies {
                ContentView(dependencies: dependencies)
                    .modelContainer(dependencies.modelContainer)
            } else if failed {
                ContentUnavailableView {
                    Label("Couldn’t open your data", systemImage: "externaldrive.badge.exclamationmark")
                } description: {
                    Text("Check your available storage and try again. Your data hasn’t been reset.")
                } actions: {
                    Button("Try again") { openStore() }
                }
            } else {
                ProgressView("Opening SparPulse…").task { openStore() }
            }
        }
    }

    private func openStore() {
        do {
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("-emptyTestStore") {
                dependencies = try .emptyTestStore()
                return
            }
            #endif
            dependencies = try .live()
        } catch {
            failed = true
        }
    }
}
