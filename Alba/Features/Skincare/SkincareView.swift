import Combine
import SwiftData
import SwiftUI

struct SkincareView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager

    @Query private var profiles: [UserProfile]
    @Query(sort: \SkincareCompletionLog.date, order: .reverse) private var logs: [SkincareCompletionLog]

    @State private var period: SkincarePeriod = .mattina
    @State private var showProfileEditor = false
    @State private var activeTimerStepId: String? = nil
    @State private var timerSecondsLeft = 0

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var profile: UserProfile { profiles.first ?? UserProfile() }

    private var plan: SkincarePlan {
        SkincareEngine.generatePlan(
            skinType: profile.skinType,
            environment: profile.workEnvironment,
            conditions: profile.skinConditions
        )
    }

    private var currentSteps: [SkincareStep] {
        period == .mattina ? plan.morningSteps : plan.eveningSteps
    }

    private var todayLog: SkincareCompletionLog? {
        logs.first { Calendar.current.isDateInToday($0.date) && $0.period == period }
    }

    private var completedIds: Set<String> {
        todayLog?.completedStepIds ?? []
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                profileCard
                AlbaSegmentedControl(options: SkincarePeriod.allCases, selection: $period) { $0.label }

                ForEach(currentSteps) { step in
                    stepCard(step)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
        .navigationTitle("Skincare Guidata")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showProfileEditor) {
            SkincareProfileEditorSheet(profile: profile)
        }
        .onReceive(timer) { _ in
            guard activeTimerStepId != nil else { return }
            if timerSecondsLeft > 1 {
                timerSecondsLeft -= 1
            } else {
                if let stepId = activeTimerStepId {
                    markStepCompleted(stepId)
                }
                activeTimerStepId = nil
                HapticService.shared.notification(.success)
            }
        }
    }

    private var profileCard: some View {
        AlbaCard(background: AlbaTheme.surfaceSecondary.opacity(0.7)) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Profilo Pelle")
                        .font(AlbaTypography.cardTitle)
                        .foregroundStyle(AlbaTheme.textPrimary)
                    Spacer()
                    Button("Personalizza") {
                        showProfileEditor = true
                    }
                    .font(AlbaTypography.caption.weight(.semibold))
                    .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                }
                Text("Pelle \(profile.skinType.label.lowercased()) · \(profile.workEnvironment.label)")
                    .font(AlbaTypography.bodyMedium)
                    .foregroundStyle(AlbaTheme.textPrimary)
                Text("Sensibilità: \(profile.skinConditions.map(\.label).joined(separator: ", "))")
                    .font(AlbaTypography.caption)
                    .foregroundStyle(AlbaTheme.textSecondary)
                Text(plan.environmentNote)
                    .font(AlbaTypography.micro)
                    .foregroundStyle(AlbaTheme.accentPrimaryDeep)
            }
        }
    }

    private func stepCard(_ step: SkincareStep) -> some View {
        let isDone = completedIds.contains(step.id)
        let isTiming = activeTimerStepId == step.id

        return AlbaCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center) {
                    Button {
                        toggleStep(step.id)
                    } label: {
                        Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 24))
                            .foregroundStyle(isDone ? AlbaTheme.accentPrimaryDeep : AlbaTheme.textTertiary)
                    }
                    .buttonStyle(.plain)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Step \(step.order) · \(step.title)")
                            .font(AlbaTypography.cardTitle)
                            .foregroundStyle(AlbaTheme.textPrimary)
                            .strikethrough(isDone, color: AlbaTheme.textSecondary)
                        Text("\(step.recommendedSeconds) sec consigliati")
                            .font(AlbaTypography.micro)
                            .foregroundStyle(AlbaTheme.textSecondary)
                    }

                    Spacer()

                    Button {
                        if isTiming {
                            activeTimerStepId = nil
                        } else {
                            activeTimerStepId = step.id
                            timerSecondsLeft = step.recommendedSeconds
                            HapticService.shared.impact(.light)
                        }
                    } label: {
                        Label(isTiming ? "\(timerSecondsLeft)s" : "Timer", systemImage: isTiming ? "stop.fill" : "timer")
                            .font(AlbaTypography.micro.weight(.semibold))
                            .foregroundStyle(isTiming ? Color.white : AlbaTheme.accentPrimaryDeep)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(isTiming ? AlbaTheme.accentWarm : AlbaTheme.surfaceSecondary))
                    }
                    .buttonStyle(.plain)
                }

                Text(step.instruction)
                    .font(AlbaTypography.caption)
                    .foregroundStyle(AlbaTheme.textSecondary)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Prodotti & marche consigliate:")
                        .font(AlbaTypography.micro.weight(.semibold))
                        .foregroundStyle(AlbaTheme.accentSecondary)
                    ForEach(step.productExamples, id: \.self) { prod in
                        Text("• \(prod)")
                            .font(AlbaTypography.micro)
                            .foregroundStyle(AlbaTheme.textPrimary)
                    }
                }
                .padding(9)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(AlbaTheme.surfaceSecondary.opacity(0.55))
                )
            }
        }
    }

    private func toggleStep(_ id: String) {
        if completedIds.contains(id) {
            updateLog(removing: id)
        } else {
            markStepCompleted(id)
        }
    }

    private func markStepCompleted(_ id: String) {
        let log: SkincareCompletionLog
        if let existing = todayLog {
            log = existing
        } else {
            log = SkincareCompletionLog(date: Date(), period: period, completedStepIds: [], totalSteps: currentSteps.count)
            modelContext.insert(log)
        }
        var set = log.completedStepIds
        let wasComplete = set.count == currentSteps.count
        set.insert(id)
        log.completedStepIds = set
        log.totalSteps = currentSteps.count
        try? modelContext.save()

        if !wasComplete && set.count == currentSteps.count {
            progressManager.awardSap(action: .skincareStep, note: "\(period.label) completata", in: modelContext)
        } else {
            HapticService.shared.impact(.light)
        }
    }

    private func updateLog(removing id: String) {
        guard let log = todayLog else { return }
        var set = log.completedStepIds
        set.remove(id)
        log.completedStepIds = set
        try? modelContext.save()
    }
}

