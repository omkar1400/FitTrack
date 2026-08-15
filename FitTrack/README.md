# FitTrack

FitTrack is a SwiftUI iOS 17+ workout tracker. It saves workouts with Core Data and includes a dashboard, workout history, details, progress photos, map locations, insights, and settings.

# Main Features

- Dashboard with a live motivational quote and quick workout summary.
- Core Data workout list sorted by the saved user preference.
- Add, edit, delete, and view workouts.
- Form validation for empty names and invalid duration values.
- Optional progress photo selection with `PhotosPicker`.
- Optional workout location selection with MapKit.
- Workout detail screen with saved photo, saved map marker, expandable notes, edit, delete, and TXT export.
- Insights screen with Swift Charts using real saved workout data.
- Settings/Profile screen with `@AppStorage` preferences for name, profile photo, units, default category, sort order, and app appearance.
- Light, dark, and system appearance options.

# Platform and Frameworks

- Swift and SwiftUI
- iOS 17+
- Core Data
- URLSession with async/await
- MapKit
- PhotosUI
- Swift Charts

# Core Data

The app uses an `NSPersistentContainer` named `FitTrack`. The `Workout` entity stores:

- `id`: UUID
- `name`: String
- `category`: String
- `date`: Date
- `duration`: Int
- `intensity`: String
- `notes`: String
- `imageData`: optional Data
- `latitude`: optional Double
- `longitude`: optional Double

Lightweight migration is enabled so optional final-project fields can be added without intentionally deleting existing workout data.

# Networking API

The dashboard loads a random quote from the DummyJSON Quotes API:

`https://dummyjson.com/quotes/random`

The request uses `URLSession`, `async/await`, and `Codable`. While loading, the dashboard shows a progress indicator. If the request fails, the app displays a simple fallback tip and a Retry button.

API documentation: https://dummyjson.com/docs/quotes

# MapKit

The add and edit forms include a tappable map. Tapping the map saves latitude and longitude to Core Data. The detail screen displays a marker when a location exists and shows a friendly empty state when no location is saved.

#PhotosPicker

The add and edit forms include a `PhotosPicker` for an optional progress photo. The selected image data is saved in Core Data. The detail screen shows the saved photo when available and uses a placeholder when no photo exists or image data cannot be read.

# Swift Charts

The Insights screen reads saved workouts from Core Data and displays:

- Workout activity by week using total workout minutes.
- Workout category distribution.
- Total workouts, total minutes, and average duration.

Empty workout history is handled with a friendly empty state.

# AppStorage Preferences

Settings are saved with `@AppStorage`:

- Profile name
- Profile photo
- Preferred units
- Default workout category
- Workout sort preference
- Appearance preference

The appearance preference is applied at the app root.

# Project Structure

- `Models/`: Core Data model class and workout option enums.
- `Views/`: Dashboard, workout list, add/edit forms, detail, insights, settings, and row views.
- `ViewModels/`: Workout actions, quote loading state, and insights calculations.
- `Services/`: TXT export and quote networking.
- `Persistence/`: Core Data stack.
- `Components/`: Shared card styling, info rows, photo picker, and map views.

# How to Run

1. Open `FitTrack.xcodeproj` in Xcode.
2. Select an iOS 17+ simulator.
3. Build and run the `FitTrack` target.

# Known Limitations

- Workout locations are selected manually on a map; the app does not track live location.
- Progress photos are stored in Core Data for simplicity.
- Quote loading depends on network availability and falls back to local text if the API request fails.
