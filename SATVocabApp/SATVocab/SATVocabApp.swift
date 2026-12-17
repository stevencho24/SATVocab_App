//
//  SATVocabApp.swift
//  SAT Vocab App
//

import SwiftUI

@main
struct SATVocabApp: App {
    init() {
        Analytics.setup()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
