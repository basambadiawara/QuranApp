import SwiftUI

/// A view that explains the visual indicators used in the Qibla compass.
struct LegendView: View {
    let kaabaImage: Image

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            header
            
            VStack(spacing: 20) {
                // Kaaba Direction
                row(title: "Kaaba Direction", description: "Represents the Qibla. The marker merges with the center axis when you are aligned.") {
                    kaabaImage
                        .foregroundStyle(.primary)
                }
                
                // Angular Offset
                row(title: "Angular Offset", description: "Shows the real-time degree difference between your heading and the Kaaba.") {
                    Text("24°")
                        .font(.system(.body, design: .monospaced))
                        .bold()
                }
                
                // Magnetic North
                row(title: "Magnetic North", description: "A constant reference point to orient the compass relative to the North Pole.") {
                    Image(systemName: "location.north.fill")
                        .foregroundStyle(.red)
                }
            }
        }
        .padding()
        .padding(.vertical, 15)
    }

    // MARK: - Components

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Interface Guide")
                .font(.headline)
            Text("How to use the Qibla finder")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    /// A standardized row for the legend items.
    @ViewBuilder
    private func row(
        title: String,
        description: String,
        @ViewBuilder icon: () -> some View
    ) -> some View {
        HStack(alignment: .top, spacing: 16) {
            // Icon Container
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.secondary.opacity(0.1))
                
                icon()
                    .font(.title3)
            }
            .frame(width: 44, height: 44)
            
            // Text Content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.bold())
                
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
