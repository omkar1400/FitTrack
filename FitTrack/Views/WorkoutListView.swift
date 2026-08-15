import CoreData
import SwiftUI

struct WorkoutListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var viewModel: WorkoutViewModel

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Workout.date, ascending: false)],
        animation: .default
    )
    private var workouts: FetchedResults<Workout>

    @AppStorage("sortPreference") private var sortPreference = "Newest First"
    @Namespace private var workoutNamespace
    @State private var deleteErrorMessage: String?

    var body: some View {
        List {
            ForEach(sortedWorkouts) { workout in
                NavigationLink {
                    WorkoutDetailView(workout: workout, namespace: workoutNamespace)
                } label: {
                    WorkoutRowView(workout: workout, namespace: workoutNamespace)
                }
            }
            .onDelete(perform: deleteWorkouts)
        }
        .overlay {
            if workouts.isEmpty {
                ContentUnavailableView(
                    "No Workouts",
                    systemImage: "figure.run",
                    description: Text("Tap the Add button to save your first workout.")
                )
            }
        }
        .navigationTitle("Workouts")
        .toolbar {
            ToolbarItem(placement: .automatic) {
                NavigationLink {
                    AddWorkoutView()
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add Workout")
            }
        }
        .alert("Delete Failed", isPresented: deleteAlertBinding) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(deleteErrorMessage ?? "The workout could not be deleted.")
        }
    }

    private var sortedWorkouts: [Workout] {
        let items = Array(workouts)

        switch sortPreference {
        case "Oldest First":
            return items.sorted { $0.displayDate < $1.displayDate }
        case "Name":
            return items.sorted { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending }
        case "Duration":
            return items.sorted { $0.duration > $1.duration }
        default:
            return items.sorted { $0.displayDate > $1.displayDate }
        }
    }

    private var deleteAlertBinding: Binding<Bool> {
        Binding(
            get: { deleteErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    deleteErrorMessage = nil
                }
            }
        )
    }

    private func deleteWorkouts(at offsets: IndexSet) {
        let workoutsToDelete = offsets.map { sortedWorkouts[$0] }
        let result = viewModel.delete(workoutsToDelete, in: viewContext)

        if case .failure(let message) = result {
            deleteErrorMessage = message
        }
    }
}
