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
    private let dependencies: DependencyContainer

    init() {
        do {
            dependencies = try .live()
        } catch {
            fatalError("Could not initialize SparPulse: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView(dependencies: dependencies)
        }
        .modelContainer(dependencies.modelContainer)
    }
}
