import PhotosUI
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct SettingsView: View {
    @AppStorage("profileName") private var profileName = ""
    @AppStorage("profileImageData") private var profileImageData = Data()
    @AppStorage("preferredUnits") private var preferredUnits = "Minutes"
    @AppStorage("defaultWorkoutCategory") private var defaultWorkoutCategory = WorkoutCategory.cardio.rawValue
    @AppStorage("sortPreference") private var sortPreference = "Newest First"
    @AppStorage("appearancePreference") private var appearancePreference = "System"

    @State private var selectedPhoto: PhotosPickerItem?

    private let unitOptions = ["Minutes", "Hours"]
    private let sortOptions = ["Newest First", "Oldest First", "Name", "Duration"]
    private let appearanceOptions = ["System", "Light", "Dark"]

    var body: some View {
        Form {
            Section("Profile") {
                HStack(spacing: 16) {
                    profileImage

                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label(profileImageData.isEmpty ? "Choose Photo" : "Change Photo", systemImage: "photo")
                    }
                }

                if !profileImageData.isEmpty {
                    Button(role: .destructive) {
                        profileImageData = Data()
                        selectedPhoto = nil
                    } label: {
                        Label("Remove Photo", systemImage: "trash")
                    }
                }

                TextField("Your Name", text: $profileName)
                    .textContentType(.name)
            }

            Section("Preferences") {
                Picker("Preferred Units", selection: $preferredUnits) {
                    ForEach(unitOptions, id: \.self) { option in
                        Text(option).tag(option)
                    }
                }

                Picker("Default Category", selection: $defaultWorkoutCategory) {
                    ForEach(WorkoutCategory.allCases) { category in
                        Label(category.rawValue, systemImage: category.symbolName)
                            .tag(category.rawValue)
                    }
                }

                Picker("Sort Workouts", selection: $sortPreference) {
                    ForEach(sortOptions, id: \.self) { option in
                        Text(option).tag(option)
                    }
                }
            }

            Section("Appearance") {
                Picker("Appearance", selection: $appearancePreference) {
                    ForEach(appearanceOptions, id: \.self) { option in
                        Text(option).tag(option)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("App Information") {
                WorkoutInfoRow(title: "App", value: "FitTrack", systemImage: "app")
                WorkoutInfoRow(title: "Version", value: "1.0", systemImage: "info.circle")
            }
        }
        .navigationTitle("Settings")
        .onChange(of: selectedPhoto) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    profileImageData = data
                }
            }
        }
    }

    @ViewBuilder
    private var profileImage: some View {
        #if canImport(UIKit)
        if let image = UIImage(data: profileImageData) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 72, height: 72)
                .clipShape(Circle())
                .accessibilityLabel("Profile photo")
        } else {
            Image(systemName: "person.crop.circle")
                .font(.system(size: 64))
                .foregroundStyle(.secondary)
                .accessibilityLabel("Profile photo placeholder")
        }
        #else
        Image(systemName: profileImageData.isEmpty ? "person.crop.circle" : "person.crop.circle.fill")
            .font(.system(size: 64))
            .foregroundStyle(.secondary)
            .accessibilityLabel(profileImageData.isEmpty ? "Profile photo placeholder" : "Profile photo")
        #endif
    }
}
