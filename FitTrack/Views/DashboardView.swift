import CoreData
import SwiftUI

struct DashboardView: View {
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Workout.date, ascending: false)],
        animation: .default
    )
    private var workouts: FetchedResults<Workout>

    @StateObject private var quoteViewModel = QuoteViewModel()
    @StateObject private var insightsViewModel = InsightsViewModel()
    @AppStorage("profileName") private var profileName = ""
    @AppStorage("preferredUnits") private var preferredUnits = "Minutes"

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(welcomeMessage)
                        .foregroundStyle(.secondary)
                }

                quoteSection
                summarySection
                navigationSection
            }
            .navigationTitle("FitTrack")
            .task {
                if quoteViewModel.quoteText == "A short walk today still counts as progress." {
                    await quoteViewModel.loadQuote()
                }
            }
        }
    }

    private var quoteSection: some View {
        Section("Daily Tip") {
            if quoteViewModel.isLoading {
                ProgressView()
                    .transition(.opacity.combined(with: .scale))
            } else {
                Text(quoteViewModel.quoteText)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }

            if quoteViewModel.didFail {
                Button("Retry") {
                    Task {
                        await quoteViewModel.loadQuote()
                    }
                }
                .buttonStyle(.bordered)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: quoteViewModel.isLoading)
    }

    private var summarySection: some View {
        let summary = insightsViewModel.summary(for: Array(workouts))

        return Section("Quick Summary") {
            WorkoutInfoRow(
                title: "Workouts",
                value: "\(summary.totalWorkouts)",
                systemImage: "figure.run"
            )

            WorkoutInfoRow(
                title: preferredUnits,
                value: formattedMinutes(summary.totalMinutes),
                systemImage: "clock"
            )
        }
    }

    private var navigationSection: some View {
        Section("Open") {
            NavigationLink {
                WorkoutListView()
            } label: {
                Label("Workouts", systemImage: "list.bullet")
            }

            NavigationLink {
                InsightsView()
            } label: {
                Label("Insights", systemImage: "chart.bar.xaxis")
            }

            NavigationLink {
                SettingsView()
            } label: {
                Label("Settings", systemImage: "gearshape")
            }
        }
    }

    private var welcomeMessage: String {
        let trimmedName = profileName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedName.isEmpty ? "Welcome back. Keep your workouts moving." : "Welcome back, \(trimmedName)."
    }

    private func formattedMinutes(_ minutes: Int) -> String {
        if preferredUnits == "Hours" {
            return String(format: "%.1f", Double(minutes) / 60)
        }

        return "\(minutes)"
    }
}
