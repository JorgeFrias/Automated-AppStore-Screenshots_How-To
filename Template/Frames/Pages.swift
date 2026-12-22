import SwiftUI

/// Every page of one screenshot set, in the current language. This is the file you design in.
///
/// Captions use the same String Catalog workflow as the app, so they're translated with everything else. The first
/// three pages are the ones App Store search results show: put the main pitch there.
struct ScreenshotPages {
    let set: ScreenshotSet
    var raw = RawScreenshots()

    static let count = 3

    @ViewBuilder
    func page(_ number: Int) -> some View {
        switch number {
        case 2:
            FeaturePage(title: String(localized: "Every detail before you go"),
                        subtitle: String(localized: "Distance, elevation and time at a glance."),
                        palette: .dusk, screen: raw.image("02-Detail"))
        case 3:
            TwoPhonesPage(title: String(localized: "Plan it. Then hike it."),
                          subtitle: String(localized: "Six hand-picked trails to start with."),
                          palette: .forest, back: raw.image("01-List"), front: raw.image("02-Detail"))
        default:
            HeroPage(title: String(localized: "Find your next trail"),
                     subtitle: String(localized: "Hikes near you, with everything you need to know."),
                     palette: .alpine, screen: raw.image("01-List"))
        }
    }
}

// MARK: - Layouts

/// Canvas coordinates are App Store pixels: the renderer draws at scale 1, so 1 pt here is 1 px in the PNG.
struct HeroPage: View {
    let title: String
    let subtitle: String
    let palette: Palette
    let screen: Image

    var body: some View {
        Canvas(palette: palette) {
            VStack(spacing: 120) {
                Headline(title: title, subtitle: subtitle, size: 150)
                DeviceFrame(screen: screen)
                    .frame(width: 1080)
            }
            .padding(.top, 230)
        }
    }
}

struct FeaturePage: View {
    let title: String
    let subtitle: String
    let palette: Palette
    let screen: Image

    var body: some View {
        Canvas(palette: palette) {
            VStack(spacing: 110) {
                Headline(title: title, subtitle: subtitle, size: 128)
                DeviceFrame(screen: screen)
                    .frame(width: 1040)
            }
            .padding(.top, 220)
        }
    }
}

struct TwoPhonesPage: View {
    let title: String
    let subtitle: String
    let palette: Palette
    let back: Image
    let front: Image

    var body: some View {
        Canvas(palette: palette) {
            VStack(spacing: 140) {
                Headline(title: title, subtitle: subtitle, size: 128)
                ZStack {
                    DeviceFrame(screen: back)
                        .frame(width: 860)
                        .rotationEffect(.degrees(-8))
                        .offset(x: -230, y: 40)
                    DeviceFrame(screen: front)
                        .frame(width: 860)
                        .rotationEffect(.degrees(6))
                        .offset(x: 230, y: 200)
                        .shadow(color: .black.opacity(0.35), radius: 60, y: 30)
                }
            }
            .padding(.top, 220)
        }
    }
}

// MARK: - Building blocks

struct Palette {
    let top: Color
    let bottom: Color

    static let alpine = Palette(top: Color(red: 0.10, green: 0.16, blue: 0.42), bottom: Color(red: 0.36, green: 0.31, blue: 0.85))
    static let dusk = Palette(top: Color(red: 0.42, green: 0.13, blue: 0.36), bottom: Color(red: 0.98, green: 0.52, blue: 0.33))
    static let forest = Palette(top: Color(red: 0.04, green: 0.24, blue: 0.22), bottom: Color(red: 0.16, green: 0.62, blue: 0.47))
}

/// The page background. Anything taller than the page, like a phone, runs off the bottom edge on purpose.
struct Canvas<Content: View>: View {
    let palette: Palette
    @ViewBuilder let content: Content

    var body: some View {
        LinearGradient(colors: [palette.top, palette.bottom], startPoint: .top, endPoint: .bottom)
            .overlay(alignment: .top) { content }
            .clipped()
    }
}

/// The caption. It wraps and shrinks for long languages instead of being cut off: check German and Finnish first.
struct Headline: View {
    let title: String
    let subtitle: String
    let size: CGFloat

    var body: some View {
        VStack(spacing: size * 0.3) {
            Text(title)
                .font(.system(size: size, weight: .heavy, design: .rounded))
                .lineLimit(2)
            Text(subtitle)
                .font(.system(size: size * 0.42, weight: .medium, design: .rounded))
                .opacity(0.85)
                .lineLimit(3)
        }
        .multilineTextAlignment(.center)
        .minimumScaleFactor(0.6)
        .foregroundStyle(.white)
        .padding(.horizontal, 110)
    }
}
