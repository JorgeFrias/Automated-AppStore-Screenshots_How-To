import SwiftUI

/// The App Store pages, in the current language. This is the file you design in.
///
/// One set of captures and translations, three looks: pick one with `fastlane frame style:sober` (or `human`,
/// `bold`). Coordinates are App Store pixels: the renderer draws at scale 1, so 1 pt here is 1 px in the PNG.
enum ScreenshotStyle: String, CaseIterable {
    /// Flat and quiet, like Linear or Notion: one phone, two sentences, nothing else.
    case sober
    /// Warm and editorial, like Atoms: serif type, soft shapes, phones crossing page edges.
    case human
    /// Loud and busy: one landscape across every page, tilted phones, pop-out cards.
    case bold

    /// `-FramesStyle <name>` from the lane; bold when it's missing.
    static var current: ScreenshotStyle {
        LaunchArguments.value(for: "-FramesStyle").flatMap(ScreenshotStyle.init) ?? .bold
    }
}

struct ScreenshotPages {
    let set: ScreenshotSet
    var style = ScreenshotStyle.current
    var raw = RawScreenshots()

    static let count = 4

    @ViewBuilder
    func page(_ number: Int) -> some View {
        let size = set.pixelSize
        Group {
            switch style {
            case .sober: SoberPage(number: number, raw: raw)
            case .human: slice(number, of: HumanScene(raw: raw, pageWidth: size.width), size: size)
            case .bold: slice(number, of: BoldScene(raw: raw, pageWidth: size.width), size: size)
            }
        }
        .frame(width: size.width, height: size.height)
        .clipped()
        .environment(\.colorScheme, .light)
    }

    /// Page `number` of a scene designed `count` pages wide, so anything in it can run across a page edge.
    private func slice(_ number: Int, of scene: some View, size: CGSize) -> some View {
        scene
            .frame(width: size.width * CGFloat(Self.count), height: size.height)
            .offset(x: -size.width * CGFloat(number - 1))
            .frame(width: size.width, height: size.height, alignment: .leading)
    }
}

extension Trail {
    static func find(_ id: String) -> Trail { all.first { $0.id == id }! }
}

/// One of the app's stat tiles, with the trail's real numbers.
struct StatPopOut: View {
    enum Stat { case elevation, duration }

    let stat: Stat
    let trail: Trail

    var body: some View {
        switch stat {
        case .elevation:
            StatTile(title: "Elevation gain", systemImage: "arrow.up.right",
                     value: trail.elevation.formatted(.measurement(width: .abbreviated, usage: .asProvided)))
        case .duration:
            StatTile(title: "Duration", systemImage: "clock", value: trail.duration.formatted(.measurement(width: .wide)))
        }
    }
}

// MARK: - Building blocks every style uses

struct Laurel: View {
    let title: String
    let subtitle: String
    var color: Color
    var design: Font.Design = .rounded

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "laurel.leading")
            VStack(spacing: 4) {
                Text(title).font(.system(size: 52, weight: .bold, design: design))
                Text(subtitle).font(.system(size: 38, weight: .medium, design: design)).opacity(0.75)
            }
            Image(systemName: "laurel.trailing")
        }
        .font(.system(size: 130))
        .foregroundStyle(color)
    }
}

struct Phone: View {
    let screen: Image
    let width: CGFloat
    var shadow = 0.4

    var body: some View {
        DeviceFrame(screen: screen)
            .frame(width: width)
            .shadow(color: .black.opacity(shadow), radius: 60, y: 40)
    }
}

/// A piece of the app's real UI, enlarged and floating in front of the phone. Drawn as vectors, so it stays sharp.
struct PopOut<Content: View>: View {
    /// Width in the app's points, before scaling.
    let width: CGFloat
    let scale: CGFloat
    var angle: Double = 0
    var shadow = 0.3
    @ViewBuilder let content: Content

    var body: some View {
        content
            .frame(width: width)
            .compositingGroup()
            .shadow(color: .black.opacity(shadow), radius: 14, y: 8)
            .scaleEffect(scale)
            .rotationEffect(.degrees(angle))
    }
}

struct Card<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
