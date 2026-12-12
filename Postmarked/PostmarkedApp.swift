//
//  PostmarkedApp.swift
//  Postmarked
//
//  Created by dingjiayuan on 2026/5/30.
//

import SwiftUI
import SwiftData

@main
struct PostmarkedApp: App {
    @StateObject private var themeManager = ThemeManager()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(themeManager)
                .preferredColorScheme(themeManager.current.colorScheme)
        }
        .modelContainer(for: Letter.self)
    }
}
