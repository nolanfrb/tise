import SwiftUI

/// The neon glyphs that stand for a game, on its tile and on the turn card.
struct GameArt: View {
    let game: Game
    var size: CGFloat = 76

    var body: some View {
        switch game {
        case .truthOrDare:
            HStack(spacing: -size / 8) {
                GlowSymbol(name: "questionmark", colors: [Color(hex: 0x8FA2FF), AppColors.truth], size: size)
                GlowSymbol(name: "exclamationmark", colors: [AppColors.accentSoft, AppColors.accent], size: size)
            }
        case .neverHaveIEver:
            GlowSymbol(name: "hand.raised.fingers.spread.fill", colors: [Color(hex: 0xFFE07A), Color(hex: 0xFF9F1C)], size: size)
        case .blunt:
            GlowSymbol(name: "quote.bubble.fill", colors: [Color(hex: 0xFFA26B), AppColors.blunt], size: size)
        case .ten:
            GlowSymbol(name: "10.circle.fill", colors: [Color(hex: 0xB9F8CF), AppColors.ten], size: size)
        case .wouldRather:
            GlowSymbol(name: "arrow.triangle.branch", colors: [Color(hex: 0xBAE6FD), AppColors.rather], size: size)
        }
    }
}

#Preview("Game art") {
    HStack(spacing: 40) {
        GameArt(game: .truthOrDare)
        GameArt(game: .neverHaveIEver)
        GameArt(game: .blunt)
        GameArt(game: .ten)
        GameArt(game: .wouldRather)
    }
    .appPreview()
}
