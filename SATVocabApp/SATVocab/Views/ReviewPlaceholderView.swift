//
//  ReviewPlaceholderView.swift
//  SAT Vocab App
//
//  Placeholder for the Review tab.
//

import SwiftUI

struct ReviewPlaceholderView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "Review",
                systemImage: "book.fill",
                description: Text("Review content coming soon.")
            )
            .navigationTitle("Review")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    ReviewPlaceholderView()
}
