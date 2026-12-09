import SwiftUI

/// A dealt card: what refusing costs, who it is for, and its text with player names highlighted.
struct PromptCard: View {
    let draw: Draw

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SipsChip(count: draw.prompt.sips, kind: draw.prompt.kind)
            Spacer(minLength: 16)
            VStack(spacing: 12) {
                PromptLead(draw: draw)
                    .font(AppType.headline)
                    .foregroundStyle(AppColors.textSecondary)
                if let alternative = draw.alternative {
                    DilemmaChoices(first: draw.text.highlighted, second: alternative.highlighted)
                } else {
                    Text(draw.text.highlighted)
                        .font(AppType.prompt)
                        .foregroundStyle(AppColors.textPrimary)
                        .minimumScaleFactor(0.5)
                }
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            Spacer(minLength: 16)
            GlowSymbol(name: draw.prompt.level.symbol, colors: draw.prompt.level.colors, size: 40)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(24)
        .cardSurface()
        .accessibilityElement(children: .combine)
    }
}

/// The two choices of a « Tu préfères » card, numbered as the table shows them with its fingers.
private struct DilemmaChoices: View {
    let first: AttributedString
    let second: AttributedString

    var body: some View {
        VStack(spacing: 10) {
            DilemmaChoice(number: 1, text: first)
            Text("ou")
                .font(AppType.headline)
                .foregroundStyle(AppColors.textSecondary)
            DilemmaChoice(number: 2, text: second)
        }
    }
}

/// One numbered choice of a « Tu préfères » card.
private struct DilemmaChoice: View {
    let number: Int
    let text: AttributedString

    @ScaledMetric(relativeTo: .caption) private var badgeSize: CGFloat = 28

    var body: some View {
        VStack(spacing: 6) {
            Text(number, format: .number)
                .font(AppType.tag)
                .foregroundStyle(AppColors.background)
                .frame(width: badgeSize, height: badgeSize)
                .background(AppColors.rather, in: .circle)
            Text(text)
                .font(AppType.prompt)
                .foregroundStyle(AppColors.textPrimary)
                .minimumScaleFactor(0.5)
        }
    }
}

private extension RenderedPrompt {
    var highlighted: AttributedString {
        segments.reduce(into: AttributedString()) { result, segment in
            switch segment {
            case .text(let run):
                result += AttributedString(run)
            case .name(let name):
                var highlighted = AttributedString(name)
                highlighted.foregroundColor = AppColors.accent
                result += highlighted
            }
        }
    }
}

/// The line above a card's text: the statement's opening words, or whose truth or dare it is.
private struct PromptLead: View {
    let draw: Draw

    var body: some View {
        switch draw.prompt.kind {
        case .statement:
            Text(verbatim: Prompt.statementLead)
        case .truth:
            Text("Vérité pour \(draw.player?.name ?? "")")
        case .dare:
            Text("Action pour \(draw.player?.name ?? "")")
        case .ask:
            Text("Réponds sans filtre")
        case .vote:
            Text("Tout le monde vote")
        case .point:
            Text("Tout le monde pointe")
        case .ten:
            Text("\(draw.player?.name ?? "") lit à voix haute : \(Prompt.tenLead(score: draw.prompt.score ?? 10))")
        case .rather:
            Text("\(draw.player?.name ?? "") lit à voix haute : \(Prompt.ratherLead)")
        }
    }
}

#Preview("Card — tu préfères") {
    if let draw = PromptPreviewData.draw(.rather) {
        PromptCard(draw: draw)
            .padding()
            .appPreview()
    }
}

#Preview("Card — never have I ever") {
    if let draw = PromptPreviewData.draw(.statement) {
        PromptCard(draw: draw)
            .padding()
            .appPreview()
    }
}

#Preview("Card — sans tact question") {
    if let draw = PromptPreviewData.draw(.ask) {
        PromptCard(draw: draw)
            .padding()
            .appPreview()
    }
}

#Preview("Card — c'est un 10 mais") {
    if let draw = PromptPreviewData.draw(.ten) {
        PromptCard(draw: draw)
            .padding()
            .appPreview()
    }
}

#Preview("Card — hot dare with a target") {
    if let draw = PromptPreviewData.draw(.dare) {
        PromptCard(draw: draw)
            .padding()
            .appPreview()
    }
}
