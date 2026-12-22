import SwiftUI

/// One App Store screenshot size. Add a case per size you ship (iPad 13", Apple Watch…) and give it pages.
enum ScreenshotSet: String, CaseIterable {
    /// 6.9" iPhone, 1320 × 2868: the App Store's base iPhone size. It scales it down for smaller iPhones.
    case iPhone69

    var pixelSize: CGSize {
        switch self {
        case .iPhone69: CGSize(width: 1320, height: 2868)
        }
    }

    /// File name prefix: "<name>-NN.png". `deliver` reads the device from the image size and the order from the name.
    var outputName: String {
        switch self {
        case .iPhone69: "iPhone 6.9"
        }
    }
}
