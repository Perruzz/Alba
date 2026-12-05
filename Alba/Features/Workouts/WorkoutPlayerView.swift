import AVKit
import Combine
import SwiftData
import SwiftUI

struct WorkoutPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager

    let routine: MicroWorkoutRoutine

    @State private var currentStepIndex = 0
    @State private var secondsRemaining: Int
    @State private var isRunning = true
    @State private var isFinished = false
    @State private var voiceCoachEnabled = false
    @State private var perceivedEffort = 3
    @StateObject private var audioService = AmbientAudioService()

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(routine: MicroWorkoutRoutine) {
        self.routine = routine
        _secondsRemaining = State(initialValue: routine.steps.first?.durationSeconds ?? 60)
    }

    private var currentStep: WorkoutStep {
        routine.steps[min(currentStepIndex, max(0, routine.steps.count - 1))]
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                // Step indicators per fase (Riscaldamento → Esercizi/Pause → Defaticamento)
                HStack(spacing: 5) {
                    ForEach(Array(routine.steps.enumerated()), id: \.offset) { idx, step in
                        Capsule()
                            .fill(idx < currentStepIndex ? AlbaTheme.accentPrimaryDeep : (idx == currentStepIndex ? AlbaTheme.accentWarm : AlbaTheme.surfaceSecondary))
                            .frame(height: 6)
                    }
                }
                .padding(.horizontal, 20)

                HStack {
                    AlbaStatusBadge(
                        text: currentStep.phase.label,
                        tone: currentStep.phase == .pausa ? .neutral : (currentStep.phase == .defaticamento ? .optimal : .warning)
                    )
                    Spacer()
                    Text("Fase \(currentStepIndex + 1)/\(routine.steps.count)")
                        .font(AlbaTypography.caption)
                        .foregroundStyle(AlbaTheme.textSecondary)
                }
                .padding(.horizontal, 20)

                if isFinished {
                    completedView
                } else {
                    activePlayerView
                }

                Spacer(minLength: 10)
            }
            .padding(.top, 12)
            .albaPageBackground()
            .navigationTitle(routine.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Chiudi") {
                        audioService.stopAll()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        voiceCoachEnabled.toggle()
                        if voiceCoachEnabled {
                            audioService.speak("\(currentStep.title). \(currentStep.instruction)")
                        } else {
                            audioService.stopSpeaking()
                        }
                    } label: {
                        Image(systemName: voiceCoachEnabled ? "speaker.wave.2.fill" : "speaker.slash")
                            .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                    }
                }
            }
            .onReceive(timer) { _ in
                guard isRunning, !isFinished else { return }
                if secondsRemaining > 1 {
                    secondsRemaining -= 1
                } else {
                    advanceStep()
                }
            }
            .onDisappear {
                audioService.stopAll()
            }
        }
    }

    private var activePlayerView: some View {
        VStack(spacing: 16) {
            // Player visuale: AVPlayer se presente URL video, altrimenti guida vettoriale animata
            ZStack {
                if let urlStr = routine.videoURLString, let url = URL(string: urlStr) {
                    VideoPlayer(player: AVPlayer(url: url))
                        .frame(height: 220)
                        .clipShape(RoundedRectangle(cornerRadius: AlbaRadius.md, style: .continuous))
                } else {
                    WorkoutPoseCanvas(poseKind: currentStep.poseKind, isAnimating: isRunning)
                        .frame(height: 210)
                        .background(
                            RoundedRectangle(cornerRadius: AlbaRadius.md, style: .continuous)
                                .fill(AlbaTheme.surfaceElevated)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: AlbaRadius.md, style: .continuous)
                                .strokeBorder(AlbaTheme.divider, lineWidth: 1)
                        )
                }
            }
            .padding(.horizontal, 20)

            Text(formatTimer(secondsRemaining))
                .font(AlbaTypography.timer)
                .foregroundStyle(AlbaTheme.textPrimary)
                .monospacedDigit()

            VStack(spacing: 6) {
                Text(currentStep.title)
                    .font(AlbaTypography.title)
                    .foregroundStyle(AlbaTheme.textPrimary)
                    .multilineTextAlignment(.center)
                Text(currentStep.instruction)
                    .font(AlbaTypography.body)
                    .foregroundStyle(AlbaTheme.textSecondary)
                    .multilineTextAlignment(.center)
                Label(currentStep.breathingCue, systemImage: "wind")
                    .font(AlbaTypography.caption.weight(.semibold))
                    .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                    .padding(.top, 2)
            }
            .padding(.horizontal, 24)

            HStack(spacing: 14) {
                AlbaSecondaryButton(title: "Precedente", icon: "backward.fill") {
                    if currentStepIndex > 0 {
                        currentStepIndex -= 1
                        secondsRemaining = currentStep.durationSeconds
                    }
                }
                AlbaPrimaryButton(
                    title: isRunning ? "Pausa" : "Riprendi",
                    icon: isRunning ? "pause.fill" : "play.fill",
                    isFullWidth: true
                ) {
                    isRunning.toggle()
                }
                AlbaSecondaryButton(title: "Salta", icon: "forward.fill") {
                    advanceStep()
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var completedView: some View {
        VStack(spacing: 18) {
            WellnessTreeCanvas(stage: .fioritura, isInAutumnalRest: false, interactive: false)
                .frame(height: 190)
            Text("Sessione completata!")
                .font(AlbaTypography.heroTitle)
                .foregroundStyle(AlbaTheme.textPrimary)
            Text("\(routine.formattedDuration) · ~\(routine.estimatedCalories) kcal · Ottimo nutrimento per postura ed energia.")
                .font(AlbaTypography.body)
                .foregroundStyle(AlbaTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            AlbaCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Sforzo percepito: \(perceivedEffort)/5")
                        .font(AlbaTypography.bodyMedium)
                    Stepper("Regola intensità percepita", value: $perceivedEffort, in: 1...5)
                        .font(AlbaTypography.caption)
                }
            }
            .padding(.horizontal, 20)

            AlbaPrimaryButton(title: "Salva nel diario (+30 linfa)", icon: "leaf.fill") {
                let log = WorkoutLog(
                    routineId: routine.id,
                    title: routine.title,
                    category: routine.category,
                    durationSeconds: routine.totalDurationSeconds,
                    estimatedCalories: routine.estimatedCalories,
                    perceivedEffort: perceivedEffort
                )
                modelContext.insert(log)
                progressManager.awardSap(action: .workoutCompleted, note: routine.title, in: modelContext)
                dismiss()
            }
            .padding(.horizontal, 20)
        }
    }

    private func advanceStep() {
        HapticService.shared.impact(.medium)
        if currentStepIndex + 1 < routine.steps.count {
            currentStepIndex += 1
            secondsRemaining = currentStep.durationSeconds
            if voiceCoachEnabled {
                audioService.speak("\(currentStep.title). \(currentStep.instruction)")
            }
        } else {
            isRunning = false
            isFinished = true
            HapticService.shared.notification(.success)
        }
    }

    private func formatTimer(_ totalSeconds: Int) -> String {
        let m = totalSeconds / 60
        let s = totalSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}

private struct WorkoutPoseCanvas: View {
    let poseKind: WorkoutPoseKind
    let isAnimating: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let t = isAnimating ? timeline.date.timeIntervalSinceReferenceDate : 0
            let wave = sin(t * 2.1)

            Canvas { ctx, size in
                let cx = size.width / 2
                let floorY = size.height * 0.78

                // Tappetino caldo
                let matRect = CGRect(x: cx - 95, y: floorY, width: 190, height: 10)
                ctx.fill(Path(roundedRect: matRect, cornerRadius: 5), with: .color(AlbaTheme.accentPrimary.opacity(0.35)))

                let bodyColor = AlbaTheme.accentPrimaryDeep
                let stroke = StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round)

                var figure = Path()
                let headCenter: CGPoint

                switch poseKind {
                case .breathWarmup:
                    let lift = wave * 12
                    headCenter = CGPoint(x: cx, y: floorY - 108)
                    figure.move(to: CGPoint(x: cx - 14, y: floorY))
                    figure.addLine(to: CGPoint(x: cx - 6, y: floorY - 46))
                    figure.addLine(to: CGPoint(x: cx + 6, y: floorY - 46))
                    figure.addLine(to: CGPoint(x: cx + 14, y: floorY))
                    figure.move(to: CGPoint(x: cx, y: floorY - 46))
                    figure.addLine(to: CGPoint(x: cx, y: floorY - 92))
                    figure.move(to: CGPoint(x: cx - 34, y: floorY - 78 - lift))
                    figure.addLine(to: CGPoint(x: cx, y: floorY - 86))
                    figure.addLine(to: CGPoint(x: cx + 34, y: floorY - 78 - lift))

                case .squatFlow:
                    let drop = (wave * 0.5 + 0.5) * 26
                    headCenter = CGPoint(x: cx, y: floorY - 105 + drop)
                    figure.move(to: CGPoint(x: cx - 22, y: floorY))
                    figure.addLine(to: CGPoint(x: cx - 24, y: floorY - 38 + drop * 0.5))
                    figure.addLine(to: CGPoint(x: cx, y: floorY - 48 + drop))
                    figure.addLine(to: CGPoint(x: cx + 24, y: floorY - 38 + drop * 0.5))
                    figure.addLine(to: CGPoint(x: cx + 22, y: floorY))
                    figure.move(to: CGPoint(x: cx, y: floorY - 48 + drop))
                    figure.addLine(to: CGPoint(x: cx, y: floorY - 90 + drop))
                    figure.move(to: CGPoint(x: cx, y: floorY - 82 + drop))
                    figure.addLine(to: CGPoint(x: cx + 36, y: floorY - 82 + drop))

                case .plankCore:
                    let hover = wave * 4
                    headCenter = CGPoint(x: cx - 54, y: floorY - 38 + hover)
                    figure.move(to: CGPoint(x: cx - 44, y: floorY))
                    figure.addLine(to: CGPoint(x: cx - 42, y: floorY - 28 + hover))
                    figure.addLine(to: CGPoint(x: cx + 48, y: floorY - 18 + hover))
                    figure.addLine(to: CGPoint(x: cx + 62, y: floorY))

                case .catCow:
                    let arch = wave * 12
                    headCenter = CGPoint(x: cx - 46, y: floorY - 56 - arch * 0.4)
                    figure.move(to: CGPoint(x: cx - 34, y: floorY))
                    figure.addLine(to: CGPoint(x: cx - 34, y: floorY - 44))
                    figure.addQuadCurve(to: CGPoint(x: cx + 32, y: floorY - 44), control: CGPoint(x: cx, y: floorY - 52 + arch))
                    figure.addLine(to: CGPoint(x: cx + 32, y: floorY))

                case .bridgeGlute:
                    let lift = (wave * 0.5 + 0.5) * 24
                    headCenter = CGPoint(x: cx - 58, y: floorY - 12)
                    figure.move(to: CGPoint(x: cx - 46, y: floorY - 8))
                    figure.addLine(to: CGPoint(x: cx + 6, y: floorY - 14 - lift))
                    figure.addLine(to: CGPoint(x: cx + 34, y: floorY - 36 - lift * 0.4))
                    figure.addLine(to: CGPoint(x: cx + 46, y: floorY))

                case .twistStretch:
                    let lean = wave * 10
                    headCenter = CGPoint(x: cx + lean * 0.5, y: floorY - 84)
                    figure.move(to: CGPoint(x: cx - 32, y: floorY - 4))
                    figure.addLine(to: CGPoint(x: cx, y: floorY - 10))
                    figure.addLine(to: CGPoint(x: cx + 32, y: floorY - 4))
                    figure.move(to: CGPoint(x: cx, y: floorY - 10))
                    figure.addLine(to: CGPoint(x: cx + lean * 0.3, y: floorY - 68))
                    figure.move(to: CGPoint(x: cx - 28, y: floorY - 52 - lean * 0.4))
                    figure.addLine(to: CGPoint(x: cx + 28, y: floorY - 52 + lean * 0.4))

                case .marchCardio:
                    let step = wave * 18
                    headCenter = CGPoint(x: cx, y: floorY - 108)
                    figure.move(to: CGPoint(x: cx - 10, y: floorY - max(0, step)))
                    figure.addLine(to: CGPoint(x: cx, y: floorY - 48))
                    figure.addLine(to: CGPoint(x: cx + 10, y: floorY - max(0, -step)))
                    figure.move(to: CGPoint(x: cx, y: floorY - 48))
                    figure.addLine(to: CGPoint(x: cx, y: floorY - 92))
                    figure.move(to: CGPoint(x: cx - 24, y: floorY - 64 + step * 0.5))
                    figure.addLine(to: CGPoint(x: cx, y: floorY - 84))
                    figure.addLine(to: CGPoint(x: cx + 24, y: floorY - 64 - step * 0.5))

                case .childPoseCooldown:
                    let breath = wave * 3
                    headCenter = CGPoint(x: cx + 24, y: floorY - 14 - breath)
                    figure.move(to: CGPoint(x: cx - 44, y: floorY - 4))
                    figure.addQuadCurve(to: CGPoint(x: cx + 18, y: floorY - 24 - breath), control: CGPoint(x: cx - 12, y: floorY - 34 - breath))
                    figure.addLine(to: CGPoint(x: cx + 56, y: floorY - 6))
                }

                ctx.stroke(figure, with: .color(bodyColor), style: stroke)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: headCenter.x - 10, y: headCenter.y - 10, width: 20, height: 20)),
                    with: .color(AlbaTheme.accentWarm)
                )
            }
        }
    }
}
