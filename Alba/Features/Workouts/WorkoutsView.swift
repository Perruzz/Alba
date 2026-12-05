import SwiftData
import SwiftUI

struct WorkoutsView: View {
    @Query private var profiles: [UserProfile]
    @Query(sort: \BodyMeasurement.date, order: .reverse) private var measurements: [BodyMeasurement]
    @Query(sort: \WorkoutLog.date, order: .reverse) private var logs: [WorkoutLog]

    @State private var selectedCategory: WorkoutCategory? = nil
    @State private var activeRoutine: MicroWorkoutRoutine? = nil

    private var profile: UserProfile { profiles.first ?? UserProfile() }
    private var latestMeasure: BodyMeasurement? { measurements.first }

    private var recommendations: [WorkoutRecommendation] {
        WorkoutRecommendationEngine.recommend(
            sex: profile.sex,
            weightKg: latestMeasure?.weightKg ?? (profile.sex == .uomo ? 76 : 62),
            heightCm: profile.heightCm,
            bodyFatPercent: latestMeasure?.bodyFatPercent ?? (profile.sex == .uomo ? 19 : 25),
            waistCm: latestMeasure?.waistCm ?? (profile.sex == .uomo ? 84 : 72),
            hipCm: latestMeasure?.hipCm ?? (profile.sex == .uomo ? 97 : 95),
            goal: profile.goal,
            activityLevel: profile.activityLevel
        )
    }

    private var filteredRoutines: [MicroWorkoutRoutine] {
        guard let selectedCategory else { return WorkoutCatalog.allRoutines }
        return WorkoutCatalog.allRoutines.filter { $0.category == selectedCategory }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if let topRec = recommendations.first {
                    recommendedCard(topRec)
                }

                // Filtro categorie
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        filterChip(title: "Tutte", selected: selectedCategory == nil) {
                            selectedCategory = nil
                        }
                        ForEach(WorkoutCategory.allCases) { cat in
                            filterChip(title: cat.label, selected: selectedCategory == cat) {
                                selectedCategory = cat
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    AlbaSectionHeader(title: "Schede & Sessioni da 6–8 min", subtitle: "Senza attrezzi complessi, ideali tra un impegno e l'altro")
                    ForEach(filteredRoutines) { routine in
                        AlbaCard {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Label(routine.category.label, systemImage: routine.category.icon)
                                        .font(AlbaTypography.micro.weight(.semibold))
                                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                                    Spacer()
                                    AlbaStatusBadge(text: routine.formattedDuration, tone: .optimal, icon: "clock")
                                }
                                Text(routine.title)
                                    .font(AlbaTypography.cardTitle)
                                    .foregroundStyle(AlbaTheme.textPrimary)
                                Text(routine.subtitle)
                                    .font(AlbaTypography.caption)
                                    .foregroundStyle(AlbaTheme.textSecondary)

                                HStack(spacing: 6) {
                                    ForEach(routine.targetBenefits, id: \.self) { b in
                                        Text(b)
                                            .font(AlbaTypography.micro)
                                            .foregroundStyle(AlbaTheme.textSecondary)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Capsule().fill(AlbaTheme.surfaceSecondary))
                                    }
                                }

                                AlbaPrimaryButton(title: "Avvia sessione guidata", icon: "play.fill") {
                                    activeRoutine = routine
                                }
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    AlbaSectionHeader(title: "Diario allenamenti", subtitle: "\(logs.count) completati")
                    if logs.isEmpty {
                        AlbaEmptyStateView(
                            icon: "figure.walk",
                            title: "Nessun micro-workout ancora salvato",
                            message: "Scegli una scheda da 6–8 minuti qui sopra: al termine riceverai +30 linfa per il tuo albero."
                        )
                    } else {
                        ForEach(logs.prefix(8)) { log in
                            AlbaCard(padding: 12) {
                                HStack {
                                    Image(systemName: log.category.icon)
                                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(log.title)
                                            .font(AlbaTypography.bodyMedium)
                                        Text("\(log.date.italianDateTime) · \(log.durationSeconds / 60) min · ~\(log.estimatedCalories) kcal")
                                            .font(AlbaTypography.micro)
                                            .foregroundStyle(AlbaTheme.textSecondary)
                                    }
                                    Spacer()
                                    AlbaStatusBadge(text: "Svolto", tone: .optimal)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
        .navigationTitle("Micro-Workout")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $activeRoutine) { routine in
            WorkoutPlayerView(routine: routine)
        }
    }

    private func recommendedCard(_ rec: WorkoutRecommendation) -> some View {
        AlbaCard(background: AlbaTheme.surfaceSecondary.opacity(0.75)) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    AlbaStatusBadge(text: "Consigliato per te · \(rec.matchScore)%", tone: .optimal, icon: "sparkles")
                    Spacer()
                    Text(rec.routine.formattedDuration)
                        .font(AlbaTypography.pill)
                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                }
                Text(rec.routine.title)
                    .font(AlbaTypography.sectionTitle)
                    .foregroundStyle(AlbaTheme.textPrimary)
                Text(rec.reason)
                    .font(AlbaTypography.caption)
                    .foregroundStyle(AlbaTheme.textSecondary)
                AlbaPrimaryButton(title: "Inizia ora (\(rec.routine.formattedDuration))", icon: "play.circle.fill") {
                    activeRoutine = rec.routine
                }
            }
        }
    }

    private func filterChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            HapticService.shared.selection()
            action()
        } label: {
            Text(title)
                .font(AlbaTypography.caption.weight(selected ? .semibold : .medium))
                .foregroundStyle(selected ? Color.white : AlbaTheme.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(selected ? AlbaTheme.accentPrimaryDeep : AlbaTheme.surfaceElevated))
                .overlay(Capsule().strokeBorder(AlbaTheme.divider, lineWidth: selected ? 0 : 1))
        }
        .buttonStyle(.plain)
    }
}
