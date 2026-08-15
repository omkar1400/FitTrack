import SwiftUI

struct WorkoutCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(.background)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(.separator, lineWidth: 0.5)
            }
    }
}

extension View {
    func workoutCard() -> some View {
        modifier(WorkoutCardModifier())
    }
}
