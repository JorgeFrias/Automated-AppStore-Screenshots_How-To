import SwiftUI

/// A 6.9" iPhone drawn in SwiftUI around a screen capture. No bezel PNG, so it's sharp at any size and there's no
/// Apple artwork to license. To use Apple's bezels instead (developer.apple.com/design/resources), put the PNG in an
/// asset catalog and place the capture in its screen hole.
///
/// Proportions in pixels: a 1416 × 2964 body with a 6 px edge, the 1320 × 2868 screen inset 48 px, and the Dynamic
/// Island. Sized from its width.
struct DeviceFrame: View {
    static let size = CGSize(width: 1416, height: 2964)
    let screen: Image

    var body: some View {
        GeometryReader { geometry in
            let k = geometry.size.width / Self.size.width
            ZStack(alignment: .topLeading) {
                button(x: -10, y: 560, height: 110, k)      // Action
                button(x: -10, y: 760, height: 200, k)      // Volume up
                button(x: -10, y: 1000, height: 200, k)     // Volume down
                button(x: 1414, y: 860, height: 320, k)     // Side

                RoundedRectangle(cornerRadius: 234 * k, style: .continuous)
                    .fill(Color(white: 0.11))
                    .overlay {
                        RoundedRectangle(cornerRadius: 234 * k, style: .continuous)
                            .strokeBorder(Color(white: 0.37), lineWidth: 6 * k)
                    }
                    .frame(width: geometry.size.width, height: geometry.size.height)

                screen
                    .resizable()
                    .scaledToFill()
                    .frame(width: 1320 * k, height: 2868 * k)
                    .background(Color(white: 0.85))
                    .clipShape(RoundedRectangle(cornerRadius: 186 * k, style: .continuous))
                    .offset(x: 48 * k, y: 48 * k)

                Capsule()
                    .fill(.black)
                    .frame(width: 375 * k, height: 111 * k)
                    .offset(x: 520.5 * k, y: 81 * k)
            }
        }
        .aspectRatio(Self.size, contentMode: .fit)
    }

    private func button(x: CGFloat, y: CGFloat, height: CGFloat, _ k: CGFloat) -> some View {
        Capsule()
            .fill(Color(white: 0.2))
            .frame(width: 12 * k, height: height * k)
            .offset(x: x * k, y: y * k)
    }
}
