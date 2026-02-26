import ActivityKit
import SwiftUI
import WidgetKit

struct FappLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FappAttributes.self) { context in
            // Lock Screen / Banner presentation
            // This is what shows on iPhone 13 Pro Max (no Dynamic Island)
            HStack(spacing: 12) {
                Circle()
                    .fill(context.state.isRecording ? Color.red : Color.blue)
                    .frame(width: 12, height: 12)

                VStack(alignment: .leading, spacing: 2) {
                    Text(context.attributes.appName)
                        .font(.headline)
                        .fontWeight(.semibold)

                    Text(context.state.statusText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    if !context.state.lastMessage.isEmpty {
                        Text(context.state.lastMessage)
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                            .lineLimit(1)
                    }
                }

                Spacer()

                Image(systemName: context.state.isRecording ? "waveform" : "mic.fill")
                    .font(.title2)
                    .foregroundStyle(context.state.isRecording ? .red : .blue)
            }
            .padding()
            .activityBackgroundTint(.black.opacity(0.8))

        } dynamicIsland: { context in
            // Dynamic Island config (required by API, won't render on iPhone 13 Pro Max)
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "mic.fill")
                        .foregroundStyle(.blue)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.statusText)
                        .font(.caption)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if !context.state.lastMessage.isEmpty {
                        Text(context.state.lastMessage)
                            .font(.caption2)
                            .lineLimit(2)
                    }
                }
            } compactLeading: {
                Image(systemName: "mic.fill")
                    .foregroundStyle(.blue)
            } compactTrailing: {
                Text(context.state.statusText)
                    .font(.caption2)
            } minimal: {
                Image(systemName: "mic.fill")
                    .foregroundStyle(.blue)
            }
        }
    }
}
