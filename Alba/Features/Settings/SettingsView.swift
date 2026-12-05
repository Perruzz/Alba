import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]

    @State private var apiKeyInput = ""
    @State private var savedKeyStatus = ""
    @State private var showResetConfirm = false

    private var profile: UserProfile {
        profiles.first ?? UserProfile()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Aspetto
                AlbaCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Aspetto autunnale")
                            .font(AlbaTypography.cardTitle)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        AlbaSegmentedControl(
                            options: AppearanceMode.allCases,
                            selection: Binding(
                                get: { profile.appearanceMode },
                                set: {
                                    profile.appearanceMode = $0
                                    try? modelContext.save()
                                }
                            )
                        ) { $0.label }
                    }
                }

                // Modalità Demo
                AlbaCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Toggle(isOn: Binding(
                            get: { profile.demoModeEnabled },
                            set: { enabled in
                                profile.demoModeEnabled = enabled
                                if enabled {
                                    DemoDataSeeder.populateDemoData(in: modelContext, profile: profile)
                                } else {
                                    DemoDataSeeder.clearUserActivityData(in: modelContext, keepProfile: true)
                                    try? modelContext.save()
                                }
                            }
                        )) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Modalità Demo")
                                    .font(AlbaTypography.bodyMedium)
                                Text("Popola esami completi, trend, pasti, sonno, diario e un report PDF d'esempio.")
                                    .font(AlbaTypography.caption)
                                    .foregroundStyle(AlbaTheme.textSecondary)
                            }
                        }
                        .tint(AlbaTheme.accentPrimaryDeep)

                        AlbaSecondaryButton(title: "Rigenera dati demo adesso", icon: "arrow.clockwise") {
                            DemoDataSeeder.populateDemoData(in: modelContext, profile: profile)
                        }
                    }
                }

                // Privacy & Sicurezza
                AlbaCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Privacy & Sicurezza locale")
                            .font(AlbaTypography.cardTitle)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        Toggle(isOn: Binding(
                            get: { profile.biometricLockEnabled },
                            set: { newVal in
                                profile.biometricLockEnabled = newVal
                                try? modelContext.save()
                            }
                        )) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Blocco con \(BiometricAuthService.biometryDisplayName)")
                                    .font(AlbaTypography.bodyMedium)
                                Text("Protegge l'apertura dell'app e oscura l'anteprima nel task switcher.")
                                    .font(AlbaTypography.caption)
                                    .foregroundStyle(AlbaTheme.textSecondary)
                            }
                        }
                        .tint(AlbaTheme.accentPrimaryDeep)

                        Divider()

                        Label("Database locale protetto (NSFileProtectionComplete) · Zero telemetria.", systemImage: "lock.shield.fill")
                            .font(AlbaTypography.caption)
                            .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                    }
                }

                // HealthKit & Notifiche Domenicali
                AlbaCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Salute & Notifiche")
                            .font(AlbaTypography.cardTitle)
                            .foregroundStyle(AlbaTheme.textPrimary)

                        Button {
                            Task {
                                let ok = await HealthKitService.shared.requestAuthorization()
                                profile.healthKitEnabled = ok
                                try? modelContext.save()
                            }
                        } label: {
                            HStack {
                                Label("Sincronizzazione Apple Salute (HealthKit)", systemImage: "heart.fill")
                                Spacer()
                                Text(profile.healthKitEnabled ? "Attiva" : "Connetti")
                                    .font(AlbaTypography.caption.weight(.semibold))
                                    .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                            }
                        }
                        .foregroundStyle(AlbaTheme.textPrimary)

                        Divider()

                        Toggle(isOn: Binding(
                            get: { profile.notificationsEnabled },
                            set: { newVal in
                                profile.notificationsEnabled = newVal
                                try? modelContext.save()
                                Task {
                                    if newVal {
                                        _ = await NotificationService.requestAuthorization()
                                        await NotificationService.scheduleWeeklySundayProtocol(
                                            weekday: profile.weeklyReportWeekday,
                                            hour: profile.weeklyReportHour,
                                            minute: profile.weeklyReportMinute
                                        )
                                    } else {
                                        NotificationService.cancelWeeklySundayProtocol()
                                    }
                                }
                            }
                        )) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Notifica Protocollo ogni Domenica mattina")
                                    .font(AlbaTypography.bodyMedium)
                                Text("Prevista alle \(String(format: "%02d:%02d", profile.weeklyReportHour, profile.weeklyReportMinute))")
                                    .font(AlbaTypography.caption)
                                    .foregroundStyle(AlbaTheme.textSecondary)
                            }
                        }
                        .tint(AlbaTheme.accentPrimaryDeep)

                        if profile.notificationsEnabled {
                            Stepper(
                                "Ora notifica domenica: \(profile.weeklyReportHour):00",
                                value: Binding(
                                    get: { profile.weeklyReportHour },
                                    set: { newHour in
                                        profile.weeklyReportHour = newHour
                                        try? modelContext.save()
                                        Task {
                                            await NotificationService.scheduleWeeklySundayProtocol(
                                                weekday: profile.weeklyReportWeekday,
                                                hour: newHour,
                                                minute: 0
                                            )
                                        }
                                    }
                                ),
                                in: 6...12
                            )
                            .font(AlbaTypography.caption)
                        }
                    }
                }

                // AI Provider (Keychain)
                AlbaCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Motore AI (Foto piatti & Riflessioni)")
                            .font(AlbaTypography.cardTitle)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        Picker("Provider AI", selection: Binding(
                            get: { profile.aiProvider },
                            set: {
                                profile.aiProvider = $0
                                try? modelContext.save()
                                apiKeyInput = KeychainService.readSecret(account: $0.rawValue) ?? ""
                            }
                        )) {
                            ForEach(AIProviderType.allCases) { p in
                                Text(p.label).tag(p)
                            }
                        }
                        .pickerStyle(.menu)

                        if profile.aiProvider != .local {
                            SecureField("API Key (\(profile.aiProvider.label)) salvata in Keychain", text: $apiKeyInput)
                                .textFieldStyle(.roundedBorder)
                            HStack {
                                AlbaSecondaryButton(title: "Salva chiave in Keychain", icon: "key.fill") {
                                    let ok = KeychainService.saveSecret(apiKeyInput.trimmingCharacters(in: .whitespacesAndNewlines), account: profile.aiProvider.rawValue)
                                    savedKeyStatus = ok ? "Chiave salvata in sicurezza." : "Errore nel salvataggio."
                                }
                                if KeychainService.readSecret(account: profile.aiProvider.rawValue) != nil {
                                    Button("Rimuovi", role: .destructive) {
                                        KeychainService.deleteSecret(account: profile.aiProvider.rawValue)
                                        apiKeyInput = ""
                                        savedKeyStatus = "Chiave rimossa."
                                    }
                                    .font(AlbaTypography.caption)
                                }
                            }
                            if !savedKeyStatus.isEmpty {
                                Text(savedKeyStatus)
                                    .font(AlbaTypography.micro)
                                    .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                            }
                        } else {
                            Text("Alba funziona 100% offline con il motore locale integrato, senza inviare alcun dato all'esterno.")
                                .font(AlbaTypography.caption)
                                .foregroundStyle(AlbaTheme.textSecondary)
                        }
                    }
                }

                // Reset
                AlbaCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Gestione dati")
                            .font(AlbaTypography.cardTitle)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        Button(role: .destructive) {
                            showResetConfirm = true
                        } label: {
                            Label("Cancella tutti i dati registrati", systemImage: "trash")
                                .font(AlbaTypography.bodyMedium)
                        }
                    }
                }

                MedicalDisclaimerBanner()
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
        .navigationTitle("Impostazioni")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if profile.aiProvider != .local {
                apiKeyInput = KeychainService.readSecret(account: profile.aiProvider.rawValue) ?? ""
            }
        }
        .confirmationDialog("Vuoi eliminare tutte le misurazioni, i referti, i pasti e il diario?", isPresented: $showResetConfirm, titleVisibility: .visible) {
            Button("Elimina tutto", role: .destructive) {
                profile.demoModeEnabled = false
                DemoDataSeeder.clearUserActivityData(in: modelContext, keepProfile: true)
            }
            Button("Annulla", role: .cancel) {}
        }
    }
}
