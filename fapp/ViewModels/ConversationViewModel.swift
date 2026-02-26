import Foundation
import Observation

@Observable
@MainActor
final class ConversationViewModel {

    // MARK: - State

    var messages: [Message] = []
    var state: ConversationState = .idle
    var hasAPIKey: Bool = false

    // MARK: - Private

    private let recorder = AudioRecordingService()
    private let player = AudioPlaybackService()
    private let liveActivity = LiveActivityService()
    private var apiKey: String = ""
    private var conversationHistory: [ChatCompletionRequest.ChatMessage] = [
        .init(role: "system", content: """
        You are a helpful voice assistant. Keep responses concise and conversational, \
        as they will be spoken aloud. Aim for 1-3 sentences unless the user asks \
        for detail.
        """)
    ]

    // MARK: - Lifecycle

    func checkAPIKey() {
        if let key = KeychainService.retrieve() {
            apiKey = key
            hasAPIKey = true
        }
    }

    func saveAPIKey(_ key: String) {
        do {
            try KeychainService.save(apiKey: key)
            apiKey = key
            hasAPIKey = true
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    func setupAudio() async {
        let granted = await recorder.requestPermission()
        guard granted else {
            state = .error("Microphone permission denied")
            return
        }
        do {
            try recorder.configureSession()
        } catch {
            state = .error("Audio setup failed: \(error.localizedDescription)")
        }
    }

    func startSession() {
        liveActivity.start(state: .idle)
    }

    func endSession() {
        liveActivity.end()
    }

    // MARK: - Push-to-Talk

    func startRecording() {
        guard state == .idle || state == .speaking else { return }

        player.stop()

        do {
            try recorder.startRecording()
            state = .recording
            liveActivity.update(state: .recording)
        } catch {
            state = .error("Recording failed: \(error.localizedDescription)")
        }
    }

    func stopRecordingAndProcess() {
        guard state == .recording else { return }

        let audioData = recorder.stopRecording()
        state = .transcribing
        liveActivity.update(state: .transcribing)

        Task {
            await processVoiceInput(audioData: audioData)
        }
    }

    // MARK: - Voice Pipeline

    private func processVoiceInput(audioData: Data) async {
        do {
            // Step 1: Transcribe with Whisper
            let transcription = try await OpenAIService.transcribe(
                audioData: audioData,
                apiKey: apiKey
            )

            guard !transcription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                state = .idle
                liveActivity.update(state: .idle)
                return
            }

            // Add user message
            let userMessage = Message(role: .user, content: transcription)
            messages.append(userMessage)
            conversationHistory.append(
                .init(role: "user", content: transcription)
            )

            // Cap conversation history at 20 messages (plus system prompt)
            if conversationHistory.count > 21 {
                conversationHistory = [conversationHistory[0]]
                    + conversationHistory.suffix(20)
            }

            // Step 2: Stream Chat Completion
            state = .thinking
            liveActivity.update(state: .thinking)

            var fullResponse = ""
            let stream = OpenAIService.streamChatCompletion(
                messages: conversationHistory,
                apiKey: apiKey
            )

            let assistantMessage = Message(role: .assistant, content: "")
            messages.append(assistantMessage)
            let assistantIndex = messages.count - 1

            for try await chunk in stream {
                fullResponse += chunk
                messages[assistantIndex].content = fullResponse
            }

            conversationHistory.append(
                .init(role: "assistant", content: fullResponse)
            )

            // Step 3: Text-to-Speech
            state = .speaking
            liveActivity.update(state: .speaking, lastMessage: fullResponse)

            let speechData = try await OpenAIService.textToSpeech(
                text: fullResponse,
                apiKey: apiKey
            )

            await player.play(data: speechData)

            state = .idle
            liveActivity.update(state: .idle)

        } catch {
            state = .error(error.localizedDescription)
            liveActivity.update(state: .error(error.localizedDescription))

            try? await Task.sleep(for: .seconds(3))
            state = .idle
            liveActivity.update(state: .idle)
        }
    }
}
