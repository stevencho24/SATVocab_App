//
//  FeatureFlags.swift
//  SAT Vocab App
//
//  Compile-time switches for features that exist in code but are not ready
//  for current users. Flip a flag to bring the feature back everywhere.
//

enum FeatureFlags {
    /// Prizes (coupon rewards) are hidden until local-business partnerships
    /// are in place: no Prizes tab, no prize button or countdown on the
    /// homepage banner. The streak itself stays visible.
    static let prizesEnabled = false
}
