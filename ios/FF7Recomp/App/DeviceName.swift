import UIKit

enum Device {
    /// "iPhone" or "iPad", for text that names the device ("On My iPad" in the Files app).
    @MainActor static var name: String {
        UIDevice.current.model.hasPrefix("iPad") ? "iPad" : "iPhone"
    }
}
