import SwiftUI

/// Picks the sport of the Training page, as a segmented control like in Apple's apps.
struct TrainingSportPicker: View {
    @Binding var selection: TrainingSport

    var body: some View {
        Picker("Sport", selection: $selection) {
            ForEach(TrainingSport.allCases) { sport in
                Text(sport.title).tag(sport)
            }
        }
        .pickerStyle(.segmented)
    }
}
