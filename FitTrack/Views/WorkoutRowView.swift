import SwiftUI

struct WorkoutRowView: View {
    let workout: Workout
    var namespace: Namespace.ID?
    @AppStorage("preferredUnits") private var preferredUnits = "Minutes"

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: WorkoutCategory.symbolName(for: workout.displayCategory))
                .font(.title3)
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(.tint, in: RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                titleText

                Text("\(workout.displayCategory) • \(workout.displayDate.formatted(date: .abbreviated, time: .omitted))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 12)

            Text(durationText)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
    }

    @ViewBuilder
    private var titleText: some View {
        if let namespace {
            Text(workout.displayName)
                .font(.headline)
                .foregroundStyle(.primary)
                .matchedGeometryEffect(id: workout.animationID, in: namespace)
        } else {
            Text(workout.displayName)
                .font(.headline)
                .foregroundStyle(.primary)
        }
    }

    private var durationText: String {
        if preferredUnits == "Hours" {
            return String(format: "%.1f hr", Double(workout.duration) / 60)
        }

        return workout.durationText
    }
}
