import PhotosUI
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct WorkoutPhotoPicker: View {
    @Binding var imageData: Data?
    @State private var selectedItem: PhotosPickerItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            photoPreview

            HStack {
                PhotosPicker(selection: $selectedItem, matching: .images) {
                    Label(imageData == nil ? "Choose Photo" : "Change Photo", systemImage: "photo")
                }

                if imageData != nil {
                    Button(role: .destructive) {
                        imageData = nil
                        selectedItem = nil
                    } label: {
                        Label("Remove", systemImage: "trash")
                    }
                }
            }
            .font(.subheadline)
        }
        .onChange(of: selectedItem) { _, newItem in
            Task {
                imageData = try? await newItem?.loadTransferable(type: Data.self)
            }
        }
    }

    @ViewBuilder
    private var photoPreview: some View {
        #if canImport(UIKit)
        if let imageData, let image = UIImage(data: imageData) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, minHeight: 180, maxHeight: 220)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .accessibilityLabel("Selected workout photo")
        } else {
            Label("No photo selected", systemImage: "photo")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, minHeight: 120)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .accessibilityLabel("No workout photo selected")
        }
        #else
        Label(imageData == nil ? "No photo selected" : "Photo selected", systemImage: "photo")
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, minHeight: 120)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .accessibilityLabel(imageData == nil ? "No workout photo selected" : "Workout photo selected")
        #endif
    }
}
