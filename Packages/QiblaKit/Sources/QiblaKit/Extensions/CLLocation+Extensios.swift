import CoreLocation

extension CLLocation {
    var formattedCoordinate: String {
        let latDir = coordinate.latitude >= 0 ? "N" : "S"
        let lonDir = coordinate.longitude >= 0 ? "E" : "W"
        return String(format: "%.0f° %@  %.0f° %@", abs(coordinate.latitude), latDir, abs(coordinate.longitude), lonDir)
    }
}
