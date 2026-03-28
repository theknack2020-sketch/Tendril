import AVFoundation

@MainActor
final class SoundManager {
    static let shared = SoundManager()

    private(set) var isEnabled: Bool = UserDefaults.standard.object(forKey: "soundEnabled") as? Bool ?? true

    private var players: [String: AVAudioPlayer] = [:]

    private init() {
        configureAudioSession()
    }

    // MARK: - Public API

    func playSaveSuccess() {
        guard isEnabled else { return }
        playSystemSound(id: 1004) // Tock
    }

    func playDelete() {
        guard isEnabled else { return }
        playSystemSound(id: 1155) // Short swoosh
    }

    func playError() {
        guard isEnabled else { return }
        playSystemSound(id: 1073) // Error tone
    }

    func playCelebration() {
        guard isEnabled else { return }
        playSystemSound(id: 1025) // Fanfare-like
    }

    func playTransition() {
        guard isEnabled else { return }
        playSystemSound(id: 1104) // Subtle click
    }

    func playComplete() {
        guard isEnabled else { return }
        playSystemSound(id: 1057) // Positive ding
    }

    // MARK: - Toggle

    func setEnabled(_ enabled: Bool) {
        isEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: "soundEnabled")
    }

    // MARK: - Private

    private func configureAudioSession() {
        try? AVAudioSession.sharedInstance().setCategory(
            .ambient,
            mode: .default,
            options: [.mixWithOthers]
        )
    }

    private func playSystemSound(id: SystemSoundID) {
        AudioServicesPlaySystemSound(id)
    }
}
