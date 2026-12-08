import SwiftUI

/// A body map path, scaled from the 200 × 460 grid to the available space.
struct BodyMapShape: Shape {
    /// Stored as a SwiftUI `Path`, because `CGPath` isn't `Sendable` and `Shape` is.
    let gridPath: Path

    init(cgPath: CGPath) {
        gridPath = Path(cgPath)
    }

    func path(in rect: CGRect) -> Path {
        let grid = BodyMapGeometry.size
        let scale = CGAffineTransform(scaleX: rect.width / grid.width, y: rect.height / grid.height)
        return gridPath.applying(scale)
    }
}
