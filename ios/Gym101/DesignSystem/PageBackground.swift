import SwiftUI

extension View {
    /// Fills the whole screen behind the view with the app background.
    func pageBackground() -> some View {
        background(AppColor.background.ignoresSafeArea())
    }
}
