import SwiftUI

struct PushToTalkButton: View {
    let isRecording: Bool
    let isDisabled: Bool
    let onPress: () -> Void
    let onRelease: () -> Void

    @State private var isPressed = false

    var body: some View {
        Circle()
            .fill(isRecording ? Color.red : Color.blue)
            .frame(width: 80, height: 80)
            .overlay {
                Image(systemName: isRecording ? "waveform" : "mic.fill")
                    .font(.title)
                    .foregroundStyle(.white)
                    .symbolEffect(.variableColor, isActive: isRecording)
            }
            .scaleEffect(isPressed ? 1.15 : 1.0)
            .animation(.spring(response: 0.3), value: isPressed)
            .opacity(isDisabled ? 0.5 : 1.0)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        guard !isDisabled, !isPressed else { return }
                        isPressed = true
                        onPress()
                    }
                    .onEnded { _ in
                        guard isPressed else { return }
                        isPressed = false
                        onRelease()
                    }
            )
            .accessibilityLabel("Push to talk")
            .accessibilityHint(isRecording ? "Release to send" : "Press and hold to record")
    }
}
