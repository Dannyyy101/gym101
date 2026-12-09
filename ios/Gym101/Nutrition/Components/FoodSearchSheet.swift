import SwiftUI

/// Search for a food to track. Picking a result opens the amount page; saving closes the sheet.
struct FoodSearchSheet: View {
    let day: Date
    @Environment(AuthSession.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var phase = FoodSearchResults.Phase.idle
    @State private var path: [Components.Schemas.Food] = []
    @State private var isScannerShown = false

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 16) {
                    searchField
                    FoodSearchResults(phase: phase)
                }
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .contentMargins(.horizontal, 20, for: .scrollContent)
            .pageBackground()
            .navigationTitle("Add food")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Components.Schemas.Food.self) { food in
                FoodAmountPage(food: food, day: day) { dismiss() }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .task(id: query) { await search() }
        }
        .fullScreenCover(isPresented: $isScannerShown) {
            BarcodeScannerSheet { food in path.append(food) }
        }
        .tint(AppColor.text)
        .presentationDragIndicator(.visible)
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppColor.textMuted)
            FormTextField(placeholder: "Search foods", text: $query)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
            Button { isScannerShown = true } label: {
                Image(systemName: "barcode.viewfinder")
                    .font(.system(size: 20))
                    .foregroundStyle(AppColor.text)
            }
            .accessibilityLabel("Scan barcode")
        }
        .padding(.horizontal, 14)
        .frame(height: 44)
        .background(AppColor.surface, in: Capsule())
        .overlay(Capsule().stroke(AppColor.line, lineWidth: 1))
    }

    /// Searches after the user paused typing. A newer query cancels this task.
    private func search() async {
        let text = query.trimmingCharacters(in: .whitespaces)
        guard text.count >= FoodSearcher.minimumQueryLength else {
            phase = .idle
            return
        }
        phase = .loading
        do {
            try await Task.sleep(for: .milliseconds(350))
            let searcher = FoodSearcher(client: APIClientFactory.makeClient(tokenProvider: auth.tokenProvider))
            phase = .loaded(try await searcher.search(text))
        } catch is CancellationError {
            return
        } catch {
            phase = .failed
        }
    }
}
