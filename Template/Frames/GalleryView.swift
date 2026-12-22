import SwiftUI

/// What you see when you run Frames from Xcode: every page side by side, scaled to fit. Pass `-RawScreenshots` with
/// the path to `fastlane/raw-screenshots` in the scheme's arguments to design with your real captures.
struct GalleryView: View {
    var set: ScreenshotSet = .iPhone69

    var body: some View {
        GeometryReader { geometry in
            let size = set.pixelSize
            let scale = geometry.size.height * 0.9 / size.height
            ScrollView(.horizontal) {
                HStack(spacing: 24) {
                    ForEach(1...ScreenshotPages.count, id: \.self) { number in
                        ScreenshotPages(set: set).page(number)
                            .frame(width: size.width, height: size.height)
                            .scaleEffect(scale, anchor: .topLeading)
                            .frame(width: size.width * scale, height: size.height * scale, alignment: .topLeading)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding()
            }
            .frame(maxHeight: .infinity)
        }
        .background(Color(white: 0.12))
        .statusBarHidden()
    }
}

#Preview {
    GalleryView()
}
