import SwiftUI

struct WorkoutInfoRow: View {
    let title: String
    let value: String
    let systemImage: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: systemImage)
                .font(.body)
                .foregroundStyle(.tint)
                .frame(width: 24)

            Text(title)
                .font(.body)
                .foregroundStyle(.secondary)

            Spacer(minLength: 16)

            Text(value)
                .font(.body.weight(.medium))
                .multilineTextAlignment(.trailing)
        }
        .accessibilityElement(children: .combine)
    }
}
