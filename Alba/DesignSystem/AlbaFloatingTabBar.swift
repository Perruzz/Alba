import SwiftUI

enum MainTab: String, CaseIterable, Identifiable {
    case home
    case health
    case body
    case mind
    case report

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "Alba"
        case .health: return "Salute"
        case .body: return "Corpo"
        case .mind: return "Mente"
        case .report: return "Report"
        }
    }

    var icon: String {
        switch self {
        case .home: return "leaf.fill"
        case .health: return "heart.text.square.fill"
        case .body: return "figure.walk"
        case .mind: return "sparkles"
        case .report: return "doc.richtext.fill"
        }
    }
}

struct AlbaFloatingTabBar: View {
    @Binding var selectedTab: MainTab
    @Namespace private var namespace

    var body: some View {
        HStack(spacing: 4) {
            ForEach(MainTab.allCases) { tab in
                let isSelected = selectedTab == tab
                Button {
                    if selectedTab != tab {
                        withAnimation(AlbaMotion.tabSwitch) {
                            selectedTab = tab
                        }
                        HapticService.shared.selection()
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.icon)
                            .font(.system(size: isSelected ? 18 : 17, weight: isSelected ? .semibold : .regular))
                            .scaleEffect(isSelected ? 1.06 : 1.0)
                        Text(tab.title)
                            .font(.system(size: 10.5, weight: isSelected ? .semibold : .medium, design: .rounded))
                    }
                    .foregroundStyle(isSelected ? AlbaTheme.textPrimary : AlbaTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(AlbaTheme.accentPrimary.opacity(0.24))
                                .matchedGeometryEffect(id: "activeFloatingTab", in: namespace)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .fill(AlbaTheme.surfaceElevated.opacity(0.76))
                )
        }
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(AlbaTheme.divider.opacity(0.95), lineWidth: 1)
        )
        .shadow(color: AlbaTheme.shadowColor.opacity(0.14), radius: 18, x: 0, y: 8)
        .padding(.horizontal, 16)
    }
}
