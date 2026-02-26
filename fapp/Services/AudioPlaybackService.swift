import AVFoundation
import Foundation

@MainActor
final class AudioPlaybackService: NSObject, AVAudioPlayerDelegate {

    private var audioPlayer: AVAudioPlayer?
    private var playbackContinuation: CheckedContinuation<Void, Never>?

    func play(data: Data) async {
        audioPlayer?.stop()

        do {
            audioPlayer = try AVAudioPlayer(data: data)
            audioPlayer?.delegate = self

            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                self.playbackContinuation = continuation
                audioPlayer?.play()
            }
        } catch {
            print("Playback error: \(error)")
        }
    }

    func stop() {
        audioPlayer?.stop()
        playbackContinuation?.resume()
        playbackContinuation = nil
    }

    // MARK: - AVAudioPlayerDelegate

    nonisolated func audioPlayerDidFinishPlaying(
        _ player: AVAudioPlayer,
        successfully flag: Bool
    ) {
        Task { @MainActor in
            playbackContinuation?.resume()
            playbackContinuation = nil
        }
    }
}
