import Foundation

enum SharedConfig {
    static let groupID = "group.de.claua.barapause"
    static var groupDefaults: UserDefaults? {
        UserDefaults(suiteName: groupID)
    }
    static var appGroupAvailable: Bool {
        groupDefaults != nil
    }
    // The standard store is used only for basic UI previews. Screen Time
    // monitoring must explicitly reject unavailable App Group access.
    static var defaults: UserDefaults {
        groupDefaults ?? .standard
    }
    static let activityName = "barapause.daily"
    static let thresholdName = "barapause.threshold"
    static let selectionKey = "screenTimeSelection"
    static let limitKey = "dailyLimitMinutes"
    static let focusEndKey = "focusEnd"
    static let widgetTargetKey = "favoriteTarget"
    static let limitReachedKey = "limitReached"
    static let searchHistoryKey = "searchHistory"

    static let inboxKey = "savedHTTPSLinks"
    private static let legacyLinkKey = "sharedIncomingLink"

    static func reviewURL(_ input: String) -> URL? {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        let forbidden = CharacterSet.whitespacesAndNewlines.union(.controlCharacters)
        guard text.utf8.count <= 2048,
              !text.unicodeScalars.contains(where: { forbidden.contains($0) }),
              let parts = URLComponents(string: text),
              parts.scheme?.lowercased() == "https", let host = parts.host, !host.isEmpty,
              parts.user == nil, parts.password == nil else { return nil }
        return parts.url
    }

    static func inbox(in store: UserDefaults) -> [String] {
        let legacy = store.string(forKey: legacyLinkKey).map { [$0] } ?? []
        var seen = Set<String>()
        return Array((legacy + (store.stringArray(forKey: inboxKey) ?? []))
            .compactMap { reviewURL($0)?.absoluteString }.filter { seen.insert($0).inserted }.prefix(30))
    }

    @discardableResult
    static func saveLink(_ input: String, in store: UserDefaults) -> Bool {
        guard let link = reviewURL(input)?.absoluteString else { return false }
        store.set(Array(([link] + inbox(in: store).filter { $0 != link }).prefix(30)), forKey: inboxKey)
        store.removeObject(forKey: legacyLinkKey)
        return true
    }

    static func deleteLink(_ link: String, in store: UserDefaults) {
        store.set(inbox(in: store).filter { $0 != link }, forKey: inboxKey)
        store.removeObject(forKey: legacyLinkKey)
    }

    static func focusCountdown(end: TimeInterval, at date: Date) -> Int {
        let remaining = end - date.timeIntervalSince1970
        guard remaining.isFinite, remaining > 0 else { return 0 }
        return Int(min(10800, remaining).rounded(.up))
    }

    static func focusRemaining(at date: Date = Date()) -> TimeInterval {
        max(0, defaults.double(forKey: focusEndKey) - date.timeIntervalSince1970)
    }
    static func startFocus(minutes: Int) {
        defaults.set(Date().addingTimeInterval(TimeInterval(max(5, min(minutes, 180)) * 60))
            .timeIntervalSince1970, forKey: focusEndKey)
    }
    static func endFocus() {
        defaults.removeObject(forKey: focusEndKey)
    }
}
