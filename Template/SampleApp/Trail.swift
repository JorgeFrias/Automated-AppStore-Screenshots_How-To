import SwiftUI

/// A hiking trail. Names and regions are fictional and never translated: the snapshot tests find rows by `id`, so
/// they work in every language.
struct Trail: Identifiable, Hashable {
    enum Difficulty: Hashable {
        case easy, moderate, hard

        var label: LocalizedStringResource {
            switch self {
            case .easy: "Easy"
            case .moderate: "Moderate"
            case .hard: "Hard"
            }
        }

        var color: Color {
            switch self {
            case .easy: .green
            case .moderate: .orange
            case .hard: .red
            }
        }
    }

    let id: String
    let name: String
    let region: String
    let kilometers: Double
    let elevationMeters: Double
    let hours: Double
    let difficulty: Difficulty
    let symbol: String
    let tint: Color
    let highlights: [LocalizedStringResource]

    static func == (lhs: Trail, rhs: Trail) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    var distance: Measurement<UnitLength> { Measurement(value: kilometers, unit: .kilometers) }
    var elevation: Measurement<UnitLength> { Measurement(value: elevationMeters, unit: .meters) }
    var duration: Measurement<UnitDuration> { Measurement(value: hours, unit: .hours) }

    struct ElevationSample: Identifiable {
        var id: Double { kilometers }
        let kilometers: Double
        let meters: Double
    }

    /// A made-up but stable climb: the same every launch (no `hashValue`, which changes per run), so screenshots
    /// don't change between runs.
    var profile: [ElevationSample] {
        let seed = Double(id.unicodeScalars.reduce(0) { $0 + Int($1.value) })
        let summit = difficulty == .easy ? 0.5 : 0.62
        return (0...48).map { step in
            let x = Double(step) / 48
            let hill = pow(sin(.pi * min(x / summit, 1) / 2), 2) * (x <= summit ? 1 : 1 - pow((x - summit) / (1 - summit), 2) * 0.9)
            let ripple = 0.07 * sin(11 * x + seed) + 0.04 * sin(29 * x + seed / 3)
            return ElevationSample(kilometers: x * kilometers, meters: 320 + elevationMeters * max(hill + ripple * hill, 0))
        }
    }

    /// Demo data, the same on every launch, so every screenshot run shows the same content.
    static let all: [Trail] = [
        Trail(id: "cedar-ridge", name: "Cedar Ridge Loop", region: "Blue Hollow", kilometers: 8.4,
              elevationMeters: 412, hours: 2.5, difficulty: .moderate, symbol: "tree.fill", tint: .teal,
              highlights: ["Old-growth forest", "Ridge views", "Picnic spot"]),
        Trail(id: "silverlake", name: "Silverlake Trail", region: "Northfield", kilometers: 5.1,
              elevationMeters: 96, hours: 1.5, difficulty: .easy, symbol: "water.waves", tint: .cyan,
              highlights: ["Lake", "Family friendly", "Sunset"]),
        Trail(id: "eagle-point", name: "Eagle Point Summit", region: "Granite Range", kilometers: 14.2,
              elevationMeters: 1180, hours: 6, difficulty: .hard, symbol: "mountain.2.fill", tint: .blue,
              highlights: ["Summit views", "Scrambling", "Wildlife"]),
        Trail(id: "mossy-falls", name: "Mossy Falls Path", region: "Fern Valley", kilometers: 3.6,
              elevationMeters: 140, hours: 1, difficulty: .easy, symbol: "drop.fill", tint: .mint,
              highlights: ["Waterfall", "Family friendly", "Forest"]),
        Trail(id: "lantern-peak", name: "Lantern Peak", region: "Granite Range", kilometers: 11.8,
              elevationMeters: 870, hours: 4.5, difficulty: .hard, symbol: "sun.max.fill", tint: .orange,
              highlights: ["Sunrise", "Summit views", "Ridge views"]),
        Trail(id: "red-canyon", name: "Red Canyon Rim", region: "Dry Creek", kilometers: 7.3,
              elevationMeters: 305, hours: 2, difficulty: .moderate, symbol: "sparkles", tint: .pink,
              highlights: ["Canyon", "Rock formations", "Sunset"]),
    ]
}
