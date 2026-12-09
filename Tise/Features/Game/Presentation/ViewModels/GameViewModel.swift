import Observation

/// What the table is looking at, numbered so that every new round animates in.
struct Round: Equatable {
    enum Stage: Equatable {
        case choice(Player)
        case card(Draw)
        case exhausted
    }

    let number: Int
    let stage: Stage
}

/// Deals the cards of one party and passes the turn around the table.
@Observable
final class GameViewModel {
    let setup: GameSetup

    private(set) var state: ViewState<Round> = .loading

    private let repository: PromptRepository
    private let seenRepository: SeenPromptRepository
    private let roster: PlayerRoster
    private var deck: Deck?
    private var seen: Set<Prompt.ID> = []
    private var turn = 0
    private var roundNumber = 0

    init(setup: GameSetup, repository: PromptRepository, seenRepository: SeenPromptRepository, roster: PlayerRoster) {
        self.setup = setup
        self.repository = repository
        self.seenRepository = seenRepository
        self.roster = roster
    }

    var progress: Double {
        deck?.progress ?? 0
    }

    func load() async {
        guard deck == nil else { return }
        do {
            seen = seenRepository.seen()
            deck = Deck(prompts: try await repository.prompts(), setup: setup, seen: seen)
            turn = Int.random(in: 0..<max(roster.players.count, 1))
            startRound()
        } catch {
            state = .failed(error)
        }
    }

    func retry() async {
        state = .loading
        await load()
    }

    /// Deals the truth or the dare the current player picked.
    func choose(_ kind: PromptKind) {
        publish(deal([kind], for: currentPlayer))
    }

    /// Replaces the card on the table with another of the same kind, for the same player.
    func skip() {
        guard case .loaded(let round) = state, case .card(let draw) = round.stage else { return }
        publish(deal([draw.prompt.kind], for: draw.player))
    }

    /// Moves on to the next round, handing the turn to the next player when the game rotates turns.
    func next() {
        if setup.game.rotatesTurns {
            turn += 1
        }
        startRound()
    }

    private var currentPlayer: Player? {
        let players = roster.players
        return players.isEmpty ? nil : players[turn % players.count]
    }

    private func startRound() {
        switch setup.game {
        case .truthOrDare:
            publish(currentPlayer.map(Round.Stage.choice) ?? .exhausted)
        case .neverHaveIEver:
            publish(deal([.statement], for: nil))
        case .blunt, .ten, .wouldRather:
            publish(deal(setup.game.kinds, for: currentPlayer))
        }
    }

    private func deal(_ kinds: Set<PromptKind>, for player: Player?) -> Round.Stage {
        guard let draw = deck?.draw(kinds, for: player, among: roster.players) else { return .exhausted }
        remember()
        return .card(draw)
    }

    /// Saves the cards seen so far, so the next party starts with the ones the table has not had yet.
    private func remember() {
        guard let deck else { return }
        seen = deck.seen(mergingInto: seen)
        seenRepository.save(seen)
    }

    private func publish(_ stage: Round.Stage) {
        roundNumber += 1
        state = .loaded(Round(number: roundNumber, stage: stage))
    }
}
