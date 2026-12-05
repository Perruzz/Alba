import SwiftUI

// MARK: - Card Editoriale

struct AlbaCard<Content: View>: View {
    var padding: CGFloat = AlbaSpacing.md
    var background: Color = AlbaTheme.surfaceElevated
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: AlbaRadius.md, style: .continuous)
                    .fill(background)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AlbaRadius.md, style: .continuous)
                    .strokeBorder(AlbaTheme.divider.opacity(0.85), lineWidth: 1)
            )
            .shadow(
                color: AlbaTheme.shadowColor.opacity(AlbaTheme.cardShadowOpacity),
                radius: 14,
                x: 0,
                y: 6
            )
    }
}

// MARK: - Bottoni con fisica SwiftUI + Aptici

struct AlbaPressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.965 : 1.0)
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .animation(AlbaMotion.snappy, value: configuration.isPressed)
    }
}

struct AlbaPrimaryButton: View {
    let title: String
    var icon: String? = nil
    var isFullWidth: Bool = true
    var tint: Color = AlbaTheme.accentPrimaryDeep
    let action: () -> Void

    var body: some View {
        Button {
            HapticService.shared.impact(.medium)
            action()
        } label: {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .semibold))
                }
                Text(title)
                    .font(AlbaTypography.bodyMedium)
            }
            .foregroundStyle(Color.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 13)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .background(
                RoundedRectangle(cornerRadius: AlbaRadius.sm, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [tint, tint.opacity(0.88)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
        }
        .buttonStyle(AlbaPressableButtonStyle())
    }
}

struct AlbaSecondaryButton: View {
    let title: String
    var icon: String? = nil
    var isFullWidth: Bool = false
    let action: () -> Void

    var body: some View {
        Button {
            HapticService.shared.impact(.light)
            action()
        } label: {
            HStack(spacing: 7) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .medium))
                }
                Text(title)
                    .font(AlbaTypography.bodyMedium)
            }
            .foregroundStyle(AlbaTheme.textPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .background(
                RoundedRectangle(cornerRadius: AlbaRadius.sm, style: .continuous)
                    .fill(AlbaTheme.surfaceSecondary)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AlbaRadius.sm, style: .continuous)
                    .strokeBorder(AlbaTheme.divider, lineWidth: 1)
            )
        }
        .buttonStyle(AlbaPressableButtonStyle())
    }
}

// MARK: - Intestazione Sezione & Badge Semantici

struct AlbaSectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AlbaTypography.sectionTitle)
                    .foregroundStyle(AlbaTheme.textPrimary)
                if let subtitle {
                    Text(subtitle)
                        .font(AlbaTypography.caption)
                        .foregroundStyle(AlbaTheme.textSecondary)
                }
            }
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle) {
                    HapticService.shared.selection()
                    action()
                }
                .font(AlbaTypography.caption.weight(.semibold))
                .foregroundStyle(AlbaTheme.accentPrimaryDeep)
            }
        }
    }
}

struct AlbaStatusBadge: View {
    enum Tone {
        case optimal
        case warning
        case alert
        case neutral

        var foreground: Color {
            switch self {
            case .optimal: return AlbaTheme.statusOptimal
            case .warning: return AlbaTheme.statusWarning
            case .alert: return AlbaTheme.statusAlert
            case .neutral: return AlbaTheme.textSecondary
            }
        }

        var background: Color {
            switch self {
            case .optimal: return AlbaTheme.statusOptimalBg
            case .warning: return AlbaTheme.statusWarningBg
            case .alert: return AlbaTheme.statusAlertBg
            case .neutral: return AlbaTheme.surfaceSecondary
            }
        }
    }

    let text: String
    var tone: Tone = .neutral
    var icon: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
            }
            Text(text)
                .font(AlbaTypography.micro.weight(.semibold))
        }
        .foregroundStyle(tone.foreground)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(tone.background))
    }
}

// MARK: - Anelli e Barre Animate

struct AlbaProgressRing: View {
    let progress: Double
    var lineWidth: CGFloat = 10
    var size: CGFloat = 78
    var tint: Color = AlbaTheme.accentPrimary
    var valueText: String
    var labelText: String? = nil

