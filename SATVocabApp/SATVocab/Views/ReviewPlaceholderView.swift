//
//  ReviewPlaceholderView.swift
//  SAT Vocab App
//
//  Placeholder for the Review tab.
//

import SwiftUI

// NOTE: unused placeholder; ReviewTabView is the live Review tab.
struct ReviewPlaceholderView: View {
    var body: some View {
        NavigationStack {
            EmptyState(
                title: "Review",
                systemImage: "book.closed",
                message: "Review content coming soon."
            )
            .navigationTitle("Review")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    ReviewPlaceholderView()
}
