import SwiftUI

/// Draws every page off screen with `ImageRenderer`, at exactly the App Store's pixel size, and writes the PNGs.
///
/// No UI test and no simulator screenshot: the size comes from `ScreenshotSet`, not from whichever simulator runs
/// it. So any simulator renders every size, including ones you have no simulator for.
@MainActor
enum ScreenshotRenderer {
    /// Writes "<folder>/<set>-NN.png" for every set and page. Returns how many failed; the lane fails on any.
    static func render(into folder: String) async -> Int {
        try? FileManager.default.createDirectory(atPath: folder, withIntermediateDirectories: true)
        var failures = 0
        for set in ScreenshotSet.allCases {
            let pages = ScreenshotPages(set: set)
            for number in 1...ScreenshotPages.count {
                let path = "\(folder)/\(set.outputName)-\(String(format: "%02d", number)).png"
                do {
                    guard let data = await png(of: pages.page(number), size: set.pixelSize) else {
                        throw CocoaError(.fileWriteUnknown)
                    }
                    try data.write(to: URL(fileURLWithPath: path))
                    print("FramesRender: wrote \(path)")
                } catch {
                    failures += 1
                    print("FramesRender: failed \(path): \(error.localizedDescription)")
                }
            }
        }
        // The lane only trusts a run that gets this far: a crash part-way through never prints it.
        print("FramesRender: finished")
        return failures
    }

    /// The page as an App Store PNG, or nil if `ImageRenderer` never produced an image.
    private static func png(of page: some View, size: CGSize) async -> Data? {
        let renderer = ImageRenderer(content: page.frame(width: size.width, height: size.height))
        renderer.scale = 1
        renderer.isOpaque = true
        renderer.proposedSize = ProposedViewSize(size)
        // Right after launch the first render can come back empty; give it a moment and try again.
        for attempt in 0...3 {
            if attempt > 0 { try? await Task.sleep(for: .milliseconds(300)) }
            if let image = renderer.uiImage { return appStorePNG(image, size: size) }
        }
        return nil
    }

    /// 8-bit sRGB with no alpha channel. ImageRenderer picks 16-bit wide color for some pages and not others, so the
    /// same color looked different across a page edge, and App Store Connect rejects screenshots with alpha.
    private static func appStorePNG(_ image: UIImage, size: CGSize) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: size, format: format).pngData { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
    }
}
