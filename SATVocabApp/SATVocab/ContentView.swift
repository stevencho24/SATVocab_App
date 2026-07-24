//
//  ContentView.swift
//  SAT Vocab App
//
//  Root: tab bar (Home, Prizes, Review, Me). Progress is shared via environment.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var progress = UserProgress()
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {
            HomepageView()
                .tabItem {
                    Label("Home", systemImage: selection == 0 ? "house.fill" : "house")
                }
                .tag(0)
            PrizesTabView()
                .tabItem {
                    Label("Prizes", systemImage: selection == 1 ? "gift.fill" : "gift")
                }
                .tag(1)
            ReviewTabView()
                .tabItem {
                    Label("Review", systemImage: selection == 2 ? "book.fill" : "book")
                }
                .tag(2)
            MeView(progress: progress)
                .tabItem {
                    Label("Me", systemImage: selection == 3 ? "person.circle.fill" : "person.circle")
                }
                .tag(3)
        }
        .tint(AppColor.brand)
        .environmentObject(progress)
    }
}

#Preview {
    ContentView()
}
