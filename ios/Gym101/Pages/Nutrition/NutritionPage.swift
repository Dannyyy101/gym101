import SwiftUI

struct NutritionPage: View {
    var body: some View {
        Text("Nutrition")
            .foregroundStyle(AppColor.text)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    NutritionPage()
        .background(AppColor.background)
}
