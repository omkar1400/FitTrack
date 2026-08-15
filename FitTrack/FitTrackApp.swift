import SwiftUI

@main
struct FitTrackApp: App {
    private let persistenceController = PersistenceController.shared
    @StateObject private var workoutViewModel = WorkoutViewModel()
    @AppStorage("appearancePreference") private var appearancePreference = "System"

    var body: some Scene {
        WindowGroup {
            DashboardView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(workoutViewModel)
                .preferredColorScheme(colorScheme)
        }
    }

    private var colorScheme: ColorScheme? {
        switch appearancePreference {
        case "Light":
            return .light
        case "Dark":
            return .dark
        default:
            return nil
        }
    }
}
