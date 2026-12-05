import Charts
import SwiftData
import SwiftUI

struct MindfulnessView: View {
    @Query(sort: \MeditationSessionLog.date, order: .reverse) private var meditationLogs: [MeditationSessionLog]
    @Query(sort: \MoodJournalEntry.date, order: .reverse) private var moodEntries: [MoodJournalEntry]

    enum SubTab: String, CaseIterable, Identifiable {
        case meditation = "Meditazione"
        case journal = "Diario Emotivo"
        var id: String { rawValue }
    }

    @State private var selectedTab: SubTab = .meditation
    @State private var activeMeditation: GuidedMeditation? = nil
    @State private var showNewMoodEntry = false

    private var totalMeditationMinutes: Int {
        meditationLogs.reduce(0) { $0 + $1.durationMinutes }
    }

    private var averageMoodDelta: Double {
        guard !meditationLogs.isEmpty else { return 0 }
        let sum = meditationLogs.reduce(0.0) { $0 + Double($1.moodAfter - $1.moodBefore) }
        return sum / Double(meditationLogs.count)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                AlbaSegmentedControl(options: SubTab.allCases, selection: $selectedTab) { $0.rawValue }

                if selectedTab == .meditation {
                    meditationTab
                } else {
                    moodJournalTab
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
        .navigationTitle("Mente & Quiete")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $activeMeditation) { med in
            MeditationPlayerView(meditation: med)
        }
        .sheet(isPresented: $showNewMoodEntry) {
            NewMoodJournalSheet(recentEntries: Array(moodEntries.prefix(7)))
        }
    }

    private var meditationTab: some View {
        VStack(alignment: .leading, spacing: 16) {
            AlbaCard {
                HStack(spacing: 14) {
                    statBox(title: "Sessioni", value: "\(meditationLogs.count)")
                    statBox(title: "Minuti totali", value: "\(totalMeditationMinutes)'")
                    statBox(title: "Beneficio umore", value: String(format: "%+.1f", averageMoodDelta))
                }
            }

            AlbaSectionHeader(title: "Meditazioni Guidate", subtitle: "Voce narrante, respiro sincronizzato e soundscape rilassanti")

            ForEach(MeditationCatalog.all) { med in
                AlbaCard {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            AlbaStatusBadge(text: med.themeLabel, tone: .optimal)
                            Spacer()
                            Label("\(med.durationMinutes) min", systemImage: "clock")
                                .font(AlbaTypography.caption)
                                .foregroundStyle(AlbaTheme.textSecondary)
                        }
                        Text(med.title)
                            .font(AlbaTypography.cardTitle)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        Text(med.subtitle)
                            .font(AlbaTypography.caption)
                            .foregroundStyle(AlbaTheme.textSecondary)

                        HStack {
                            Label(med.defaultSoundscape.label, systemImage: med.defaultSoundscape.icon)
                                .font(AlbaTypography.micro)
                                .foregroundStyle(AlbaTheme.accentSecondary)
                            Spacer()
                            AlbaPrimaryButton(title: "Ascolta", icon: "play.fill", isFullWidth: false) {
                                activeMeditation = med
                            }
                        }
                    }
                }
            }
        }
    }

    private var moodJournalTab: some View {
        VStack(alignment: .leading, spacing: 16) {
            AlbaPrimaryButton(title: "Nuova pagina nel Diario Emotivo", icon: "square.and.pencil") {
                showNewMoodEntry = true
            }

            if moodEntries.count >= 2 {
                AlbaCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Andamento Emotivo")
                            .font(AlbaTypography.cardTitle)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        Chart(moodEntries.prefix(10).reversed()) { entry in
                            LineMark(x: .value("Data", entry.date), y: .value("Umore", entry.moodLevel))
                                .foregroundStyle(AlbaTheme.accentWarm)
                                .interpolationMethod(.catmullRom)
                            PointMark(x: .value("Data", entry.date), y: .value("Umore", entry.moodLevel))
                                .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                        }
                        .chartYScale(domain: 1...5)
                        .frame(height: 145)
                    }
                }
            }

            if moodEntries.isEmpty {
                AlbaEmptyStateView(
                    icon: "book.pages",
                    title: "Il tuo spazio protetto ti attende",
                    message: "Annota pensieri ed emozioni della giornata: Alba ti restituisce una riflessione calda e orientativa."
                )
            } else {
                ForEach(moodEntries) { entry in
                    AlbaCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("\(entry.moodTag.emoji) \(entry.moodTag.label)")
                                    .font(AlbaTypography.cardTitle)
                                    .foregroundStyle(AlbaTheme.textPrimary)
                                Spacer()
                                Text("\(entry.moodLevel)/5 · \(entry.date.italianShortDate)")
                                    .font(AlbaTypography.micro)
                                    .foregroundStyle(AlbaTheme.textSecondary)
                            }
                            if !entry.eventsText.isEmpty {
                                Text(entry.eventsText)
                                    .font(AlbaTypography.body)
                                    .foregroundStyle(AlbaTheme.textPrimary)
                            }
                            if !entry.thoughtsText.isEmpty {
                                Text("«\(entry.thoughtsText)»")
                                    .font(AlbaTypography.quote)
                                    .foregroundStyle(AlbaTheme.textSecondary)
                            }
                            if !entry.aiReflection.isEmpty {
                                VStack(alignment: .leading, spacing: 5) {
                                    Label("Riflessione di Alba", systemImage: "sparkles")
                                        .font(AlbaTypography.micro.weight(.semibold))
                                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                                    Text(entry.aiReflection)
                                        .font(AlbaTypography.caption)
                                        .foregroundStyle(AlbaTheme.textPrimary)
                                    if !entry.aiActionTip.isEmpty {
                                        Text("Spunto: \(entry.aiActionTip)")
                                            .font(AlbaTypography.micro.weight(.medium))
                                            .foregroundStyle(AlbaTheme.accentWarm)
                                    }
                                }
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(AlbaTheme.surfaceSecondary.opacity(0.65))
                                )
                            }
                        }
                    }
                }
            }
        }
    }

    private func statBox(title: String, value: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(AlbaTypography.metric)
                .foregroundStyle(AlbaTheme.textPrimary)
            Text(title)
                .font(AlbaTypography.micro)
                .foregroundStyle(AlbaTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: AlbaRadius.sm, style: .continuous)
                .fill(AlbaTheme.surfaceSecondary.opacity(0.6))
        )
    }
}
