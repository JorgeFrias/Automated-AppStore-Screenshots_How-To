import SwiftUI

/// Sober: one phone, straight, on a flat ground, under two sentences. The first says what it is, the second, in grey,
/// why it matters. Nothing else on the page.
struct SoberPage: View {
    let number: Int
    let raw: RawScreenshots

    private static let ground = Color(red: 0.965, green: 0.965, blue: 0.955)
    private static let ink = Color(red: 0.1, green: 0.1, blue: 0.11)
    private static let grey = Color(red: 0.54, green: 0.54, blue: 0.56)

    var body: some View {
        let page = content
        ZStack(alignment: .topLeading) {
            Self.ground
            Text(caption(page.title, page.subtitle))
                .font(.system(size: 84, weight: .semibold))
                .lineSpacing(8)
                .lineLimit(4)
                .minimumScaleFactor(0.7)
                .frame(width: 1100, height: 520, alignment: .topLeading)
                .position(x: 660, y: 470)
            Phone(screen: raw.image(page.screen), width: 1060, shadow: 0.12)
                .position(x: 660, y: 2040)
        }
    }

    private func caption(_ title: String, _ subtitle: String) -> AttributedString {
        var first = AttributedString(title + " ")
        first.foregroundColor = Self.ink
        var second = AttributedString(subtitle)
        second.foregroundColor = Self.grey
        return first + second
    }

    private var content: (title: String, subtitle: String, screen: String) {
        switch number {
        case 2: (String(localized: "Every detail before you go.", table: "Frames"),
                 String(localized: "Distance, climb and time for every trail, at a glance.", table: "Frames"), "02-Detail")
        case 3: (String(localized: "Know every climb.", table: "Frames"),
                 String(localized: "See the elevation profile before you lace up.", table: "Frames"), "03-Lake")
        case 4: (String(localized: "Easy strolls to summit days.", table: "Frames"),
                 String(localized: "Every trail is rated, so you can pick your pace.", table: "Frames"), "04-Peak")
        default: (String(localized: "Find your next trail.", table: "Frames"),
                  String(localized: "Six hand-picked hikes, and everything you need to know.", table: "Frames"), "01-List")
        }
    }
}
