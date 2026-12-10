import SwiftUI

/// The running training in two pages, like Apple's Workout app: the controls on the left, the
/// sets to log on the right, which opens first.
struct TrainingView: View {
    let state: TrainingState
    @State private var page = Page.sets

    private enum Page {
        case controls
        case sets
    }

    var body: some View {
        TabView(selection: $page) {
            TrainingControlsView(training: state.training)
                .tag(Page.controls)
            TrainingSetsView(state: state)
                .tag(Page.sets)
        }
        .tabViewStyle(.page)
    }
}
