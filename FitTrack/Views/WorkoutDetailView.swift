import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct WorkoutDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var viewModel: WorkoutViewModel

    @ObservedObject var workout: Workout
    var namespace: Namespace.ID?
    @AppStorage("preferredUnits") private var preferredUnits = "Minutes"

    @State private var isShowingDeleteConfirmation = false
    @State private var isNotesExpanded = true
    @State private var exportAlert: ExportAlert?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    Label(workout.displayCategory, systemImage: WorkoutCategory.symbolName(for: workout.displayCategory))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.tint)

                    titleText
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .workoutCard()

                VStack(alignment: .leading, spacing: 8) {
                    Text("Progress Photo")
                        .font(.headline)

                    workoutImage
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .workoutCard()

                VStack(spacing: 12) {
                    WorkoutInfoRow(
                        title: "Date",
                        value: workout.displayDate.formatted(date: .abbreviated, time: .shortened),
                        systemImage: "calendar"
                    )

                    Divider()

                    WorkoutInfoRow(
                        title: "Duration",
                        value: durationText,
                        systemImage: "clock"
                    )

                    Divider()

                    WorkoutInfoRow(
                        title: "Intensity",
                        value: workout.displayIntensity,
                        systemImage: "gauge.with.dots.needle.50percent"
                    )
                }
                .workoutCard()

                VStack(alignment: .leading, spacing: 8) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            isNotesExpanded.toggle()
                        }
                    } label: {
                        HStack {
                            Text("Notes")
                                .font(.headline)

                            Spacer()

                            Image(systemName: isNotesExpanded ? "chevron.up" : "chevron.down")
                                .accessibilityHidden(true)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isNotesExpanded ? "Collapse notes" : "Expand notes")

                    if isNotesExpanded {
                        Text(workout.displayNotes)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .workoutCard()

                VStack(alignment: .leading, spacing: 8) {
                    Text("Location")
                        .font(.headline)

                    WorkoutLocationMapView(
                        latitude: workout.latitudeValue,
                        longitude: workout.longitudeValue
                    )
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .workoutCard()

                Button {
                    exportWorkout()
                } label: {
                    Label("Export Text File", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

                Button(role: .destructive) {
                    isShowingDeleteConfirmation = true
                } label: {
                    Label("Delete Workout", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            .padding()
        }
        .navigationTitle("Workout Detail")
        .toolbar {
            ToolbarItem(placement: .automatic) {
                NavigationLink {
                    EditWorkoutView(workout: workout)
                } label: {
                    Text("Edit")
                }
            }
        }
        .confirmationDialog(
            "Delete this workout?",
            isPresented: $isShowingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Workout", role: .destructive) {
                deleteWorkout()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This action cannot be undone.")
        }
        .alert(item: $exportAlert) { alert in
            Alert(
                title: Text(alert.title),
                message: Text(alert.message),
                dismissButton: .default(Text("OK"))
            )
        }
    }

    @ViewBuilder
    private var titleText: some View {
        if let namespace {
            Text(workout.displayName)
                .font(.largeTitle.bold())
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
                .matchedGeometryEffect(id: workout.animationID, in: namespace)
        } else {
            Text(workout.displayName)
                .font(.largeTitle.bold())
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var workoutImage: some View {
        #if canImport(UIKit)
        if let imageData = workout.imageData, let image = UIImage(data: imageData) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, minHeight: 220, maxHeight: 260)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .accessibilityLabel("Workout progress photo")
        } else {
            Label("No photo saved", systemImage: "photo")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, minHeight: 140)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .accessibilityLabel("No workout photo saved")
        }
        #else
        Label(workout.imageData == nil ? "No photo saved" : "Photo saved", systemImage: "photo")
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, minHeight: 140)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .accessibilityLabel(workout.imageData == nil ? "No workout photo saved" : "Workout photo saved")
        #endif
    }

    private var durationText: String {
        if preferredUnits == "Hours" {
            return String(format: "%.1f hours", Double(workout.duration) / 60)
        }

        return "\(workout.duration) minutes"
    }

    private func exportWorkout() {
        let result = viewModel.export(workout)

        switch result {
        case .success(let fileURL):
            exportAlert = ExportAlert(
                title: "Export Successful",
                message: "Saved to Documents as \(fileURL.lastPathComponent)."
            )
        case .failure(let message):
            exportAlert = ExportAlert(title: "Export Failed", message: message)
        }
    }

    private func deleteWorkout() {
        let result = viewModel.delete(workout, in: viewContext)

        switch result {
        case .success:
            dismiss()
        case .failure(let message):
            exportAlert = ExportAlert(title: "Delete Failed", message: message)
        }
    }
}

private struct ExportAlert: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}
