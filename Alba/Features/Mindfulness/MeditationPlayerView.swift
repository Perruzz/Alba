import Combine
import SwiftData
import SwiftUI
import UniformTypeIdentifiers

struct MeditationPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager

    let meditation: GuidedMeditation

    @StateObject private var audioService = AmbientAudioService()
    @State private var soundscape: SoundscapeType
    @State private var voiceEnabled = true
    @State private var isPlaying = false
    @State private var elapsedSeconds = 0
    @State private var moodBefore = 3
    @State private var moodAfter = 4
    @State private var showCompletion = false
    @State private var showAudioPicker = false
    @State private var spokenCueSeconds: Set<Int> = []

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(meditation: GuidedMeditation) {
        self.meditation = meditation
        _soundscape = State(initialValue: meditation.defaultSoundscape)
    }

    private var totalSeconds: Int { meditation.durationMinutes * 60 }
    private var remainingSeconds: Int { max(0, totalSeconds - elapsedSeconds) }

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                if showCompletion {
                    completionCard
                } else {
                    Text(meditation.themeLabel)
                        .font(AlbaTypography.caption.weight(.semibold))
                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)

                    BreathingLotusView(
                        pattern: meditation.breathingPattern,
                        isPlaying: isPlaying,
                        elapsedSeconds: elapsedSeconds
                    )
                    .frame(height: 230)

                    Text(formatTimer(remainingSeconds))
                        .font(AlbaTypography.timer)
                        .foregroundStyle(AlbaTheme.textPrimary)
                        .monospacedDigit()

                    if let currentCue = currentCueText {
                        Text(currentCue)
                            .font(AlbaTypography.quote)
                            .foregroundStyle(AlbaTheme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 26)
                            .frame(minHeight: 54)
                    }

                    // Soundscape & controllo audio
                    AlbaCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Atmosfera sonora")
                                    .font(AlbaTypography.caption.weight(.semibold))
                                Spacer()
                                Toggle("Voce guida", isOn: $voiceEnabled)
                                    .labelsHidden()
                                Text(voiceEnabled ? "Voce attiva" : "Solo musica")
                                    .font(AlbaTypography.micro)
                                    .foregroundStyle(AlbaTheme.textSecondary)
                            }
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(SoundscapeType.allCases) { sc in
                                        let picked = soundscape == sc
                                        Button {
                                            soundscape = sc
                                            if isPlaying {
                                                audioService.startSoundscape(sc)
                                            }
                                        } label: {
                                            Label(sc.label, systemImage: sc.icon)
                                                .font(AlbaTypography.micro.weight(.medium))
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 7)
                                                .foregroundStyle(picked ? Color.white : AlbaTheme.textPrimary)
                                                .background(Capsule().fill(picked ? AlbaTheme.accentPrimaryDeep : AlbaTheme.surfaceSecondary))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                    Button {
                                        showAudioPicker = true
                                    } label: {
                                        Label("Audio locale", systemImage: "music.note")
                                            .font(AlbaTypography.micro.weight(.medium))
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 7)
                                            .foregroundStyle(AlbaTheme.textPrimary)
                                            .background(Capsule().fill(AlbaTheme.surfaceSecondary))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 18)

                    if !isPlaying && elapsedSeconds == 0 {
                        HStack {
                            Text("Umore prima: \(moodBefore)/5")
                                .font(AlbaTypography.caption)
                            Spacer()
                            Stepper("", value: $moodBefore, in: 1...5)
                                .labelsHidden()
                        }
                        .padding(.horizontal, 24)
                    }

                    HStack(spacing: 12) {
                        AlbaPrimaryButton(
                            title: isPlaying ? "Pausa" : (elapsedSeconds == 0 ? "Inizia meditazione" : "Riprendi"),
                            icon: isPlaying ? "pause.fill" : "play.fill"
                        ) {
                            togglePlayback()
                        }
                        if elapsedSeconds >= 10 {
                            AlbaSecondaryButton(title: "Concludi") {
                                finishSession()
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                }

                Spacer(minLength: 8)
            }
            .padding(.top, 10)
            .albaPageBackground()
            .navigationTitle(meditation.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Chiudi") {
                        audioService.stopAll()
                        dismiss()
                    }
                }
            }
            .fileImporter(isPresented: $showAudioPicker, allowedContentTypes: [.audio]) { result in
                if case .success(let url) = result {
                    _ = url.startAccessingSecurityScopedResource()
                    audioService.playCustomAudio(url: url)
                }
            }
            .onReceive(timer) { _ in
                guard isPlaying, !showCompletion else { return }
                elapsedSeconds += 1
                triggerCueIfNeeded(at: elapsedSeconds)
                if elapsedSeconds >= totalSeconds {
                    finishSession()
                }
            }
            .onDisappear {
                audioService.stopAll()
            }
        }
    }

    private var currentCueText: String? {
        meditation.cues.last(where: { $0.atSecond <= elapsedSeconds })?.text ?? meditation.subtitle
    }

    private var completionCard: some View {
        VStack(spacing: 18) {
            WellnessTreeCanvas(stage: .fioritura, isInAutumnalRest: false, interactive: false)
                .frame(height: 190)
            Text("Momento custodito")
                .font(AlbaTypography.heroTitle)
                .foregroundStyle(AlbaTheme.textPrimary)
            Text("Hai dedicato \(max(1, elapsedSeconds / 60)) minuti al tuo respiro.")
                .font(AlbaTypography.body)
                .foregroundStyle(AlbaTheme.textSecondary)
            AlbaCard {
                Stepper("Come ti senti adesso? \(moodAfter)/5", value: $moodAfter, in: 1...5)
                    .font(AlbaTypography.bodyMedium)
            }
            .padding(.horizontal, 18)
            AlbaPrimaryButton(title: "Salva sessione (+25 linfa)", icon: "leaf.fill") {
                let log = MeditationSessionLog(
                    meditationId: meditation.id,
                    title: meditation.title,
                    durationMinutes: max(1, elapsedSeconds / 60),
                    soundscape: soundscape,
                    moodBefore: moodBefore,
                    moodAfter: moodAfter
                )
                modelContext.insert(log)
                progressManager.awardSap(action: .meditationCompleted, note: meditation.title, in: modelContext)
                dismiss()
            }
            .padding(.horizontal, 18)
        }
    }

    private func togglePlayback() {
        isPlaying.toggle()
        if isPlaying {
            audioService.startSoundscape(soundscape)
            triggerCueIfNeeded(at: elapsedSeconds)
        } else {
            audioService.stopAll()
        }
    }

    private func triggerCueIfNeeded(at second: Int) {
        guard voiceEnabled else { return }
        if let cue = meditation.cues.first(where: { $0.atSecond == second }), !spokenCueSeconds.contains(second) {
            spokenCueSeconds.insert(second)
            audioService.speak(cue.text)
        } else if second == 0, let first = meditation.cues.first, !spokenCueSeconds.contains(first.atSecond), first.atSecond <= 3 {
            spokenCueSeconds.insert(first.atSecond)
            audioService.speak(first.text)
        }
    }

    private func finishSession() {
        isPlaying = false
        audioService.stopAll()
        showCompletion = true
        HapticService.shared.notification(.success)
    }

    private func formatTimer(_ secs: Int) -> String {
        String(format: "%02d:%02d", secs / 60, secs % 60)
    }
}

