import CoreGraphics

/// Which side of the body a figure shows.
enum BodyMapSide: CaseIterable {
    case front
    case back
}

/// A body part's area on a figure. `bodyPart` is the API value, e.g. "biceps".
struct BodyMapRegion {
    let bodyPart: String
    let path: CGPath
}

/// Shapes of the body map. Every figure is drawn on a 200 × 460 grid; shapes are defined for
/// the left half and mirrored to the right half.
enum BodyMapGeometry {
    static let size = CGSize(width: 200, height: 460)

    /// Outline of the whole body, including the head.
    static func silhouette() -> CGPath {
        let head = CGPath(ellipseIn: CGRect(x: 82, y: 10, width: 36, height: 44), transform: nil)
        let body = smoothClosedPath(mirroredOutline(bodyOutlineLeftHalf))
        return body.union(head)
    }

    /// The muscle areas of one side.
    static func regions(_ side: BodyMapSide) -> [BodyMapRegion] {
        let shapes = side == .front ? frontShapes : backShapes
        return shapes.map { bodyPart, halves in
            BodyMapRegion(bodyPart: bodyPart, path: mirroredPath(halves))
        }
    }

    // MARK: - Outline

    /// Left half of the body outline, from the neck down the outside, around the hand and
    /// foot, and up the inside of the leg to the crotch.
    private static let bodyOutlineLeftHalf: [CGPoint] = points([
        (92, 50), (90, 64), (78, 70), (62, 74), (50, 79), (43, 90), (40, 106), (38, 126),
        (36, 146), (31, 170), (27, 192), (25, 208), (21, 216), (17, 232), (19, 246), (25, 252),
        (31, 248), (34, 236), (35, 222), (38, 212), (43, 190), (48, 168), (52, 150), (55, 132),
        (60, 118), (63, 136), (64, 160), (66, 184), (64, 206), (60, 224), (58, 248), (60, 276),
        (63, 300), (65, 318), (64, 334), (61, 356), (63, 382), (66, 404), (68, 420), (66, 434),
        (62, 444), (66, 452), (80, 452), (84, 446), (83, 432), (84, 416), (86, 392), (87, 366),
        (88, 340), (89, 322), (91, 300), (94, 274), (97, 250), (100, 240),
    ])

    /// The full outline: the left half followed by its mirror image in reverse.
    private static func mirroredOutline(_ leftHalf: [CGPoint]) -> [CGPoint] {
        leftHalf + leftHalf.dropLast().reversed().map(mirrored)
    }

    // MARK: - Muscles

    private static let frontShapes: [(String, [Shape])] = [
        ("neck", [.smooth([(93, 56), (99, 57), (99, 74), (95, 72), (92, 64)])]),
        ("traps", [.smooth([(91, 60), (84, 68), (70, 73), (80, 75), (91, 70)])]),
        ("shoulders", [.smooth([(70, 76), (58, 76), (48, 83), (44, 96), (44, 110), (49, 114), (54, 104), (60, 92), (68, 84)])]),
        ("chest", [.smooth([(97, 80), (97, 118), (90, 124), (78, 124), (66, 118), (60, 108), (61, 96), (68, 86), (80, 80)])]),
        ("biceps", [.smooth([(55, 116), (49, 120), (45, 132), (44, 146), (47, 152), (52, 146), (55, 134), (57, 124)])]),
        ("forearms", [.smooth([(46, 158), (40, 168), (34, 186), (30, 204), (35, 207), (40, 192), (46, 176), (50, 164)])]),
        ("abs", [
            .rect(x: 87, y: 128, width: 10, height: 20),
            .rect(x: 87, y: 152, width: 10, height: 20),
            .rect(x: 87, y: 176, width: 10, height: 20),
            .rect(x: 88, y: 200, width: 9, height: 18),
        ]),
        ("obliques", [.smooth([(83, 128), (74, 128), (67, 142), (66, 166), (70, 190), (78, 206), (84, 204), (84, 176), (83, 150)])]),
        ("abductors", [.smooth([(66, 206), (61, 218), (59, 238), (62, 246), (66, 232), (70, 216)])]),
        ("quadriceps", [
            .smooth([(72, 226), (65, 240), (62, 262), (64, 290), (70, 310), (76, 312), (75, 285), (74, 255)]),
            .smooth([(80, 226), (78, 256), (79, 288), (80, 312), (87, 312), (90, 290), (91, 262), (88, 240)]),
        ]),
        ("adductors", [.smooth([(97, 244), (93, 250), (91, 264), (92, 282), (96, 264), (98, 254)])]),
        ("calves", [
            .smooth([(66, 336), (63, 352), (64, 378), (68, 400), (73, 396), (74, 372), (72, 350)]),
            .smooth([(85, 336), (88, 352), (87, 376), (83, 394), (80, 380), (80, 356)]),
        ]),
    ]

