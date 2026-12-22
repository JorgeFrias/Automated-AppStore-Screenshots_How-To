import SwiftUI

/// Bold: one deep-green landscape across every page, tilted phones and the app's views popping out.
/// `x(page, offset)` places things relative to a page's left edge.
struct BoldScene: View {
    let raw: RawScreenshots
    let pageWidth: CGFloat

    private func x(_ page: Int, _ offset: CGFloat) -> CGFloat { CGFloat(page - 1) * pageWidth + offset }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Landscape()
            TrailPath(points: [CGPoint(x: -60, y: 1450), CGPoint(x: x(2, -60), y: 1120), CGPoint(x: x(2, 670), y: 840),
                               CGPoint(x: x(3, 0), y: 1250), CGPoint(x: x(3, 640), y: 850), CGPoint(x: x(4, 0), y: 1150),
                               CGPoint(x: x(4, 1180), y: 1060)],
                      pins: [1, 5])

            // 1. Hero: the list, tilted, with one of its rows popping out.
            Laurel(title: String(localized: "Made with SwiftUI", table: "Frames"),
                   subtitle: String(localized: "Zero design files", table: "Frames"), color: .white)
                .frame(width: 1120, alignment: .leading)
                .position(x: x(1, 660), y: 190)
            BoldHeadline(AttributedString(localized: "Find your **next trail**", table: "Frames"))
                .position(x: x(1, 660), y: 560)
            // ImageRenderer ignores rotation3DEffect, so phones tilt in 2D.
            Phone(screen: raw.image("01-List"), width: 1000)
                .rotationEffect(.degrees(-5))
                .position(x: x(1, 720), y: 1960)
            PopOut(width: 400, scale: 2.3, angle: -3) { Card { TrailRow(trail: Trail.find("eagle-point")) } }
                .position(x: x(1, 640), y: 1830)

            // 2. Detail: the app's own stat tiles, at 2.3×, around the screen they come from.
            BoldHeadline(AttributedString(localized: "Every detail, **before you go**", table: "Frames"))
                .position(x: x(2, 660), y: 560)
            Phone(screen: raw.image("02-Detail"), width: 1000)
                .position(x: x(2, 660), y: 1940)
            PopOut(width: 190, scale: 2.3, angle: -6) { StatPopOut(stat: .elevation, trail: Trail.find("eagle-point")) }
                .position(x: x(2, 210), y: 2380)
            PopOut(width: 190, scale: 2.3, angle: 5) { StatPopOut(stat: .duration, trail: Trail.find("eagle-point")) }
                .position(x: x(2, 1110), y: 1280)

            // Across the edge between pages 2 and 3.
            TrailBadge(trail: Trail.find("eagle-point"), size: 110)
                .shadow(color: .black.opacity(0.3), radius: 10, y: 6)
                .scaleEffect(2.2)
                .rotationEffect(.degrees(10))
                .position(x: x(3, 0), y: 2560)

            // 3. The elevation chart, live, in front of the screen that shows it.
            BoldHeadline(AttributedString(localized: "Know every **climb**", table: "Frames"))
                .position(x: x(3, 660), y: 560)
            Phone(screen: raw.image("03-Lake"), width: 1000)
                .position(x: x(3, 780), y: 1940)
            PopOut(width: 380, scale: 2.3, angle: -3) { ElevationChart(trail: Trail.find("silverlake")) }
                .position(x: x(3, 600), y: 2330)

            // 4. Easy to hard: the list and a summit, and the end of the trail.
            BoldHeadline(AttributedString(localized: "Easy strolls to **summit days**", table: "Frames"))
                .position(x: x(4, 660), y: 560)
            Phone(screen: raw.image("01-List"), width: 840)
                .rotationEffect(.degrees(-8))
                .position(x: x(4, 430), y: 2000)
            Phone(screen: raw.image("04-Peak"), width: 840)
                .rotationEffect(.degrees(7))
                .position(x: x(4, 900), y: 2180)
        }
    }
}

private let accent = Color(red: 1, green: 0.71, blue: 0.38)

/// Deep green with contour lines, one map across every page.
struct Landscape: View {
    var body: some View {
        LinearGradient(colors: [Color(red: 0.05, green: 0.24, blue: 0.20), Color(red: 0.07, green: 0.35, blue: 0.29),
                                Color(red: 0.05, green: 0.29, blue: 0.27), Color(red: 0.08, green: 0.24, blue: 0.33)],
                       startPoint: .leading, endPoint: .trailing)
            .overlay {
                TopoMap(peaks: [.init(x: 0.06, y: 0.25, radius: 0.09), .init(x: 0.22, y: 0.75, radius: 0.11, height: 0.8),
                                .init(x: 0.40, y: 0.30, radius: 0.08), .init(x: 0.55, y: 0.80, radius: 0.12, height: 0.9),
                                .init(x: 0.72, y: 0.20, radius: 0.09, height: 0.7), .init(x: 0.88, y: 0.65, radius: 0.10),
                                .init(x: 0.98, y: 0.15, radius: 0.07, height: 0.6)],
                        levels: 14, cell: 20)
                    .stroke(.white.opacity(0.08), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            }
            .overlay { LinearGradient(colors: [.clear, .black.opacity(0.3)], startPoint: .center, endPoint: .bottom) }
    }
}

/// A dotted trail through `points`, a smooth curve through each one, with pins at `pins` and a flag at the end.
struct TrailPath: View {
    let points: [CGPoint]
    let pins: [Int]

    var body: some View {
        ZStack(alignment: .topLeading) {
            curve.stroke(accent, style: StrokeStyle(lineWidth: 16, lineCap: .round, dash: [0.1, 42]))
            ForEach(pins, id: \.self) { marker("mappin.circle.fill", at: points[$0]) }
            marker("flag.circle.fill", at: points[points.count - 1])
        }
    }

    /// Catmull-Rom through every point.
    private var curve: Path {
        Path { path in
            path.move(to: points[0])
            for i in 0..<(points.count - 1) {
                let p0 = points[max(i - 1, 0)], p1 = points[i], p2 = points[i + 1], p3 = points[min(i + 2, points.count - 1)]
                path.addCurve(to: p2, control1: CGPoint(x: p1.x + (p2.x - p0.x) / 6, y: p1.y + (p2.y - p0.y) / 6),
                              control2: CGPoint(x: p2.x - (p3.x - p1.x) / 6, y: p2.y - (p3.y - p1.y) / 6))
            }
        }
    }

    private func marker(_ symbol: String, at point: CGPoint) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 120))
            .foregroundStyle(Color(red: 0.05, green: 0.24, blue: 0.20), accent)
            .background(Circle().fill(Color(red: 0.05, green: 0.24, blue: 0.20)).padding(10))
            .position(point)
    }
}

/// The bold style's caption. Words in **bold** in the String Catalog are drawn in the accent color, so translators choose which
/// words stand out in their language. It shrinks for long languages instead of being cut off.
struct BoldHeadline: View {
    let text: AttributedString

    init(_ text: AttributedString) { self.text = text }

    var body: some View {
        Text(styled)
            .font(.system(size: 150, weight: .heavy, design: .rounded))
            .foregroundStyle(.white)
            .lineLimit(3)
            .minimumScaleFactor(0.6)
            .frame(width: 1120, height: 520, alignment: .topLeading)
    }

    private var styled: AttributedString {
        var styled = text
        for run in styled.runs where run.inlinePresentationIntent?.contains(.stronglyEmphasized) == true {
            styled[run.range].foregroundColor = accent
        }
        return styled
    }
}
