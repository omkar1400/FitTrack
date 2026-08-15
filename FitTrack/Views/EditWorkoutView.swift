import SwiftUI

struct EditWorkoutView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var viewModel: WorkoutViewModel

    @ObservedObject var workout: Workout

    @State private var name: String
    @State private var category: WorkoutCategory
    @State private var duration: Int
    @State private var intensity: WorkoutIntensity
    @State private var date: Date
    @State private var notes: String
    @State private var imageData: Data?
    @State private var latitude: Double?
    @State private var longitude: Double?
    @State private var validationMessage: String?

    init(workout: Workout) {
        self.workout = workout
        _name = State(initialValue: workout.displayName)
        _category = State(initialValue: WorkoutCategory(rawValue: workout.displayCategory) ?? .other)
        _duration = State(initialValue: Int(workout.duration))
        _intensity = State(initialValue: WorkoutIntensity(rawValue: workout.displayIntensity) ?? .moderate)
        _date = State(initialValue: workout.displayDate)
        _notes = State(initialValue: workout.notes ?? "")
        _imageData = State(initialValue: workout.imageData)
        _latitude = State(initialValue: workout.latitudeValue)
        _longitude = State(initialValue: workout.longitudeValue)
    }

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
        .navigationTitle("Edit Workout")
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button("Save") {
                    saveChanges()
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

    private func saveChanges() {
        let result = viewModel.editWorkout(
            workout,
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
