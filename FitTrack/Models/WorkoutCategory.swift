import Foundation

enum WorkoutCategory: String, CaseIterable, Identifiable {
    case cardio = "Cardio"
    case strength = "Strength"
    case flexibility = "Flexibility"
    case other = "Other"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .cardio:
            return "heart.fill"
        case .strength:
            return "dumbbell.fill"
        case .flexibility:
            return "figure.cooldown"
        case .other:
            return "figure.mixed.cardio"
        }
    }

    static func symbolName(for category: String) -> String {
        WorkoutCategory(rawValue: category)?.symbolName ?? WorkoutCategory.other.symbolName
    }
}
