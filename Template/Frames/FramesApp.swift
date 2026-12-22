import SwiftUI

/// Step 2 of the pipeline: an app whose only job is to lay out App Store screenshots in SwiftUI.
///
/// Run it normally to see every page in a scaled-down gallery while you design. `fastlane frame` launches it with
/// `-FramesRender <folder>`: it writes every page as a PNG at the exact App Store pixel size, then quits.
@main
struct FramesApp: App {
    var body: some Scene {
        WindowGroup {
            GalleryView()
                .task {
                    guard let folder = LaunchArguments.value(for: "-FramesRender") else { return }
                    let failures = await ScreenshotRenderer.render(into: folder)
                    exit(failures == 0 ? 0 : 1)
                }
        }
    }
}

/// Values the fastlane lane passes on launch, like `-RawScreenshots /path`.
enum LaunchArguments {
    static func value(for flag: String) -> String? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: flag), index + 1 < arguments.count else { return nil }
        return arguments[index + 1]
    }

    /// The fastlane language (`en-US`, `es-ES`…), which is also the raw-screenshots folder name. Fastlane passes it
    /// as `-AppleLocale`; previews and plain runs fall back to English.
    static var language: String {
        value(for: "-AppleLocale")?.replacingOccurrences(of: "\"", with: "") ?? "en-US"
    }
}
