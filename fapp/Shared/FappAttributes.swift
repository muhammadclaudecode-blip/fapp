import ActivityKit
import Foundation

struct FappAttributes: ActivityAttributes {
    let appName: String

    struct ContentState: Codable, Hashable {
        let statusText: String
        let lastMessage: String
        let isRecording: Bool
    }
}
