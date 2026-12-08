import SwiftUI

struct TrainingPage: View {
    var body: some View {
        Text("Training")
            .foregroundStyle(AppColor.text)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    TrainingPage()
        .background(AppColor.background)
}
