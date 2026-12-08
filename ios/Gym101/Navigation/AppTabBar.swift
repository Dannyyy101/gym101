import SwiftUI

/// Bottom tab bar: line icon above a label, the selected tab in the accent color.
struct AppTabBar: View {
    let tabs: [AppTab]
    @Binding var selection: AppTab.ID

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(AppColor.line)
                .frame(height: 1)

            HStack(spacing: 0) {
                ForEach(tabs) { tab in
                    item(for: tab)
                }
            }
            .padding(.top, 10)
            .padding(.bottom, 14)
        }
    }

    private func item(for tab: AppTab) -> some View {
        let isSelected = tab.id == selection

        return Button {
            selection = tab.id
        } label: {
            VStack(spacing: 3) {
                TabIcon(icon: tab.icon)
                    .stroke(style: StrokeStyle(lineWidth: 2 * 22 / 24, lineCap: .round, lineJoin: .round))
                    .frame(width: 22, height: 22)
                Text(tab.title)
                    .font(.system(size: 11, weight: isSelected ? .semibold : .medium))
            }
            .foregroundStyle(isSelected ? AppColor.accent : AppColor.textMuted)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Scales a tab icon from its 24 × 24 grid to the available space.
private struct TabIcon: Shape {
    let icon: Path

    func path(in rect: CGRect) -> Path {
        icon.applying(CGAffineTransform(scaleX: rect.width / 24, y: rect.height / 24))
    }
}
