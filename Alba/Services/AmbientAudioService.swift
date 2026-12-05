import AVFoundation
import Foundation

@MainActor
final class AmbientAudioService: NSObject, ObservableObject {
    @Published var isPlayingSoundscape = false
    @Published var activeSoundscape: SoundscapeType = .pioggiaCalda
    @Published var isSpeaking = false
    @Published var volume: Float = 0.45 {
        didSet {
            engine?.mainMixerNode.outputVolume = volume
            customPlayer?.volume = volume
        }
    }

    private var engine: AVAudioEngine?
    private var sourceNode: AVAudioSourceNode?
    private var customPlayer: AVAudioPlayer?
    private let synthesizer = AVSpeechSynthesizer()

    private var phaseA: Float = 0
    private var phaseB: Float = 0
    private var noiseState: UInt32 = 0x1357_2468
    private var brownNoise: Float = 0

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func startSoundscape(_ type: SoundscapeType) {
        stopSoundscape()
        activeSoundscape = type
        guard type != .silenzio else {
            isPlayingSoundscape = false
            return
        }

        configureAudioSession()

        let audioEngine = AVAudioEngine()
        let outputFormat = audioEngine.outputNode.outputFormat(forBus: 0)
        guard outputFormat.sampleRate > 0 else {
            // Simulatore o hardware senza output audio attivo
            isPlayingSoundscape = false
            return
        }

        let sampleRate = Float(outputFormat.sampleRate)
        let format = AVAudioFormat(standardFormatWithSampleRate: Double(sampleRate), channels: 1)

        let node = AVAudioSourceNode { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            guard let self else { return noErr }
            let ablPointer = UnsafeMutableAudioBufferListPointer(audioBufferList)
            let count = Int(frameCount)

            for frame in 0..<count {
                let sample = self.nextSample(for: type, sampleRate: sampleRate)
                for buffer in ablPointer {
                    if let ptr = buffer.mData?.assumingMemoryBound(to: Float.self) {
                        ptr[frame] = sample
                    }
                }
            }
            return noErr
        }

        audioEngine.attach(node)
        audioEngine.connect(node, to: audioEngine.mainMixerNode, format: format)
        audioEngine.mainMixerNode.outputVolume = volume

        do {
            try audioEngine.start()
            self.engine = audioEngine
            self.sourceNode = node
            self.isPlayingSoundscape = true
        } catch {
            self.isPlayingSoundscape = false
        }
    }

    func playCustomAudio(url: URL) {
        stopSoundscape()
        configureAudioSession()
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = -1
            player.volume = volume
            player.play()
            customPlayer = player
            isPlayingSoundscape = true
        } catch {
            isPlayingSoundscape = false
        }
    }

    func stopSoundscape() {
        engine?.stop()
        engine = nil
        sourceNode = nil
        customPlayer?.stop()
        customPlayer = nil
        isPlayingSoundscape = false
    }

    func speak(_ text: String) {
        configureAudioSession()
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .word)
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "it-IT")
        utterance.rate = 0.44
        utterance.pitchMultiplier = 0.96
        utterance.volume = 0.9
        isSpeaking = true
        synthesizer.speak(utterance)
    }

    func stopSpeaking() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }

    func stopAll() {
        stopSoundscape()
        stopSpeaking()
    }

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.mixWithOthers])
        try? session.setActive(true)
    }

    private func nextSample(for type: SoundscapeType, sampleRate: Float) -> Float {
        switch type {
        case .silenzio:
            return 0
        case .armonia432:
            let dt = 1.0 / sampleRate
            phaseA += 2 * .pi * 216.0 * dt
            phaseB += 2 * .pi * 432.0 * dt
            if phaseA > 2 * .pi { phaseA -= 2 * .pi }
            if phaseB > 2 * .pi { phaseB -= 2 * .pi }
            return (sin(phaseA) * 0.08 + sin(phaseB) * 0.04)
        case .pioggiaCalda:
            let white = nextWhiteNoise()
            brownNoise = (brownNoise + 0.035 * white) / 1.035
            return brownNoise * 0.25 + white * 0.018
        case .ventoFoglie:
            let white = nextWhiteNoise()
            brownNoise = (brownNoise + 0.015 * white) / 1.015
            phaseA += 2 * .pi * 0.14 / sampleRate
            if phaseA > 2 * .pi { phaseA -= 2 * .pi }
            let swell = 0.55 + 0.45 * sin(phaseA)
            return brownNoise * 0.28 * swell
        }
    }

    private func nextWhiteNoise() -> Float {
        noiseState = noiseState &* 1664525 &+ 1013904223
        let normalized = Float(noiseState & 0xFFFF) / Float(0xFFFF)
        return normalized * 2.0 - 1.0
    }
}

extension AmbientAudioService: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor [weak self] in
            self?.isSpeaking = false
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor [weak self] in
            self?.isSpeaking = false
        }
    }
}
