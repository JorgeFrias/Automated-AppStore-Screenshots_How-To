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
                let size = set.pixelSize
                let renderer = ImageRenderer(content: pages.page(number).frame(width: size.width, height: size.height))
                renderer.scale = 1
                renderer.proposedSize = ProposedViewSize(size)
                let path = "\(folder)/\(set.outputName)-\(String(format: "%02d", number)).png"
                // Right after launch the first render can come back empty; give it a moment and try again.
                var data = renderer.uiImage?.pngData()
                for _ in 0..<3 where data == nil {
                    try? await Task.sleep(for: .milliseconds(300))
                    data = renderer.uiImage?.pngData()
                }
                do {
                    guard let data else { throw CocoaError(.fileWriteUnknown) }
                    try data.write(to: URL(fileURLWithPath: path))
                    print("FramesRender: wrote \(path)")
                } catch {
                    failures += 1
                    print("FramesRender: failed \(path): \(error.localizedDescription)")
                }
            }
        }
        return failures
    }
}
