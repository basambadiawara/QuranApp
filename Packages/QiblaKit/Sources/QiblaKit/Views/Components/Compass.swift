import SwiftUI

/// A compass view that displays a rotating dial around a central content view.
struct Compass<Content: View>: View {
    /// The current heading in degrees.
    let heading: Double
    
    /// The view displayed in the center of the compass.
    @ViewBuilder var content: Content

    var body: some View {
        ZStack {
            // Central Content
            content
                .zIndex(1)

            // The Rotating Dial
            dialView
                .rotationEffect(.degrees(-heading))
                .zIndex(2)

            // Static Fixed Indicator
            RadialItem(angle: 0) {
                Image(systemName: "location.north.fill")
                    .font(.caption2)
                    .foregroundStyle(.red)

            }
            .rotationEffect(.degrees(-heading))
            .zIndex(3)
        }
    }

    /// Generates the circular markers for the compass dial.
    private var dialView: some View {
        ZStack {
            // Generate ticks only for multiples of 5, excluding 0 (North)
            // Stride is more performant than a filtered range
            ForEach(Array(stride(from: 0, to: 360, by: 5)), id: \.self) { degree in
                RadialItem(angle: Double(degree)) {
                    Rectangle()
                        .frame(width: 1, height: degree % 30 == 0 ? 20 : 10)
                        .opacity(0.6)
                }
            }
        }
    }
}

#Preview {
    Compass(heading: 0) {
        RadialItem(angle: 0) {
            Image(systemName: "house.fill")
                .padding(.top)
        }
        .imageScale(.large)
        .padding(30)
        .rotationEffect(.degrees(-0))
    }
    .frame(width: 300, height: 300)
}
