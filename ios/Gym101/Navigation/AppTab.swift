import SwiftUI

/// A tab of the bottom tab bar. Each tab is defined in its own file next to its page.
struct AppTab: Identifiable {
    let id: String
    let title: String
    /// Line icon drawn on a 24 × 24 grid.
    let icon: Path
    let page: AnyView
}

extension AppTab {
    /// All tabs, in the order they appear in the tab bar.
    static var all: [AppTab] {
        [.today, .training, .nutrition, .health, .feed]
    }
}
