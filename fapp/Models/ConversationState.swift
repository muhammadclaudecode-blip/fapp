import Foundation

enum ConversationState: Equatable {
    case idle
    case recording
    case transcribing
    case thinking
    case speaking
    case error(String)

    var displayText: String {
        switch self {
        case .idle: return "Tap and hold to talk"
        case .recording: return "Listening..."
        case .transcribing: return "Processing speech..."
        case .thinking: return "Thinking..."
        case .speaking: return "Speaking..."
        case .error(let msg): return "Error: \(msg)"
        }
    }

    var allowsRecording: Bool {
        switch self {
        case .idle, .speaking: return true
        default: return false
        }
    }
}
