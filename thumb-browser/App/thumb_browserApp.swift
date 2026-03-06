//
//  thumb_browserApp.swift
//  thumb-browser
//
//  Created by Raphael Schroiff on 09.02.26.
//

import SwiftData
import SwiftUI

@main
struct thumb_browserApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [PersistentTab.self, PersistentActiveTab.self])
    }
}
