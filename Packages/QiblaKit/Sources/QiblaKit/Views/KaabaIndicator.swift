import SwiftUI

/// A view that indicates the direction of the Kaaba relative to the user's heading.
///
/// It uses a "gooey" visual effect to snap the direction indicator to the north
/// pointer when the user is aligned.
struct KaabaIndicator: View {
    /// The angle of the Kaaba relative to True North.
    let kaabaAngle: Double
    /// The current device magnetic heading.
    let magneticHeading: Double
    /// Whether the user's heading is within the alignment threshold.
    let isAligned: Bool
    /// The image icon representing the Kaaba.
    let kaabaImage: Image

    var body: some View {
        GeometryReader { proxy in
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
            
            Canvas { context, size in
                // Apply the Gooey Effect
                // Uses a threshold to sharpen the blurred layers, creating a liquid-like merge.
                context.addFilter(.alphaThreshold(min: UIConstant.Gooey.threshold,
                                                color: isAligned ? Color.accentColor : .secondary))
                context.addFilter(.blur(radius: 8))
                
                context.drawLayer { ctx in
                    for index in 0...1 {
                        if let resolved = context.resolveSymbol(id: index) {
                            ctx.draw(resolved, at: center)
                        }
                    }
                }
            } symbols: {
                // Symbol 0: The fixed "Front" reference or North pointer
                indicatorPointer.tag(0)
                
                // Symbol 1: The dynamic Kaaba direction marker (Background for the gooey effect)
                kaabaMarker.tag(1)
            }
            .overlay {
                // The actual Kaaba icon (Not blurred, placed on top of the gooey shape)
                kaabaIconOverlay
            }
        }
        .clipped()
    }

    // MARK: - Subviews

    private var indicatorPointer: some View {
        RadialItem(angle: 0) {
            UnevenRoundedRectangle(
                topLeadingRadius: 0,
                bottomLeadingRadius: 5,
                bottomTrailingRadius: 5,
                topTrailingRadius: 0,
                style: .circular
            )
            .fill(isAligned ? Color.green : Color.primary)
            .frame(width: UIConstant.KaabaIndicator.width, height: UIConstant.KaabaIndicator.height)
            .offset(y: UIConstant.KaabaIndicator.offset)
        }
    }

    private var kaabaMarker: some View {
        RadialItem(angle: kaabaAngle) {
            Circle()
                .frame(width: UIConstant.KaabaIndicator.iconSize, height: UIConstant.KaabaIndicator.iconSize)
        }
        .padding(25)
        .rotationEffect(.degrees(-magneticHeading))
    }

    private var kaabaIconOverlay: some View {
        RadialItem(angle: kaabaAngle) {
            kaabaImage
                .font(UIConstant.KaabaIndicator.imageFont)
                .foregroundStyle(.white)
                // Counter-rotate the image so the icon stays upright regardless of the dial rotation
                .rotationEffect(.degrees(-kaabaAngle + magneticHeading))
                .frame(width: UIConstant.KaabaIndicator.iconSize, height: UIConstant.KaabaIndicator.iconSize)
        }
        .padding(25)
        .rotationEffect(.degrees(-magneticHeading))
    }
}

#Preview {
    KaabaIndicator(kaabaAngle: 0, magneticHeading: 0, isAligned: true, kaabaImage: Image(systemName: "house.fill"))
        .frame(width: 300, height: 300)
        .background(.red)
}
