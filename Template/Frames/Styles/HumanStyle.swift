import SwiftUI

/// Human: warm paper, serif type with an italic word or two, soft hand-made shapes, and phones that cross from one
/// page into the next. `x(page, offset)` places things relative to a page's left edge.
struct HumanScene: View {
    let raw: RawScreenshots
    let pageWidth: CGFloat

    private func x(_ page: Int, _ offset: CGFloat) -> CGFloat { CGFloat(page - 1) * pageWidth + offset }

    var body: some View {
        ZStack(alignment: .topLeading) {
            HumanPalette.paper

            // 1. The name, a promise and a small illustration, no phone: like a book cover.
            Text("Trailhead.")
                .font(.system(size: 210, weight: .medium, design: .serif))
                .foregroundStyle(HumanPalette.ink)
                .position(x: x(1, 660), y: 380)
            HumanHeadline(AttributedString(localized: "The *hiking* app for your weekends", table: "Frames"), size: 80)
                .position(x: x(1, 660), y: 700)
            Laurel(title: String(localized: "Made with SwiftUI", table: "Frames"),
                   subtitle: String(localized: "Zero design files", table: "Frames"),
                   color: HumanPalette.ink, design: .serif)
                .position(x: x(1, 660), y: 1010)
            Blob(seed: 1).fill(HumanPalette.sage).frame(width: 780, height: 700).position(x: x(1, 560), y: 1700)
            Blob(seed: 4).fill(HumanPalette.butter).frame(width: 460, height: 440).position(x: x(1, 880), y: 1880)
            Blob(seed: 7).fill(HumanPalette.clay).frame(width: 300, height: 300).position(x: x(1, 420), y: 2000)
            Image(systemName: "mountain.2")
                .font(.system(size: 330, weight: .ultraLight))
                .foregroundStyle(HumanPalette.ink)
                .position(x: x(1, 660), y: 1740)
            HumanHeadline(AttributedString(localized: "Small trails, *big days.*", table: "Frames"), size: 112)
                .position(x: x(1, 660), y: 2500)

            // 2. A detail screen, a soft shape behind it that runs into page 3.
            HumanHeadline(AttributedString(localized: "Every detail, *before you go*", table: "Frames"), size: 116)
                .position(x: x(2, 660), y: 450)
            Blob(seed: 2).fill(HumanPalette.sage).frame(width: 1100, height: 1000).position(x: x(2, 1180), y: 1150)
            Phone(screen: raw.image("02-Detail"), width: 1060, shadow: 0.15)
                .position(x: x(2, 640), y: 1890)

            // 3. The app's own chart, flat, in front of the screen it comes from.
            HumanHeadline(AttributedString(localized: "Know every *climb*", table: "Frames"), size: 116)
                .position(x: x(3, 660), y: 450)
            Blob(seed: 5).fill(HumanPalette.butter).frame(width: 760, height: 700).position(x: x(3, 80), y: 2450)
            Phone(screen: raw.image("03-Lake"), width: 880, shadow: 0.15)
                .position(x: x(3, 470), y: 1690)
            PopOut(width: 380, scale: 2.2, shadow: 0.15) { ElevationChart(trail: Trail.find("silverlake")) }
                .position(x: x(3, 450), y: 2160)

            // 4. Two phones: one sits on the edge between pages 3 and 4, half on each.
            HumanHeadline(AttributedString(localized: "From easy strolls *to summit days*", table: "Frames"), size: 116)
                .position(x: x(4, 660), y: 450)
            Blob(seed: 3).fill(HumanPalette.clay).frame(width: 800, height: 760).position(x: x(4, 1020), y: 1020)
            Phone(screen: raw.image("04-Peak"), width: 900, shadow: 0.15)
                .position(x: x(4, 0), y: 1950)
            Phone(screen: raw.image("01-List"), width: 900, shadow: 0.15)
                .position(x: x(4, 800), y: 1800)
        }
    }
}

enum HumanPalette {
    static let paper = Color(red: 0.98, green: 0.965, blue: 0.935)
    static let ink = Color(red: 0.16, green: 0.15, blue: 0.14)
    static let sage = Color(red: 0.73, green: 0.80, blue: 0.71)
    static let butter = Color(red: 0.98, green: 0.85, blue: 0.47)
    static let clay = Color(red: 0.95, green: 0.74, blue: 0.64)
}

/// Serif, centered. Words in *italics* in the String Catalog are set in italic, so translators choose them.
struct HumanHeadline: View {
    let text: AttributedString
    var size: CGFloat = 104

    init(_ text: AttributedString, size: CGFloat = 104) {
        self.text = text
        self.size = size
    }

    var body: some View {
        Text(styled)
            .font(.system(size: size, design: .serif))
            .foregroundStyle(HumanPalette.ink)
            .multilineTextAlignment(.center)
            .lineLimit(3)
            .minimumScaleFactor(0.7)
            .frame(width: 1100, height: 2.6 * size, alignment: .top)
    }

    private var styled: AttributedString {
        var styled = text
        for run in styled.runs where run.inlinePresentationIntent?.contains(.emphasized) == true {
            styled[run.range].font = .system(size: size, design: .serif).italic()
        }
        return styled
    }
}

/// A soft, uneven round shape, the same every run for the same `seed`.
struct Blob: Shape {
    var seed: Double
    var lobes = 7

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let points = (0..<lobes).map { i -> CGPoint in
            let angle = Double(i) / Double(lobes) * 2 * .pi
            let reach = 0.8 + 0.2 * sin(seed * 1.7 + Double(i) * 2.3)
            return CGPoint(x: center.x + rect.width / 2 * reach * cos(angle), y: center.y + rect.height / 2 * reach * sin(angle))
        }
        var path = Path()
        path.move(to: points[0])
        // Closed Catmull-Rom: a smooth curve through every point, back to the first.
        for i in 0..<lobes {
            let p0 = points[(i + lobes - 1) % lobes], p1 = points[i], p2 = points[(i + 1) % lobes], p3 = points[(i + 2) % lobes]
            path.addCurve(to: p2, control1: CGPoint(x: p1.x + (p2.x - p0.x) / 6, y: p1.y + (p2.y - p0.y) / 6),
                          control2: CGPoint(x: p2.x - (p3.x - p1.x) / 6, y: p2.y - (p3.y - p1.y) / 6))
        }
        path.closeSubpath()
        return path
    }
}
