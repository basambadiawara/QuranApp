import SwiftUI

/// A view that positions its content radially around a central point.
///
/// `RadialItem` is intended to be used within a `ZStack`. It leverages a `VStack`
/// and a `Spacer` to push content to the outer edge of its container, then applies
/// a rotation to position it at a specific angle.
struct RadialItem<Content: View>: View {
    let angle: Double
    let content: Content

    /// Creates a radial item with a standardized text label.
    ///
    /// Use this initializer for quick labels or menu item titles.
    /// - Parameters:
    ///   - label: The string to display as a headline.
    ///   - angle: The rotation angle in degrees (where 0° is typically at the 12 o'clock position).
    init(_ label: String, angle: Double) where Content == Text {
        self.angle = angle
        self.content = Text(label).font(.headline)
    }

    /// Creates a radial item with custom view content.
    ///
    /// - Parameters:
    ///   - angle: The rotation angle in degrees.
    ///   - content: A ViewBuilder closure providing the visual representation of the item.
    init(angle: Double, @ViewBuilder content: () -> Content) {
        self.angle = angle
        self.content = content()
    }

    var body: some View {
        VStack {
            content
            Spacer()
        }
        .rotationEffect(.degrees(angle))
    }
}
