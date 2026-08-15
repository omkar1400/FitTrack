import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    static let preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let viewContext = controller.container.viewContext

        let sampleWorkout = Workout(context: viewContext)
        sampleWorkout.id = UUID()
        sampleWorkout.name = "Morning Run"
        sampleWorkout.category = WorkoutCategory.cardio.rawValue
        sampleWorkout.date = Date()
        sampleWorkout.duration = 30
        sampleWorkout.intensity = WorkoutIntensity.moderate.rawValue
        sampleWorkout.notes = "Comfortable pace around the neighborhood."
        sampleWorkout.imageData = nil
        sampleWorkout.latitude = nil
        sampleWorkout.longitude = nil

        try? viewContext.save()
        return controller
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "FitTrack")

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        container.persistentStoreDescriptions.forEach { description in
            description.shouldMigrateStoreAutomatically = true
            description.shouldInferMappingModelAutomatically = true
        }

        container.loadPersistentStores { _, error in
            if let error {
                // Keep the app from force-crashing while still making persistence issues visible.
                print("Core Data failed to load: \(error.localizedDescription)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
}