private struct SkincareProfileEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var profile: UserProfile

    @State private var selectedConditions: Set<SkinCondition>

    init(profile: UserProfile) {
        self.profile = profile
        _selectedConditions = State(initialValue: Set(profile.skinConditions))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Tipo di pelle") {
                    Picker("Pelle", selection: Binding(
                        get: { profile.skinType },
                        set: { profile.skinType = $0 }
                    )) {
                        ForEach(SkinType.allCases) { t in
                            Text(t.label).tag(t)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Lavoro e ambiente prevalente") {
                    Picker("Ambiente", selection: Binding(
                        get: { profile.workEnvironment },
                        set: { profile.workEnvironment = $0 }
                    )) {
                        ForEach(WorkEnvironment.allCases) { env in
                            Text(env.label).tag(env)
                        }
                    }
                }

                Section("Sensibilità o condizioni dermatologiche") {
                    ForEach(SkinCondition.allCases) { cond in
                        let isOn = selectedConditions.contains(cond)
                        Button {
                            if cond == .nessuna {
                                selectedConditions = [.nessuna]
                            } else {
                                selectedConditions.remove(.nessuna)
                                if isOn { selectedConditions.remove(cond) } else { selectedConditions.insert(cond) }
                                if selectedConditions.isEmpty { selectedConditions = [.nessuna] }
                            }
                        } label: {
                            HStack {
                                Text(cond.label)
                                    .foregroundStyle(AlbaTheme.textPrimary)
                                Spacer()
                                if isOn {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Profilo Skincare")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Applica") {
                        profile.skinConditions = Array(selectedConditions)
                        try? modelContext.save()
                        dismiss()
                    }
                }
            }
        }
    }
}
