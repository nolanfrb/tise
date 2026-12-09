import Foundation

/// The app's dependency graph, built once at launch and handed to the composition root.
final class AppContainer {
    let promptRepository: PromptRepository
    let seenPromptRepository: SeenPromptRepository
    let playerRepository: PlayerRepository

    init(promptRepository: PromptRepository, seenPromptRepository: SeenPromptRepository, playerRepository: PlayerRepository) {
        self.promptRepository = promptRepository
        self.seenPromptRepository = seenPromptRepository
        self.playerRepository = playerRepository
    }

    static let live = AppContainer(
        promptRepository: PromptRepository(bundle: .main),
        seenPromptRepository: SeenPromptRepository(defaults: .standard),
        playerRepository: PlayerRepository(defaults: .standard)
    )

    static let preview: AppContainer = {
        let defaults = UserDefaults(suiteName: "com.nolanfribault.tise.preview") ?? .standard
        let players = PlayerRepository(defaults: defaults)
        players.save(PlayerPreviewData.players)
        return AppContainer(
            promptRepository: PromptRepository(bundle: .main),
            seenPromptRepository: SeenPromptRepository(defaults: defaults),
            playerRepository: players
        )
    }()
}
