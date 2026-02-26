import Foundation

// MARK: - Chat Completions

struct ChatCompletionRequest: Encodable {
    let model: String = "gpt-4o"
    let messages: [ChatMessage]
    let stream: Bool = true

    struct ChatMessage: Codable {
        let role: String
        let content: String
    }
}

struct ChatCompletionChunk: Decodable {
    let choices: [Choice]

    struct Choice: Decodable {
        let delta: Delta
        let finishReason: String?

        enum CodingKeys: String, CodingKey {
            case delta
            case finishReason = "finish_reason"
        }
    }

    struct Delta: Decodable {
        let role: String?
        let content: String?
    }
}

// MARK: - Whisper Transcription Response

struct TranscriptionResponse: Decodable {
    let text: String
}

// MARK: - TTS Request

struct TTSRequest: Encodable {
    let model: String = "tts-1"
    let input: String
    let voice: String = "alloy"
    let responseFormat: String = "mp3"

    enum CodingKeys: String, CodingKey {
        case model, input, voice
        case responseFormat = "response_format"
    }
}
