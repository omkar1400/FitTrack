import MapKit
import SwiftUI

struct WorkoutLocationPicker: View {
    @Binding var latitude: Double?
    @Binding var longitude: Double?

    @State private var position: MapCameraPosition = .region(Self.defaultRegion)

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            MapReader { proxy in
                Map(position: $position) {
                    if let coordinate {
                        Marker("Workout Location", coordinate: coordinate)
                    }
                }
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .gesture(
                    SpatialTapGesture().onEnded { value in
                        guard let newCoordinate = proxy.convert(value.location, from: .local) else {
                            return
                        }

                        latitude = newCoordinate.latitude
                        longitude = newCoordinate.longitude
                        position = .region(Self.region(centeredOn: newCoordinate))
                    }
                )
                .accessibilityLabel("Tap the map to choose a workout location")
            }

            HStack {
                Label(locationText, systemImage: "mappin.and.ellipse")
                    .foregroundStyle(.secondary)

                Spacer()

                if coordinate != nil {
                    Button("Clear") {
                        latitude = nil
                        longitude = nil
                    }
                    .font(.subheadline)
                }
            }
        }
        .onAppear {
            if let coordinate {
                position = .region(Self.region(centeredOn: coordinate))
            }
        }
    }

    private var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else {
            return nil
        }

        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    private var locationText: String {
        guard let latitude, let longitude else {
            return "No location selected"
        }

        return String(format: "%.4f, %.4f", latitude, longitude)
    }

    private static let defaultRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 43.6532, longitude: -79.3832),
        span: MKCoordinateSpan(latitudeDelta: 0.25, longitudeDelta: 0.25)
    )

    private static func region(centeredOn coordinate: CLLocationCoordinate2D) -> MKCoordinateRegion {
        MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
        )
    }
}
