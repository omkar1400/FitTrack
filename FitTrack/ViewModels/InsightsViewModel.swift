import Foundation

struct WorkoutSummary {
    let totalWorkouts: Int
    let totalMinutes: Int
    let averageDuration: Int
}

struct WeeklyWorkoutTotal: Identifiable {
    let weekStart: Date
    let minutes: Int

    var id: Date { weekStart }
}

struct CategoryWorkoutTotal: Identifiable {
    let category: String
    let count: Int

    var id: String { category }
}

@MainActor
final class InsightsViewModel: ObservableObject {
    func summary(for workouts: [Workout]) -> WorkoutSummary {
        let totalMinutes = workouts.reduce(0) { $0 + Int($1.duration) }
        let averageDuration = workouts.isEmpty ? 0 : totalMinutes / workouts.count

        return WorkoutSummary(
            totalWorkouts: workouts.count,
            totalMinutes: totalMinutes,
            averageDuration: averageDuration
        )
    }

    func weeklyTotals(for workouts: [Workout]) -> [WeeklyWorkoutTotal] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: workouts) { workout in
            calendar.dateInterval(of: .weekOfYear, for: workout.displayDate)?.start ?? workout.displayDate
        }

        return grouped.map { weekStart, workouts in
            WeeklyWorkoutTotal(
                weekStart: weekStart,
                minutes: workouts.reduce(0) { $0 + Int($1.duration) }
            )
        }
        .sorted { $0.weekStart < $1.weekStart }
    }

    func categoryTotals(for workouts: [Workout]) -> [CategoryWorkoutTotal] {
        WorkoutCategory.allCases.map { category in
            let count = workouts.filter { $0.displayCategory == category.rawValue }.count
            return CategoryWorkoutTotal(category: category.rawValue, count: count)
        }
        .filter { $0.count > 0 }
    }
}
