import SwiftUI

/// A short burst of confetti falling from the top, played once when the view appears.
struct ConfettiView: View {
    private static let lifetime: TimeInterval = 3
    private static let colors: [Color] = [.red, .orange, .yellow, .green, .blue, .purple, .pink]

    private let pieces: [Piece]
    @State private var startedAt = Date.now

    init(count: Int = 90) {
        pieces = (0..<count).map { _ in Piece() }
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            let elapsed = timeline.date.timeIntervalSince(startedAt)
            Canvas { context, size in
                for piece in pieces {
                    draw(piece, at: elapsed, in: &context, size: size)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func draw(_ piece: Piece, at elapsed: TimeInterval, in context: inout GraphicsContext, size: CGSize) {
        let time = elapsed - piece.delay
        guard time > 0, time < Self.lifetime else { return }
        let progress = time / Self.lifetime
        let x = size.width * piece.startX + sin(time * piece.sway) * 24
        let y = -20 + (size.height + 40) * progress * piece.speed
        var piece_context = context
        piece_context.opacity = 1 - max(0, (progress - 0.7) / 0.3)
        piece_context.translateBy(x: x, y: y)
        piece_context.rotate(by: .radians(time * piece.spin))
        let rect = CGRect(x: -piece.size / 2, y: -piece.size / 4, width: piece.size, height: piece.size / 2)
        piece_context.fill(Path(rect), with: .color(piece.color))
    }

    private struct Piece {
        let startX = Double.random(in: 0...1)
        let delay = Double.random(in: 0...0.6)
        let speed = Double.random(in: 0.7...1.2)
        let sway = Double.random(in: 2...5)
        let spin = Double.random(in: -8...8)
        let size = Double.random(in: 8...14)
        let color = ConfettiView.colors.randomElement() ?? .white
    }
}
