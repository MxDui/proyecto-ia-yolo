import Foundation

extension Bundle {
    var buildVersion: String {
        infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
}

