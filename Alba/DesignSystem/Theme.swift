import SwiftUI
import UIKit

// MARK: - Color Hex & Adaptive Helpers

extension Color {
    init(hex: String, alpha: Double = 1.0) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b: UInt64
        switch cleaned.count {
        case 6:
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 3:
            (r, g, b) = (((int >> 8) & 0xF) * 17, ((int >> 4) & 0xF) * 17, (int & 0xF) * 17)
        default:
            (r, g, b) = (246, 241, 233)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255.0,
            green: Double(g) / 255.0,
            blue: Double(b) / 255.0,
            opacity: alpha
        )
    }

    static func adaptive(light: String, dark: String) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(Color(hex: hex))
        })
    }
}

// MARK: - Palette Autunnale Pastello (Light caldo / Dark autunnale notturno)

enum AlbaTheme {
    /// Sfondo primario: Beige crema (#F6F1E9) / Notte cacao (#1C1714)
    static let backgroundPrimary = Color.adaptive(light: "#F6F1E9", dark: "#1C1714")
    /// Superficie secondaria: Sabbia chiara (#EDE4D3) / Terra scura (#26201B)
    static let surfaceSecondary = Color.adaptive(light: "#EDE4D3", dark: "#26201B")
    /// Superficie card elevata: Carta pergamena (#FAF7F2) / Noce caldo (#302822)
    static let surfaceElevated = Color.adaptive(light: "#FAF7F2", dark: "#302822")

    /// Accento primario: Verde salvia pastello (#8FA98F)
    static let accentPrimary = Color.adaptive(light: "#8FA98F", dark: "#9BB59B")
    /// Accento primario profondo: Verde muschio tenue (#6B846B)
    static let accentPrimaryDeep = Color.adaptive(light: "#6B846B", dark: "#7C987C")

    /// Accento secondario: Marrone nocciola morbido (#A68A73)
    static let accentSecondary = Color.adaptive(light: "#A68A73", dark: "#C0A48D")
    /// Accento calore: Terracotta polverosa (#C88A70)
    static let accentWarm = Color.adaptive(light: "#C88A70", dark: "#D69B82")

    /// Testi caldi: Cacao caldo (#3E322B)
    static let textPrimary = Color.adaptive(light: "#3E322B", dark: "#F2EAE0")
    static let textSecondary = Color.adaptive(light: "#6F5E53", dark: "#C7B9AC")
    static let textTertiary = Color.adaptive(light: "#9A8A7E", dark: "#96877B")

    /// Separatori & bordi morbidi
    static let divider = Color.adaptive(light: "#DFD5C5", dark: "#3E342C")

    /// Stati semantici armonizzati (mai rossi/verdi neon)
    static let statusOptimal = Color.adaptive(light: "#748B62", dark: "#92AB7F")
    static let statusOptimalBg = Color.adaptive(light: "#E8EEE2", dark: "#293224")

    static let statusWarning = Color.adaptive(light: "#C79A4B", dark: "#D8AF63")
    static let statusWarningBg = Color.adaptive(light: "#F5EEDB", dark: "#352D1E")

    static let statusAlert = Color.adaptive(light: "#B8614A", dark: "#D07B63")
    static let statusAlertBg = Color.adaptive(light: "#F3E2DC", dark: "#38241F")

    /// Toni extra per l'Albero del Benessere e grafici
    static let trunkWood = Color.adaptive(light: "#6D5445", dark: "#8B6E5C")
    static let blossomCream = Color.adaptive(light: "#FAF2E8", dark: "#F4E4D4")
    static let sunriseGlow = Color.adaptive(light: "#EBC8A4", dark: "#8D5E44")
    static let shadowColor = Color.adaptive(light: "#5A4435", dark: "#080605")

    static let cardShadowOpacity: Double = 0.07
}

// MARK: - Tipografia Editoriale (Serif + Rounded + Sans)

enum AlbaTypography {
    static let heroTitle = Font.system(size: 32, weight: .semibold, design: .serif)
    static let title = Font.system(size: 24, weight: .semibold, design: .serif)
    static let sectionTitle = Font.system(size: 19, weight: .semibold, design: .serif)
    static let cardTitle = Font.system(size: 17, weight: .semibold, design: .serif)
    static let quote = Font.system(size: 16, weight: .regular, design: .serif).italic()

    static let metricHero = Font.system(size: 34, weight: .bold, design: .rounded)
    static let metric = Font.system(size: 22, weight: .bold, design: .rounded)
    static let metricSmall = Font.system(size: 16, weight: .semibold, design: .rounded)
    static let pill = Font.system(size: 13, weight: .semibold, design: .rounded)
    static let timer = Font.system(size: 46, weight: .medium, design: .rounded)

    static let body = Font.system(size: 15, weight: .regular, design: .default)
    static let bodyMedium = Font.system(size: 15, weight: .medium, design: .default)
    static let caption = Font.system(size: 13, weight: .regular, design: .default)
    static let micro = Font.system(size: 11, weight: .medium, design: .default)
}

// MARK: - Spaziature, Raggi e Fisica delle Animazioni

enum AlbaSpacing {
    static let xs: CGFloat = 6
    static let sm: CGFloat = 10
    static let md: CGFloat = 16
    static let lg: CGFloat = 22
    static let xl: CGFloat = 28
    static let tabBarBottomClearance: CGFloat = 112
}

enum AlbaRadius {
    static let sm: CGFloat = 12
    static let md: CGFloat = 18
    static let lg: CGFloat = 24
    static let pill: CGFloat = 999
}

enum AlbaMotion {
    static let gentle = Animation.spring(response: 0.55, dampingFraction: 0.82)
    static let snappy = Animation.spring(response: 0.36, dampingFraction: 0.78)
    static let bloom = Animation.spring(response: 0.68, dampingFraction: 0.70)
    static let tabSwitch = Animation.spring(response: 0.34, dampingFraction: 0.80)
}

// MARK: - Sfondo Pagina Alba

struct AlbaPageBackgroundModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background {
                ZStack {
                    AlbaTheme.backgroundPrimary.ignoresSafeArea()
                    RadialGradient(
                        colors: [
                            AlbaTheme.sunriseGlow.opacity(0.22),
                            AlbaTheme.surfaceSecondary.opacity(0.18),
                            Color.clear
                        ],
                        center: .topTrailing,
                        startRadius: 20,
                        endRadius: 420
                    )
                    .ignoresSafeArea()
                }
            }
    }
}

extension View {
    func albaPageBackground() -> some View {
        modifier(AlbaPageBackgroundModifier())
    }
}
