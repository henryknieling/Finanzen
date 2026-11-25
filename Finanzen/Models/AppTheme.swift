import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "System"
        case .light: String(localized: "Hell")
        case .dark: String(localized: "Dunkel")
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

extension Color {
    static let navy = Color("Navy")
    static let ledgerMint = Color(red: 0.443, green: 0.843, blue: 0.710)
}

extension View {
    func surfaceCard(cornerRadius: CGFloat = 20) -> some View {
        background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }

    func heroCard(cornerRadius: CGFloat = 28) -> some View {
        background {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(LinearGradient(colors: [Color.navy, Color.navy.opacity(0.82)], startPoint: .topLeading, endPoint: .bottomTrailing))
        }
        .shadow(color: Color.navy.opacity(0.25), radius: 18, y: 10)
    }
}

struct SlimBarStyle: ProgressViewStyle {
    var fill: Color = .navy
    var track: Color = .primary.opacity(0.1)

    func makeBody(configuration: Configuration) -> some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(track)
                Capsule()
                    .fill(fill)
                    .frame(width: max(proxy.size.height, proxy.size.width * (configuration.fractionCompleted ?? 0)))
            }
        }
        .frame(height: 6)
        .animation(.smooth, value: configuration.fractionCompleted)
    }
}
