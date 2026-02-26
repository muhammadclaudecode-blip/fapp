import ActivityKit
import Foundation

@MainActor
final class LiveActivityService {

    private var currentActivity: Activity<FappAttributes>?

    func start(state: ConversationState) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("Live Activities not enabled")
            return
        }

        let attributes = FappAttributes(appName: "fapp")
        let contentState = FappAttributes.ContentState(
            statusText: state.displayText,
            lastMessage: "",
            isRecording: false
        )

        do {
            let content = ActivityContent(
                state: contentState,
                staleDate: nil
            )
            currentActivity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
        } catch {
            print("Failed to start Live Activity: \(error)")
        }
    }

    func update(state: ConversationState, lastMessage: String = "") {
        guard let activity = currentActivity else { return }

        let contentState = FappAttributes.ContentState(
            statusText: state.displayText,
            lastMessage: String(lastMessage.prefix(50)),
            isRecording: state == .recording
        )

        Task {
            let content = ActivityContent(
                state: contentState,
                staleDate: nil
            )
            await activity.update(content)
        }
    }

    func end() {
        guard let activity = currentActivity else { return }

        let finalState = FappAttributes.ContentState(
            statusText: "Session ended",
            lastMessage: "",
            isRecording: false
        )

        Task {
            let content = ActivityContent(
                state: finalState,
                staleDate: nil
            )
            await activity.end(content, dismissalPolicy: .immediate)
            currentActivity = nil
        }
    }
}
