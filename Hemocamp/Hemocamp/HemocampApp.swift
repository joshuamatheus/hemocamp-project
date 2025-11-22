//
//  HemocampApp.swift
//  Hemocamp
//
//  Created by Antonio Marcos on 21/08/23.
//

import SwiftUI

@main
struct HemocampApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
