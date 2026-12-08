import SwiftUI

struct RunsPage: View {
    var body: some View {
        Text("Runs")
            .foregroundStyle(AppColor.text)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    RunsPage()
        .background(AppColor.background)
}
