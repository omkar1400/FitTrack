import CoreData
import Foundation

@objc(Workout)
public class Workout: NSManagedObject {
}

extension Workout {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Workout> {
        NSFetchRequest<Workout>(entityName: "Workout")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var category: String?
    @NSManaged public var date: Date?
    @NSManaged public var duration: Int16
    @NSManaged public var imageData: Data?
    @NSManaged public var intensity: String?
    @NSManaged public var latitude: NSNumber?
    @NSManaged public var longitude: NSNumber?
    @NSManaged public var notes: String?
}

extension Workout: Identifiable {
    var displayName: String {
        sanitizedText(name, fallback: "Untitled Workout")
    }

    var displayCategory: String {
        sanitizedText(category, fallback: WorkoutCategory.other.rawValue)
    }

    var displayDate: Date {
        date ?? Date()
    }

    var displayIntensity: String {
        sanitizedText(intensity, fallback: WorkoutIntensity.moderate.rawValue)
    }

    var displayNotes: String {
        sanitizedText(notes, fallback: "No notes added.")
    }

    var durationText: String {
        "\(duration) min"
    }

    var animationID: String {
        id?.uuidString ?? objectID.uriRepresentation().absoluteString
    }

    var hasLocation: Bool {
        latitude != nil && longitude != nil
    }

    var latitudeValue: Double? {
        latitude?.doubleValue
    }

    var longitudeValue: Double? {
        longitude?.doubleValue
    }

    private func sanitizedText(_ text: String?, fallback: String) -> String {
        guard let text, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return fallback
        }
        return text
    }
}
