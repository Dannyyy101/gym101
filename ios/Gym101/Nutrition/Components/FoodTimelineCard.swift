import SwiftUI

/// The food tracked on the day, ordered by time.
struct FoodTimelineCard: View {
    let entries: [FoodEntryRecord]

    var body: some View {
        VStack(spacing: 12) {
            if entries.isEmpty {
                Text("Nothing tracked on this day")
                    .font(.system(size: 15))
                    .foregroundStyle(AppColor.textMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ForEach(entries) { entry in
                    if entry.id != entries.first?.id {
                        RowDivider()
                    }
                    FoodTimelineRow(entry: entry)
                }
            }
        }
        .card()
    }
}
