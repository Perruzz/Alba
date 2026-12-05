import SwiftData
import SwiftUI

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]

    @State private var step = 0
    @State private var name = "Elena"
    @State private var sex: BiologicalSex = .donna
    @State private var age = 31
    @State private var heightCm = 166.0
    @State private var weightKg = 62.0
    @State private var goal: WellnessGoal = .ricomposizione
    @State private var enableDemoMode = true
    @State private var enableBiometricLock = false
    @State private var enableNotifications = true
    @State private var enableHealthKit = false

    var body: some View {
        VStack(spacing: 0) {
            // Barra di avanzamento morbida
            HStack(spacing: 8) {
                ForEach(0..<4, id: \.self) { idx in
                    Capsule()
                        .fill(idx <= step ? AlbaTheme.accentPrimaryDeep : AlbaTheme.surfaceSecondary)
                        .frame(height: 5)
                        .animation(AlbaMotion.gentle, value: step)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if step == 0 {
                        welcomeStep
                    } else if step == 1 {
                        profileStep
                    } else if step == 2 {
                        privacyDemoStep
                    } else {
                        permissionsStep
                    }
                }
                .padding(24)
            }

            HStack(spacing: 12) {
                if step > 0 {
                    AlbaSecondaryButton(title: "Indietro") {
                        withAnimation(AlbaMotion.gentle) {
                            step -= 1
                        }
                    }
                }
                AlbaPrimaryButton(
                    title: step == 3 ? "Entra in Alba" : "Continua",
                    icon: step == 3 ? "leaf.fill" : "arrow.right"
                ) {
                    if step < 3 {
                        withAnimation(AlbaMotion.gentle) {
                            step += 1
                        }
                    } else {
                        completeOnboarding()
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(AlbaTheme.backgroundPrimary)
        }
        .albaPageBackground()
    }

    private var welcomeStep: some View {
        VStack(spacing: 18) {
            WellnessTreeCanvas(stage: .fioritura, isInAutumnalRest: false, interactive: true)
                .frame(height: 240)
                .clipShape(RoundedRectangle(cornerRadius: AlbaRadius.lg, style: .continuous))
            Text("Benvenuto in Alba")
                .font(AlbaTypography.heroTitle)
                .foregroundStyle(AlbaTheme.textPrimary)
                .multilineTextAlignment(.center)
            Text("Un rifugio digitale caldo e personale per accompagnare salute, esami, movimento, sonno, mente, pelle e stile — senza pressioni.")
                .font(AlbaTypography.body)
                .foregroundStyle(AlbaTheme.textSecondary)
                .multilineTextAlignment(.center)
            AlbaCard {
                VStack(alignment: .leading, spacing: 10) {
                    Label("L'Albero del Benessere cresce con ogni tuo piccolo gesto quotidiano.", systemImage: "leaf.fill")
                        .font(AlbaTypography.caption)
                        .foregroundStyle(AlbaTheme.textPrimary)
                    Label("Se salti un giorno l'albero non muore: riposa in una dolce veste autunnale.", systemImage: "wind")
                        .font(AlbaTypography.caption)
                        .foregroundStyle(AlbaTheme.textSecondary)
                }
            }
        }
    }

    private var profileStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Raccontaci di te")
                .font(AlbaTypography.title)
                .foregroundStyle(AlbaTheme.textPrimary)
            Text("Il sesso biologico e le misure aiutano Alba a tarare fabbisogno calorico e range clinici di riferimento.")
                .font(AlbaTypography.caption)
                .foregroundStyle(AlbaTheme.textSecondary)

            AlbaCard {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Nome")
                        .font(AlbaTypography.caption.weight(.semibold))
                        .foregroundStyle(AlbaTheme.textSecondary)
                    TextField("Il tuo nome", text: $name)
                        .textFieldStyle(.roundedBorder)

                    Text("Sesso biologico (per range clinici e BMR)")
                        .font(AlbaTypography.caption.weight(.semibold))
                        .foregroundStyle(AlbaTheme.textSecondary)
                    AlbaSegmentedControl(options: BiologicalSex.allCases, selection: $sex) { $0.label }

                    Stepper("Età: \(age) anni", value: $age, in: 16...95)
                        .font(AlbaTypography.bodyMedium)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Altezza: \(Int(heightCm)) cm")
                            .font(AlbaTypography.bodyMedium)
                        Slider(value: $heightCm, in: 140...210, step: 1)
                            .tint(AlbaTheme.accentPrimaryDeep)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Peso attuale: \(String(format: "%.1f", weightKg)) kg")
                            .font(AlbaTypography.bodyMedium)
                        Slider(value: $weightKg, in: 40...160, step: 0.5)
                            .tint(AlbaTheme.accentPrimaryDeep)
                    }

                    Text("Obiettivo principale")
                        .font(AlbaTypography.caption.weight(.semibold))
                        .foregroundStyle(AlbaTheme.textSecondary)
                    Picker("Obiettivo", selection: $goal) {
                        ForEach(WellnessGoal.allCases) { item in
                            Text(item.label).tag(item)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }
        }
    }

    private var privacyDemoStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Privacy & Esplorazione")
                .font(AlbaTypography.title)
                .foregroundStyle(AlbaTheme.textPrimary)

            AlbaCard {
                VStack(alignment: .leading, spacing: 14) {
                    Toggle(isOn: $enableBiometricLock) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Protezione con \(BiometricAuthService.biometryDisplayName)")
                                .font(AlbaTypography.bodyMedium)
                            Text("Blocca l'accesso e oscura la schermata nel task switcher.")
                                .font(AlbaTypography.caption)
                                .foregroundStyle(AlbaTheme.textSecondary)
                        }
                    }
                    .tint(AlbaTheme.accentPrimaryDeep)

                    Divider()

                    Toggle(isOn: $enableDemoMode) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Avvia con Dati Demo realistici")
                                .font(AlbaTypography.bodyMedium)
                            Text("Esplora subito grafici, 9 aree esami, albero rigoglioso e PDF settimanale. Puoi disattivarli in ogni momento nelle Impostazioni.")
                                .font(AlbaTypography.caption)
                                .foregroundStyle(AlbaTheme.textSecondary)
                        }
                    }
                    .tint(AlbaTheme.accentPrimaryDeep)
                }
            }

            MedicalDisclaimerBanner()
        }
    }

    private var permissionsStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Connessioni gentili")
                .font(AlbaTypography.title)
                .foregroundStyle(AlbaTheme.textPrimary)
            Text("Facoltative: puoi sempre inserire passi, sonno e appuntamenti manualmente.")
                .font(AlbaTypography.caption)
                .foregroundStyle(AlbaTheme.textSecondary)

            AlbaCard {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Promemoria visite & Protocollo Domenica")
                                .font(AlbaTypography.bodyMedium)
                            Text("Notifiche locali per appuntamenti medici e report della domenica mattina.")
                                .font(AlbaTypography.caption)
                                .foregroundStyle(AlbaTheme.textSecondary)
                        }
                        Spacer()
                        Button(enableNotifications ? "Attivo" : "Attiva") {
                            Task {
                                enableNotifications = await NotificationService.requestAuthorization()
                            }
                        }
                        .font(AlbaTypography.caption.weight(.semibold))
                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                    }

                    Divider()

                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Apple Salute (HealthKit)")
                                .font(AlbaTypography.bodyMedium)
                            Text("Sincronizza passi, distanza, battito e fasi del sonno (REM).")
                                .font(AlbaTypography.caption)
                                .foregroundStyle(AlbaTheme.textSecondary)
                        }
                        Spacer()
                        Button(enableHealthKit ? "Connesso" : "Collega") {
                            Task {
                                enableHealthKit = await HealthKitService.shared.requestAuthorization()
                            }
                        }
                        .font(AlbaTypography.caption.weight(.semibold))
                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                    }
                }
            }
        }
    }

    private func completeOnboarding() {
        let profile = profiles.first ?? UserProfile()
        if profiles.isEmpty {
            modelContext.insert(profile)
        }
        profile.name = name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Amico" : name.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.sex = sex
        profile.birthDate = Calendar.current.date(byAdding: .year, value: -age, to: Date()) ?? profile.birthDate
        profile.heightCm = heightCm
        profile.goal = goal
        profile.targetWeightKg = sex == .uomo ? max(65, weightKg - 2) : max(52, weightKg - 2)
        profile.biometricLockEnabled = enableBiometricLock
        profile.notificationsEnabled = enableNotifications
        profile.healthKitEnabled = enableHealthKit
        profile.demoModeEnabled = enableDemoMode
        profile.hasCompletedOnboarding = true

        DemoDataSeeder.seedCulturalArticlesIfNeeded(in: modelContext)

        if enableDemoMode {
            DemoDataSeeder.populateDemoData(in: modelContext, profile: profile)
        } else {
            let measurement = BodyMeasurement(
                weightKg: weightKg,
                waistCm: sex == .uomo ? 84 : 72,
                hipCm: sex == .uomo ? 97 : 95,
                armCm: sex == .uomo ? 32 : 27,
                thighCm: sex == .uomo ? 55 : 53,
                bodyFatPercent: sex == .uomo ? 19 : 25,
                leanMassPercent: sex == .uomo ? 81 : 75,
                notes: "Profilo iniziale"
            )
            modelContext.insert(measurement)
            modelContext.insert(SapEvent(action: .moodJournaled, points: 20, note: "Primo seme piantato in Alba"))
        }

        try? modelContext.save()

        if enableNotifications {
            Task {
                _ = await NotificationService.requestAuthorization()
                await NotificationService.scheduleWeeklySundayProtocol(
                    weekday: profile.weeklyReportWeekday,
                    hour: profile.weeklyReportHour,
                    minute: profile.weeklyReportMinute
                )
            }
        }
    }
}
