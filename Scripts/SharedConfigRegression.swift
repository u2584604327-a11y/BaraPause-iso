import Foundation

@main
enum SharedConfigRegression {
    static func main() {
        let suite = "barapause.regression." + UUID().uuidString
        guard let defaults = UserDefaults(suiteName: suite) else { fatalError("test suite unavailable") }
        defer { defaults.removePersistentDomain(forName: suite) }

        defaults.set("https://example.org/legacy", forKey: "sharedIncomingLink")
        precondition(SharedConfig.inbox(in: defaults) == ["https://example.org/legacy"])
        for rejected in ["http://example.org", "https://user@example.org", "https://", "https://example.org/a b", "https://example.org/" + String(repeating: "x", count: 2048)] {
            precondition(!SharedConfig.saveLink(rejected, in: defaults))
        }
        precondition(SharedConfig.saveLink(" https://example.org/one ", in: defaults))
        precondition(SharedConfig.inbox(in: defaults) == ["https://example.org/one", "https://example.org/legacy"])
        precondition(defaults.string(forKey: "sharedIncomingLink") == nil)
        precondition(SharedConfig.saveLink("https://example.org/one", in: defaults))
        precondition(SharedConfig.inbox(in: defaults).count == 2)
        SharedConfig.deleteLink("https://example.org/one", in: defaults)
        precondition(SharedConfig.inbox(in: defaults) == ["https://example.org/legacy"])
        for i in 0..<31 { precondition(SharedConfig.saveLink("https://example.org/\(i)", in: defaults)) }
        let links = SharedConfig.inbox(in: defaults)
        precondition(links.count == 30 && links.first == "https://example.org/30" && links.last == "https://example.org/1")
        let start = Date(timeIntervalSince1970: 200)
        let deadline: TimeInterval = 500
        precondition(SharedConfig.focusCountdown(end: deadline, at: start) == 300)
        precondition(SharedConfig.focusCountdown(end: deadline, at: start.addingTimeInterval(67.1)) == 233)
        precondition(SharedConfig.focusCountdown(end: deadline, at: start.addingTimeInterval(300)) == 0)
        precondition(SharedConfig.focusCountdown(end: deadline, at: start.addingTimeInterval(360)) == 0)
        precondition(SharedConfig.focusCountdown(end: .infinity, at: start) == 0)
        print("PASS: original deadline, resume after background, expiry, invalid deadline")
        print("PASS: invalid links, migration, deduplication, deletion, capacity")
    }
}
