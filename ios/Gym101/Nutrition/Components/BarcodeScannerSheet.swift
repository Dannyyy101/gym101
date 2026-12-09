import SwiftUI

/// Scans a barcode and hands over the food that has it. A code without a food shows a message and
/// keeps scanning.
struct BarcodeScannerSheet: View {
    let onFound: (Components.Schemas.Food) -> Void
    @Environment(AuthSession.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @State private var isLookingUp = false
    @State private var message: String?

    var body: some View {
        ZStack(alignment: .bottom) {
            if BarcodeCamera.isAvailable {
                BarcodeCamera(onScan: lookUp)
                    .ignoresSafeArea()
            } else {
                unavailable
            }
            status
        }
        .background(AppColor.background.ignoresSafeArea())
        .overlay(alignment: .topTrailing) {
            IconButton(systemImage: "xmark", accessibilityLabel: "Close") { dismiss() }
                .padding(20)
        }
    }

    private var unavailable: some View {
        Text("The camera isn't available. Allow camera access for gym101 in Settings.")
            .font(.system(size: 15))
            .foregroundStyle(AppColor.textMuted)
            .multilineTextAlignment(.center)
            .padding(40)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder private var status: some View {
        if isLookingUp {
            ProgressView()
                .tint(AppColor.text)
                .padding(24)
        } else if let message {
            Text(message)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppColor.text)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(AppColor.surface, in: Capsule())
                .overlay(Capsule().stroke(AppColor.line, lineWidth: 1))
                .padding(.bottom, 40)
        }
    }

    private func lookUp(_ barcode: String) {
        guard !isLookingUp else { return }
        isLookingUp = true
        message = nil
        Task {
            defer { isLookingUp = false }
            let lookup = FoodBarcodeLookup(client: APIClientFactory.makeClient(tokenProvider: auth.tokenProvider))
            do {
                if let food = try await lookup.food(barcode: barcode) {
                    onFound(food)
                    dismiss()
                } else {
                    message = "No food found for \(barcode)."
                }
            } catch {
                message = "The lookup failed. Check your connection."
            }
        }
    }
}
