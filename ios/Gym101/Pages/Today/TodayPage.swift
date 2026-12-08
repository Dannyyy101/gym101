import SwiftUI

struct TodayPage: View {
    var body: some View {
        Text("Today")
            .foregroundStyle(AppColor.text)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    TodayPage()
        .background(AppColor.background)
}