    private static let backShapes: [(String, [Shape])] = [
        ("neck", [.smooth([(92, 46), (98, 46), (98, 53), (94, 57), (90, 60), (91, 52)])]),
        ("traps", [.smooth([(97, 56), (90, 60), (80, 68), (66, 74), (78, 80), (88, 94), (94, 112), (97, 128)])]),
        ("shoulders", [.smooth([(68, 77), (57, 77), (47, 85), (44, 98), (46, 110), (52, 108), (58, 96), (66, 86)])]),
        ("upper_back", [.smooth([(76, 84), (66, 88), (60, 100), (63, 112), (74, 116), (84, 108), (86, 98)])]),
        ("lats", [.smooth([(84, 120), (70, 120), (63, 126), (63, 144), (67, 166), (74, 186), (84, 198), (89, 190), (90, 166), (89, 140)])]),
        ("lower_back", [.smooth([(97, 138), (93, 146), (92, 176), (93, 204), (97, 210)])]),
        ("triceps", [.smooth([(55, 116), (48, 120), (44, 134), (44, 148), (48, 154), (53, 146), (56, 130)])]),
        ("forearms", [.smooth([(46, 158), (40, 168), (34, 186), (30, 204), (35, 207), (40, 192), (46, 176), (50, 164)])]),
        ("abductors", [.smooth([(80, 206), (68, 208), (62, 218), (64, 226), (74, 218), (84, 212)])]),
        ("glutes", [.smooth([(97, 216), (84, 216), (70, 224), (65, 240), (70, 256), (84, 262), (97, 256)])]),
        ("hamstrings", [
            .smooth([(76, 266), (68, 274), (64, 292), (66, 312), (74, 320), (79, 300), (80, 280)]),
            .smooth([(84, 266), (84, 292), (83, 318), (88, 318), (90, 298), (90, 274)]),
        ]),
        ("adductors", [.smooth([(97, 264), (94, 268), (93, 288), (96, 298)])]),
        ("calves", [
            .smooth([(70, 330), (65, 346), (66, 370), (72, 390), (77, 386), (77, 360), (76, 338)]),
            .smooth([(80, 330), (80, 360), (81, 388), (86, 384), (88, 364), (87, 342), (84, 332)]),
        ]),
    ]

    // MARK: - Building paths

    /// A shape of the left half of a figure.
    private enum Shape {
        /// Smooth closed curve through the points.
        case smooth([(CGFloat, CGFloat)])
        /// Rectangle with rounded corners.
        case rect(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat)
    }

    /// The shapes together with their mirror images.
    private static func mirroredPath(_ shapes: [Shape]) -> CGPath {
        let path = CGMutablePath()
        for shape in shapes {
            let left = leftPath(shape)
            path.addPath(left)
            path.addPath(left, transform: mirrorTransform)
        }
        return path
    }

    private static func leftPath(_ shape: Shape) -> CGPath {
        switch shape {
        case .smooth(let coordinates):
            return smoothClosedPath(points(coordinates))
        case let .rect(x, y, width, height):
            return CGPath(roundedRect: CGRect(x: x, y: y, width: width, height: height), cornerWidth: 4, cornerHeight: 4, transform: nil)
        }
    }

    /// Closed Catmull-Rom curve through all points.
    private static func smoothClosedPath(_ points: [CGPoint]) -> CGPath {
        let path = CGMutablePath()
        let count = points.count
        path.move(to: points[0])
        for index in 0..<count {
            let previous = points[(index - 1 + count) % count]
            let start = points[index]
            let end = points[(index + 1) % count]
            let next = points[(index + 2) % count]
            let control1 = CGPoint(x: start.x + (end.x - previous.x) / 6, y: start.y + (end.y - previous.y) / 6)
            let control2 = CGPoint(x: end.x - (next.x - start.x) / 6, y: end.y - (next.y - start.y) / 6)
            path.addCurve(to: end, control1: control1, control2: control2)
        }
        path.closeSubpath()
        return path
    }

    private static let mirrorTransform = CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: size.width, ty: 0)

    private static func mirrored(_ point: CGPoint) -> CGPoint {
        point.applying(mirrorTransform)
    }

    private static func points(_ coordinates: [(CGFloat, CGFloat)]) -> [CGPoint] {
        coordinates.map { CGPoint(x: $0.0, y: $0.1) }
    }
}