    var body: some View {
        ZStack {
            Circle()
                .stroke(AlbaTheme.surfaceSecondary, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(
                    AngularGradient(
                        colors: [tint.opacity(0.75), tint],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(AlbaMotion.gentle, value: progress)

            VStack(spacing: 1) {
                Text(valueText)
                    .font(AlbaTypography.metricSmall)
                    .foregroundStyle(AlbaTheme.textPrimary)
                if let labelText {
                    Text(labelText)
                        .font(AlbaTypography.micro)
                        .foregroundStyle(AlbaTheme.textSecondary)
                }
            }
        }
        .frame(width: size, height: size)
    }
}

struct AlbaMacroBar: View {
    let title: String
    let value: Double
    let target: Double
    let unit: String
    var tint: Color = AlbaTheme.accentPrimary

    private var ratio: Double {
        guard target > 0 else { return 0 }
        return min(max(value / target, 0), 1.0)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(title)
                    .font(AlbaTypography.caption.weight(.medium))
                    .foregroundStyle(AlbaTheme.textPrimary)
                Spacer()
                Text("\(Int(value.rounded())) / \(Int(target.rounded())) \(unit)")
                    .font(AlbaTypography.caption.monospacedDigit())
                    .foregroundStyle(AlbaTheme.textSecondary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(AlbaTheme.surfaceSecondary)
                    Capsule()
                        .fill(tint)
                        .frame(width: max(4, geo.size.width * ratio))
                        .animation(AlbaMotion.gentle, value: ratio)
                }
            }
            .frame(height: 8)
        }
    }
}

// MARK: - Segmented Control con matchedGeometryEffect

struct AlbaSegmentedControl<Option: Hashable & Identifiable>: View {
    let options: [Option]
    @Binding var selection: Option
    let titleFor: (Option) -> String
    @Namespace private var namespace

    var body: some View {
        HStack(spacing: 4) {
            ForEach(options) { option in
                let isSelected = option == selection
                Button {
                    withAnimation(AlbaMotion.tabSwitch) {
                        selection = option
                    }
                    HapticService.shared.selection()
                } label: {
                    Text(titleFor(option))
                        .font(AlbaTypography.caption.weight(isSelected ? .semibold : .medium))
                        .foregroundStyle(isSelected ? AlbaTheme.textPrimary : AlbaTheme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background {
                            if isSelected {
                                RoundedRectangle(cornerRadius: AlbaRadius.sm - 2, style: .continuous)
                                    .fill(AlbaTheme.surfaceElevated)
                                    .shadow(color: AlbaTheme.shadowColor.opacity(0.08), radius: 4, y: 2)
                                    .matchedGeometryEffect(id: "segmentPill", in: namespace)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: AlbaRadius.sm, style: .continuous)
                .fill(AlbaTheme.surfaceSecondary)
        )
    }
}

// MARK: - Disclaimer Medico & Toast Linfa & Empty State

struct MedicalDisclaimerBanner: View {
    var compact: Bool = false

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle.fill")
                .font(.system(size: 16))
                .foregroundStyle(AlbaTheme.accentSecondary)
                .padding(.top, 1)
            Text(
                compact
                    ? "Alba offre spunti informativi di benessere: non sostituisce diagnosi o terapie mediche."
                    : "Nota informativa: i range, i suggerimenti nutrizionali e gli spunti di benessere mostrati da Alba hanno scopo educativo e di supporto personale e non sostituiscono il parere del tuo medico."
            )
            .font(AlbaTypography.caption)
            .foregroundStyle(AlbaTheme.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AlbaRadius.sm, style: .continuous)
                .fill(AlbaTheme.surfaceSecondary.opacity(0.65))
        )
        .overlay(
            RoundedRectangle(cornerRadius: AlbaRadius.sm, style: .continuous)
                .strokeBorder(AlbaTheme.divider, lineWidth: 1)
        )
    }
}

struct SapToastBanner: View {
    let points: Int
    let reason: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "leaf.fill")
                .foregroundStyle(AlbaTheme.accentPrimaryDeep)
            Text("+\(points) linfa")
                .font(AlbaTypography.pill)
                .foregroundStyle(AlbaTheme.textPrimary)
            Text("· \(reason)")
                .font(AlbaTypography.caption)
                .foregroundStyle(AlbaTheme.textSecondary)
                .lineLimit(1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(Capsule().fill(AlbaTheme.surfaceElevated.opacity(0.82)))
        )
        .overlay(Capsule().strokeBorder(AlbaTheme.accentPrimary.opacity(0.45), lineWidth: 1))
        .shadow(color: AlbaTheme.shadowColor.opacity(0.14), radius: 12, y: 5)
    }
}

struct AlbaEmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var buttonTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        AlbaCard {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 30))
                    .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                    .padding(14)
                    .background(Circle().fill(AlbaTheme.surfaceSecondary))
                Text(title)
                    .font(AlbaTypography.cardTitle)
                    .foregroundStyle(AlbaTheme.textPrimary)
                    .multilineTextAlignment(.center)
                Text(message)
                    .font(AlbaTypography.caption)
                    .foregroundStyle(AlbaTheme.textSecondary)
                    .multilineTextAlignment(.center)
                if let buttonTitle, let action {
                    AlbaPrimaryButton(title: buttonTitle, isFullWidth: false, action: action)
                        .padding(.top, 4)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
    }
}
