import MapKit
import SwiftUI

struct WorkoutLocationMapView: View {
    let latitude: Double?
    let longitude: Double?

    var body: some View {
        if let coordinate {
            Map(position: .constant(.region(region))) {
                Marker("Workout Location", coordinate: coordinate)
            }
            .frame(height: 220)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .accessibilityLabel("Saved workout location")
        } else {
            ContentUnavailableView(
                "No Location Saved",
                systemImage: "mappin.slash",
                description: Text("Add a location when editing this workout.")
            )
            .frame(maxWidth: .infinity, minHeight: 180)
        }
    }

    private var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else {
            return nil
        }

        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    private var region: MKCoordinateRegion {
        MKCoordinateRegion(
            center: coordinate ?? CLLocationCoordinate2D(latitude: 43.6532, longitude: -79.3832),
            span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
        )
    }
}
