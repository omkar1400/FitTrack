import Foundation

enum WorkoutExportError: LocalizedError {
    case documentsDirectoryUnavailable
    case writeFailed

    var errorDescription: String? {
        switch self {
        case .documentsDirectoryUnavailable:
            return "The Documents directory could not be found."
        case .writeFailed:
            return "The workout file could not be saved."
        }
    }
}

struct WorkoutExportService {
    func export(workout: Workout) throws -> URL {
        guard let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            throw WorkoutExportError.documentsDirectoryUnavailable
        }

        let fileName = "\(sanitizedFileName(from: workout.displayName))_\(Self.fileDateFormatter.string(from: workout.displayDate)).txt"
        let fileURL = documentsURL.appendingPathComponent(fileName)
        let fileContents = textContents(for: workout)

        do {
            try fileContents.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            throw WorkoutExportError.writeFailed
        }
    }

    private func textContents(for workout: Workout) -> String {
        """
        FitTrack Workout

        Name: \(workout.displayName)
        Category: \(workout.displayCategory)
        Date: \(Self.readableDateFormatter.string(from: workout.displayDate))
        Duration: \(workout.duration) minutes
        Intensity: \(workout.displayIntensity)
        Notes: \(workout.displayNotes)
        Location: \(locationText(for: workout))
        """
    }

    private func locationText(for workout: Workout) -> String {
        guard let latitude = workout.latitudeValue,
              let longitude = workout.longitudeValue else {
            return "No location saved"
        }

        return String(format: "%.4f, %.4f", latitude, longitude)
    }

    private func sanitizedFileName(from name: String) -> String {
        let invalidCharacters = CharacterSet(charactersIn: "/\\?%*|\"<>:")
        let parts = name.components(separatedBy: invalidCharacters)
        let cleanedName = parts.joined(separator: "-").trimmingCharacters(in: .whitespacesAndNewlines)
        return cleanedName.isEmpty ? "Workout" : cleanedName
    }

    private static let fileDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    private static let readableDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}
