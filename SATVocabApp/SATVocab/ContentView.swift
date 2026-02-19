//
//  ContentView.swift
//  SAT Vocab App
//
//  Root: tab bar (Home, Prizes, Review, Me). Progress is shared via environment.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var progress = UserProgress()

    var body: some View {
        TabView {
            HomepageView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            PrizesTabView()
                .tabItem {
                    Label("Prizes", systemImage: "gift.fill")
                }
            ReviewPlaceholderView()
                .tabItem {
                    Label("Review", systemImage: "book.fill")
                }
            MeView(progress: progress)
                .tabItem {
                    Label("Me", systemImage: "person.circle.fill")
                }
        }
        .environmentObject(progress)
    }
}

#Preview {
    ContentView()
}
