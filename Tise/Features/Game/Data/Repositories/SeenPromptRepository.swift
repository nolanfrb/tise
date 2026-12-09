import Foundation

/// Remembers on the device which cards have already come out, so the next party deals the others first.
nonisolated final class SeenPromptRepository {
    private static let storageKey = "seenPrompts"

    private let defaults: UserDefaults

    init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    func seen() -> Set<Prompt.ID> {
        Set(defaults.stringArray(forKey: Self.storageKey) ?? [])
    }

    func save(_ seen: Set<Prompt.ID>) {
        defaults.set(seen.sorted(), forKey: Self.storageKey)
    }
}
