import SwiftUI

/// Picks the friends to invite to a training that is being planned.
struct FriendSelectionPage: View {
    @Binding var selection: Set<String>

    var body: some View {
        FriendChecklist(selection: selection) { userID in
            selection.formSymmetricDifference([userID])
        }
        .navigationTitle("Invite Friends")
        .navigationBarTitleDisplayMode(.inline)
    }
}
