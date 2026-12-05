import SwiftData
import SwiftUI

struct ImmersiveTreeView: View {
    @Environment(WellnessProgressManager.self) private var progressManager
    @Query(sort: \SapEvent.date, order: .reverse) private var sapEvents: [SapEvent]

    @State private var previewStage: TreeStage? = nil
    @State private var previewAutumnRest = false

    private var snapshot: WellnessTreeSnapshot {
        WellnessTreeEngine.evaluate(events: sapEvents.map { ($0.date, $0.points) })
    }

    private var displayedStage: TreeStage {
        previewStage ?? snapshot.stage
    }

    private var displayedRest: Bool {
        previewStage != nil ? previewAutumnRest : snapshot.isInAutumnalRest
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                AlbaCard(padding: 18) {
                    VStack(spacing: 14) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(displayedStage.title)
                                    .font(AlbaTypography.title)
                                    .foregroundStyle(AlbaTheme.textPrimary)
                                Text(previewStage == nil ? "Stadio attuale · \(snapshot.totalSap) linfa" : "Anteprima stadio (\(displayedStage.minSap)+ linfa)")
                                    .font(AlbaTypography.caption)
                                    .foregroundStyle(AlbaTheme.textSecondary)
                            }
                            Spacer()
                            if displayedRest {
                                AlbaStatusBadge(text: "Riposo autunnale", tone: .warning, icon: "wind")
                            } else {
                                AlbaStatusBadge(text: "Costanza \(snapshot.gentleStreakDays)g", tone: .optimal, icon: "flame.fill")
                            }
                        }

                        WellnessTreeCanvas(
                            stage: displayedStage,
                            isInAutumnalRest: displayedRest,
                            burstToken: progressManager.treeBurstToken
                        )
                        .frame(height: 300)
                        .clipShape(RoundedRectangle(cornerRadius: AlbaRadius.md, style: .continuous))

                        Text(displayedStage.subtitle)
                            .font(AlbaTypography.quote)
                            .foregroundStyle(AlbaTheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                }

                // Selettore stadi per esplorare l'evoluzione
                AlbaCard {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Esplora gli stadi di crescita")
                                .font(AlbaTypography.cardTitle)
                                .foregroundStyle(AlbaTheme.textPrimary)
                            Spacer()
                            if previewStage != nil {
                                Button("Torna al mio") {
                                    withAnimation(AlbaMotion.gentle) {
                                        previewStage = nil
                                        previewAutumnRest = false
                                    }
                                }
                                .font(AlbaTypography.caption.weight(.semibold))
                                .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                            }
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(TreeStage.allCases) { st in
                                    let selected = displayedStage == st
                                    Button {
                                        withAnimation(AlbaMotion.bloom) {
                                            previewStage = st
                                        }
                                        HapticService.shared.selection()
                                    } label: {
                                        VStack(spacing: 2) {
                                            Text(st.title)
                                                .font(AlbaTypography.caption.weight(selected ? .semibold : .regular))
                                            Text("\(st.minSap)+ pt")
                                                .font(AlbaTypography.micro)
                                                .opacity(0.8)
                                        }
                                        .foregroundStyle(selected ? Color.white : AlbaTheme.textPrimary)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            RoundedRectangle(cornerRadius: AlbaRadius.sm, style: .continuous)
                                                .fill(selected ? AlbaTheme.accentPrimaryDeep : AlbaTheme.surfaceSecondary)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        if previewStage != nil {
                            Toggle("Simula riposo autunnale (non punitivo)", isOn: $previewAutumnRest)
                                .font(AlbaTypography.caption)
                                .tint(AlbaTheme.accentWarm)
                        }
                    }
                }

                // Obiettivi morbidi & Cronologia linfa
                AlbaCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Obiettivi gentili")
                            .font(AlbaTypography.cardTitle)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        AlbaMacroBar(
                            title: "Linfa di oggi",
                            value: Double(snapshot.todaySap),
                            target: Double(snapshot.dailySoftGoal),
                            unit: "pt",
                            tint: AlbaTheme.accentPrimary
                        )
                        AlbaMacroBar(
                            title: "Linfa della settimana",
                            value: Double(snapshot.weekSap),
                            target: Double(snapshot.weeklySoftGoal),
                            unit: "pt",
                            tint: AlbaTheme.accentWarm
                        )
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    AlbaSectionHeader(title: "Nutrimento recente", subtitle: "Ultimi gesti di cura")
                    if sapEvents.isEmpty {
                        AlbaEmptyStateView(
                            icon: "leaf",
                            title: "In attesa del primo gesto",
                            message: "Completa un pasto, una meditazione o una routine per generare la prima linfa."
                        )
                    } else {
                        ForEach(sapEvents.prefix(12)) { ev in
                            AlbaCard(padding: 12) {
                                HStack {
                                    Image(systemName: "leaf.fill")
                                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(ev.note)
                                            .font(AlbaTypography.bodyMedium)
                                            .foregroundStyle(AlbaTheme.textPrimary)
                                        Text(ev.date.italianDateTime)
                                            .font(AlbaTypography.micro)
                                            .foregroundStyle(AlbaTheme.textSecondary)
                                    }
                                    Spacer()
                                    Text("+\(ev.points)")
                                        .font(AlbaTypography.pill)
                                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
        .navigationTitle("Albero del Benessere")
        .navigationBarTitleDisplayMode(.inline)
    }
}
