import CoreData
import Foundation

enum WorkoutActionResult {
    case success
    case failure(String)
}

enum WorkoutExportResult {
    case success(URL)
    case failure(String)
}

@MainActor
final class WorkoutViewModel: ObservableObject {
    private let exportService = WorkoutExportService()

    func fetchWorkouts(in context: NSManagedObjectContext) -> [Workout] {
        let request = Workout.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Workout.date, ascending: false)]

        do {
            return try context.fetch(request)
        } catch {
            print("Unable to fetch workouts: \(error.localizedDescription)")
            return []
        }
    }

    func addWorkout(
        name: String,
        category: WorkoutCategory,
        date: Date,
        duration: Int,
        intensity: WorkoutIntensity,
        notes: String,
        imageData: Data?,
        latitude: Double?,
        longitude: Double?,
        in context: NSManagedObjectContext
    ) -> WorkoutActionResult {
        if let validationMessage = validationMessage(name: name, duration: duration) {
            return .failure(validationMessage)
        }

        let workout = Workout(context: context)
        workout.id = UUID()
        applyValues(
            to: workout,
            name: name,
            category: category,
            date: date,
            duration: duration,
            intensity: intensity,
            notes: notes,
            imageData: imageData,
            latitude: latitude,
            longitude: longitude
        )

        return save(context: context)
    }

    func editWorkout(
        _ workout: Workout,
        name: String,
        category: WorkoutCategory,
        date: Date,
        duration: Int,
        intensity: WorkoutIntensity,
        notes: String,
        imageData: Data?,
        latitude: Double?,
        longitude: Double?,
        in context: NSManagedObjectContext
    ) -> WorkoutActionResult {
        if let validationMessage = validationMessage(name: name, duration: duration) {
            return .failure(validationMessage)
        }

        applyValues(
            to: workout,
            name: name,
            category: category,
            date: date,
            duration: duration,
            intensity: intensity,
            notes: notes,
            imageData: imageData,
            latitude: latitude,
            longitude: longitude
        )

        return save(context: context)
    }

    func delete(_ workout: Workout, in context: NSManagedObjectContext) -> WorkoutActionResult {
        context.delete(workout)
        return save(context: context)
    }

    func delete(_ workouts: [Workout], in context: NSManagedObjectContext) -> WorkoutActionResult {
        workouts.forEach(context.delete)
        return save(context: context)
    }

    func export(_ workout: Workout) -> WorkoutExportResult {
        do {
            let fileURL = try exportService.export(workout: workout)
            return .success(fileURL)
        } catch {
            return .failure(error.localizedDescription)
        }
    }

    private func validationMessage(name: String, duration: Int) -> String? {
        if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "Workout name cannot be empty."
        }

        if duration <= 0 {
            return "Duration must be greater than zero."
        }

        return nil
    }

    private func applyValues(
        to workout: Workout,
        name: String,
        category: WorkoutCategory,
        date: Date,
        duration: Int,
        intensity: WorkoutIntensity,
        notes: String,
        imageData: Data?,
        latitude: Double?,
        longitude: Double?
    ) {
        workout.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        workout.category = category.rawValue
        workout.date = date
        workout.duration = Int16(duration)
        workout.intensity = intensity.rawValue
        workout.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        workout.imageData = imageData
        workout.latitude = latitude.map(NSNumber.init(value:))
        workout.longitude = longitude.map(NSNumber.init(value:))
    }

    private func save(context: NSManagedObjectContext) -> WorkoutActionResult {
        guard context.hasChanges else {
            return .success
        }

        do {
            try context.save()
            return .success
        } catch {
            context.rollback()
            return .failure("Unable to save workout. Please try again.")
        }
    }
}
