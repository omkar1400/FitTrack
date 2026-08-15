import Charts
import CoreData
import SwiftUI

struct InsightsView: View {
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Workout.date, ascending: true)],
        animation: .default
    )
    private var workouts: FetchedResults<Workout>

    @StateObject private var viewModel = InsightsViewModel()
    @AppStorage("preferredUnits") private var preferredUnits = "Minutes"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if workouts.isEmpty {
                    ContentUnavailableView(
                        "No Insights Yet",
                        systemImage: "chart.bar",
                        description: Text("Add workouts to see charts and statistics.")
                    )
                    .frame(maxWidth: .infinity, minHeight: 320)
                } else {
                    statsSection
                    weeklyChart
                    categoryChart
                }
            }
            .padding()
        }
        .navigationTitle("Insights")
    }

    private var statsSection: some View {
        let summary = viewModel.summary(for: Array(workouts))

        return VStack(alignment: .leading, spacing: 12) {
            Text("Stats")
                .font(.headline)

            WorkoutInfoRow(title: "Total Workouts", value: "\(summary.totalWorkouts)", systemImage: "number")
            Divider()
            WorkoutInfoRow(title: "Total Time", value: formattedDuration(summary.totalMinutes), systemImage: "clock")
            Divider()
            WorkoutInfoRow(title: "Average Duration", value: formattedDuration(summary.averageDuration), systemImage: "chart.line.uptrend.xyaxis")
        }
        .workoutCard()
    }

    private var weeklyChart: some View {
        let totals = viewModel.weeklyTotals(for: Array(workouts))

        return VStack(alignment: .leading, spacing: 12) {
            Text("Workout Activity")
                .font(.headline)

            Chart(totals) { total in
                BarMark(
                    x: .value("Week", total.weekStart, unit: .weekOfYear),
                    y: .value("Minutes", total.minutes)
                )
                .foregroundStyle(.tint)
            }
            .frame(height: 220)
            .chartYAxisLabel("Minutes")
            .accessibilityLabel("Bar chart of workout minutes by week")
        }
        .workoutCard()
    }

    private var categoryChart: some View {
        let totals = viewModel.categoryTotals(for: Array(workouts))

        return VStack(alignment: .leading, spacing: 12) {
            Text("Workout Categories")
                .font(.headline)

            Chart(totals) { total in
                SectorMark(
                    angle: .value("Workouts", total.count),
                    innerRadius: .ratio(0.55)
                )
                .foregroundStyle(by: .value("Category", total.category))
            }
            .frame(height: 240)
            .accessibilityLabel("Chart of workout category distribution")
        }
        .workoutCard()
    }

    private func formattedDuration(_ minutes: Int) -> String {
        if preferredUnits == "Hours" {
            return String(format: "%.1f hours", Double(minutes) / 60)
        }

        return "\(minutes) minutes"
    }
}
