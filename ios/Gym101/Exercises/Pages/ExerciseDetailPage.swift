import SwiftData
import SwiftUI

/// One exercise: its setup, the body parts it works on the body map, and its instructions.
struct ExerciseDetailPage: View {
    let exercise: ExerciseRecord
    @Query private var categories: [CategoryRecord]
    @Environment(\.dismiss) private var dismiss
    @State private var isEditing = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                header
                if let details = exercise.details {
                    Text(details)
                        .font(.system(size: 15))
                        .foregroundStyle(AppColor.textMuted)
                }
                bodyPartsCard
                if let instructions = exercise.instructions {
                    instructionsCard(instructions)
                }
            }
            .padding(.vertical, 8)
        }
        .scrollIndicators(.hidden)
        .pageBackground()
        .navigationTitle(exercise.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { isEditing = true }
            }
        }
        .sheet(isPresented: $isEditing, onDismiss: leaveIfDeleted) {
            ExerciseFormPage(exercise: exercise)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(categoryName)
            HStack(spacing: 6) {
                Pill(Equipment.displayName(of: exercise.equipmentValue))
                Pill(TrackingType.displayName(of: exercise.trackingTypeValue))
                if exercise.unilateral {
                    Pill("Per Side")
                }
            }
        }
    }

    private var bodyPartsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel("Body Parts")
            BodyMapView(intensities: exercise.intensities)
                .frame(maxWidth: .infinity)
                .frame(height: 300)
            if exercise.bodyParts.isEmpty {
                Text("No body parts set.")
                    .font(.system(size: 14))
                    .foregroundStyle(AppColor.textMuted)
            } else {
                bodyPartRows
            }
        }
        .card()
    }

    private var bodyPartRows: some View {
        let loads = exercise.bodyParts.sorted { $0.intensity > $1.intensity }
        return VStack(spacing: 0) {
            ForEach(Array(loads.enumerated()), id: \.element.bodyPart) { index, load in
                if index > 0 {
                    RowDivider()
                }
                HStack {
                    Text(BodyPart.displayName(of: load.bodyPart))
                        .font(.system(size: 14))
                        .foregroundStyle(AppColor.text)
                    Spacer()
                    IntensityDots(intensity: load.intensity)
                }
                .padding(.vertical, 7)
            }
        }
    }

    private func instructionsCard(_ instructions: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel("Instructions")
            Text(instructions)
                .font(.system(size: 15))
                .foregroundStyle(AppColor.text)
        }
        .card()
    }

    private var categoryName: String {
        categories.first { $0.id == exercise.categoryID }?.name ?? "Unknown Category"
    }

    /// Goes back to the list when the exercise was deleted in the edit sheet.
    private func leaveIfDeleted() {
        if exercise.isDeleted || exercise.modelContext == nil || exercise.pendingChange == .delete {
            dismiss()
        }
    }
}
