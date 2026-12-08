import SwiftUI

/// Front and back of a body. Body parts are colored by intensity (1–5). If `onTap` is set,
/// tapping a body part calls it with the body part's API value.
struct BodyMapView: View {
    let intensities: [String: Int]
    var selectedBodyPart: String? = nil
    var onTap: ((String) -> Void)? = nil

    var body: some View {
        HStack(spacing: 16) {
            ForEach(BodyMapSide.allCases, id: \.self) { side in
                figure(side)
            }
        }
    }

    private func figure(_ side: BodyMapSide) -> some View {
        ZStack {
            BodyMapShape(cgPath: BodyMapPaths.silhouette)
                .fill(AppColor.line)
            ForEach(BodyMapPaths.regions(side), id: \.bodyPart) { region in
                muscle(region)
            }
        }
        .aspectRatio(BodyMapGeometry.size.width / BodyMapGeometry.size.height, contentMode: .fit)
    }

    private func muscle(_ region: BodyMapRegion) -> some View {
        let shape = BodyMapShape(cgPath: region.path)
        let isSelected = region.bodyPart == selectedBodyPart
        return shape
            .fill(AppColor.textMuted.opacity(0.22))
            .overlay(shape.fill(AppColor.accent.opacity(accentOpacity(region.bodyPart))))
            .overlay(shape.stroke(isSelected ? AppColor.text : .clear, lineWidth: 1.5))
            .contentShape(shape)
            .onTapGesture { onTap?(region.bodyPart) }
            .allowsHitTesting(onTap != nil)
            .accessibilityLabel(BodyPart.displayName(of: region.bodyPart))
    }

    /// 0 for body parts that aren't worked, rising to fully opaque at intensity 5.
    private func accentOpacity(_ bodyPart: String) -> Double {
        guard let intensity = intensities[bodyPart] else { return 0 }
        return 0.2 + 0.16 * Double(intensity)
    }
}

/// The body map paths, built once.
private enum BodyMapPaths {
    static let silhouette = BodyMapGeometry.silhouette()
    static let front = BodyMapGeometry.regions(.front)
    static let back = BodyMapGeometry.regions(.back)

    static func regions(_ side: BodyMapSide) -> [BodyMapRegion] {
        side == .front ? front : back
    }
}
