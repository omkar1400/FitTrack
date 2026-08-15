import SwiftUI

struct AddWorkoutView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var viewModel: WorkoutViewModel
    @AppStorage("defaultWorkoutCategory") private var defaultCategoryRawValue = WorkoutCategory.cardio.rawValue

    @State private var name = ""
    @State private var category = WorkoutCategory.cardio
    @State private var duration = 30
    @State private var intensity = WorkoutIntensity.moderate
    @State private var date = Date()
    @State private var notes = ""
    @State private var imageData: Data?
    @State private var latitude: Double?
    @State private var longitude: Double?
    @State private var validationMessage: String?
    @State private var didApplyDefaultCategory = false

    var body: some View {
        Form {
            Section("Workout") {
                TextField("Workout Name", text: $name)

                Picker("Category", selection: $category) {
                    ForEach(WorkoutCategory.allCases) { category in
                        Label(category.rawValue, systemImage: category.symbolName)
                            .tag(category)
                    }
                }
            }

            Section("Details") {
                Stepper(value: $duration, in: 0...600, step: 5) {
                    Text("Duration: \(duration) minutes")
                }

                Picker("Intensity", selection: $intensity) {
                    ForEach(WorkoutIntensity.allCases) { intensity in
                        Text(intensity.rawValue).tag(intensity)
                    }
                }

                DatePicker("Date", selection: $date, displayedComponents: [.date, .hourAndMinute])
            }

            Section("Notes") {
                TextEditor(text: $notes)
                    .frame(minHeight: 120)
            }

            Section("Progress Photo") {
                WorkoutPhotoPicker(imageData: $imageData)
            }

            Section("Location") {
                WorkoutLocationPicker(latitude: $latitude, longitude: $longitude)
            }
        }
        .navigationTitle("Add Workout")
        .onAppear {
            if !didApplyDefaultCategory {
                category = WorkoutCategory(rawValue: defaultCategoryRawValue) ?? .cardio
                didApplyDefaultCategory = true
            }
        }
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button("Save") {
                    saveWorkout()
                }
            }
        }
        .alert("Validation Error", isPresented: validationAlertBinding) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(validationMessage ?? "Please check your workout details.")
        }
    }

    private var validationAlertBinding: Binding<Bool> {
        Binding(
            get: { validationMessage != nil },
            set: { isPresented in
                if !isPresented {
                    validationMessage = nil
                }
            }
        )
    }

    private func saveWorkout() {
        let result = viewModel.addWorkout(
            name: name,
            category: category,
            date: date,
            duration: duration,
            intensity: intensity,
            notes: notes,
            imageData: imageData,
            latitude: latitude,
            longitude: longitude,
            in: viewContext
        )

        switch result {
        case .success:
            dismiss()
        case .failure(let message):
            validationMessage = message
        }
    }
}