private struct BreathingLotusView: View {
    let pattern: BreathingPattern
    let isPlaying: Bool
    let elapsedSeconds: Int

    private var phaseLabelAndScale: (String, Double) {
        guard isPlaying else { return ("Premi Inizia", 0.65) }
        let cycle = max(1, pattern.cycleDuration)
        let pos = Double(elapsedSeconds).truncatingRemainder(dividingBy: cycle)
        if pos < pattern.inhaleSeconds {
            let p = pos / max(0.5, pattern.inhaleSeconds)
            return ("Inspira", 0.58 + 0.40 * p)
        } else if pos < pattern.inhaleSeconds + pattern.holdInSeconds {
            return ("Trattieni", 0.98)
        } else if pos < pattern.inhaleSeconds + pattern.holdInSeconds + pattern.exhaleSeconds {
            let p = (pos - pattern.inhaleSeconds - pattern.holdInSeconds) / max(0.5, pattern.exhaleSeconds)
            return ("Espira", 0.98 - 0.40 * p)
        } else {
            return ("Quiete", 0.58)
        }
    }

    var body: some View {
        let (label, scale) = phaseLabelAndScale
        ZStack {
            ForEach(0..<3, id: \.self) { ring in
                Circle()
                    .fill(AlbaTheme.accentPrimary.opacity(0.14 - Double(ring) * 0.03))
                    .frame(width: 210 - CGFloat(ring) * 28, height: 210 - CGFloat(ring) * 28)
                    .scaleEffect(scale)
                    .animation(.easeInOut(duration: 1.0), value: scale)
            }
            Circle()
                .fill(
                    RadialGradient(
                        colors: [AlbaTheme.sunriseGlow.opacity(0.6), AlbaTheme.accentPrimary.opacity(0.45)],
                        center: .center,
                        startRadius: 10,
                        endRadius: 80
                    )
                )
                .frame(width: 120, height: 120)
                .scaleEffect(scale)
                .animation(.easeInOut(duration: 1.0), value: scale)

            Text(label)
                .font(AlbaTypography.sectionTitle)
                .foregroundStyle(AlbaTheme.textPrimary)
        }
    }
}
