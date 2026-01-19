import SwiftUI
import CoreLocation

/// A view that displays the Qibla direction based on the user's location and device heading.
public struct QiblaFinderView: View {
    // MARK: - Properties
    let authorizationStatus: CLAuthorizationStatus
    let cityName: String
    let magneticHeading: Double
    let userLocation: CLLocation?
    let kaabaImage: Image
    
    // Actions
    let onRequestPermission: () -> Void
    let onOpenSettings: () -> Void

    // Internal State
    @State private var kaabaAngle: Double = 0
    @State private var showLegend: Bool = false
    
    private let kaabaLocation = CLLocation(latitude: 21.4224779, longitude: 39.8251832)

    public init(
        authorizationStatus: CLAuthorizationStatus,
        cityName: String,
        kaabaImage: Image,
        magneticHeading: Double,
        userLocation: CLLocation?,
        onRequestPermission: @escaping () -> Void,
        onOpenSettings: @escaping () -> Void
    ) {
        self.authorizationStatus = authorizationStatus
        self.cityName = cityName
        self.kaabaImage = kaabaImage
        self.magneticHeading = magneticHeading
        self.userLocation = userLocation
        self.onRequestPermission = onRequestPermission
        self.onOpenSettings = onOpenSettings
    }

    // MARK: - Computed Properties
    
    /// Checks if the device is currently aligned with the Kaaba within a 2-degree margin.
    private var isAligned: Bool {
        let diff = calculateDegreesOff()
        return diff < 2
    }
    
    // MARK: - Body

    public var body: some View {
        Group {
            if isLocationDenied {
                unavailableView
            } else {
                content
            }
        }
        .onAppear(perform: onRequestPermission)
        .navigationTitle("Qibla")
        .toolbarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                legendButton
            }
        }
        .task(id: userLocation) {
            updateKaabaAngle()
        }
    }
}

// MARK: - Subviews

private extension QiblaFinderView {
    var content: some View {
        Compass(heading: magneticHeading) {
            // City and Degrees Display
            VStack(spacing: 0) {
                Spacer()
                
                cityNameLabel
                
                VStack(spacing: 0) {
                    degreeDisplay
                    alignmentStatusLabel
                }
                .padding(.bottom, 40)
            }
            .padding(.vertical, 65)

            // Visual Indicator
            KaabaIndicator(
                kaabaAngle: kaabaAngle,
                magneticHeading: magneticHeading,
                isAligned: isAligned,
                kaabaImage: kaabaImage
            )
        }
        .sensoryFeedback(.impact(weight: .heavy), trigger: isAligned) { _, new in new }
        .sensoryFeedback(.impact(weight: .light, intensity: 0.5), trigger: magneticHeading) { old, new in
            Int(old / 5.0) != Int(new / 5.0)
        }
    }

    var cityNameLabel: some View {
        Text(cityName)
            .font(.system(size: 18, weight: .bold, design: .monospaced))
            .foregroundStyle(.primary)
            .lineLimit(1)
    }

    var degreeDisplay: some View {
        HStack(alignment: .lastTextBaseline, spacing: 2) {
            Text("\(Int(calculateDegreesOff()))")
                .font(.system(size: 52, weight: .black, design: .rounded))
            Text("°")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.secondary)
        }
    }

    var alignmentStatusLabel: some View {
        Text(isAligned ? "ALIGNED" : "TURN")
            .font(.system(size: 10, weight: .black))
            .tracking(2)
            .foregroundStyle(isAligned ? Color.accentColor : .secondary)
    }

    var legendButton: some View {
        Button("Legend", systemImage: "list.bullet") {
            showLegend.toggle()
        }
        .popover(isPresented: $showLegend) {
            LegendView(kaabaImage: kaabaImage)
                .presentationCompactAdaptation(.popover)
        }
    }

    var unavailableView: some View {
        ContentUnavailableView {
            Label("Location Required", systemImage: "location.slash")
        } description: {
            Text("To find the Qibla, we need your current position.")
        } actions: {
            Button("Open Settings", action: onOpenSettings)
        }
    }

    var isLocationDenied: Bool {
        authorizationStatus == .denied || authorizationStatus == .restricted
    }
}

// MARK: - Logic

private extension QiblaFinderView {
    func updateKaabaAngle() {
        if let userLocation {
            kaabaAngle = calculateAzimuth(from: userLocation, to: kaabaLocation)
        }
    }

    func calculateDegreesOff() -> Double {
        let diff = abs(kaabaAngle - magneticHeading).truncatingRemainder(dividingBy: 360)
        return diff > 180 ? 360 - diff : diff
    }

    func calculateAzimuth(from: CLLocation, to: CLLocation) -> Double {
        let Δλ = (to.coordinate.longitude - from.coordinate.longitude) * .pi / 180
        let ϕ1 = from.coordinate.latitude * .pi / 180
        let ϕ2 = to.coordinate.latitude * .pi / 180

        let θ = atan2(
            sin(Δλ),
            cos(ϕ1) * tan(ϕ2) - sin(ϕ1) * cos(Δλ)
        )
        
        let degrees = θ * 180 / .pi
        return (degrees + 360).truncatingRemainder(dividingBy: 360)
    }
}
