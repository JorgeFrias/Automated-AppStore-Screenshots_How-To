import SwiftUI

/// The app screens captured in step 1, read straight from the Mac's disk.
///
/// A Simulator app can read host paths, so the lane only passes the folder: nothing is copied into the Frames bundle,
/// and a new capture never needs a rebuild.
struct RawScreenshots {
    /// `fastlane/raw-screenshots`. Without it (previews, a plain run in Xcode) every screen is a placeholder.
    var folder = LaunchArguments.value(for: "-RawScreenshots")
    var language = LaunchArguments.language

    /// The capture named "<device>-<name>.png" for this language, else the English one. A missing capture becomes an
    /// obvious grey screen instead of stopping the run, so one broken test doesn't cost you every other language.
    func image(_ name: String) -> Image {
        for language in [language, "en-US"] {
            if let image = load(name, language: language) { return Image(uiImage: image) }
        }
        return Image(systemName: "photo")
    }

    private func load(_ name: String, language: String) -> UIImage? {
        guard let folder else { return nil }
        let directory = URL(fileURLWithPath: folder).appendingPathComponent(language)
        let files = (try? FileManager.default.contentsOfDirectory(atPath: directory.path)) ?? []
        guard let file = files.sorted().first(where: { $0.hasSuffix("-\(name).png") }) else { return nil }
        return UIImage(contentsOfFile: directory.appendingPathComponent(file).path)
    }
}
