import Foundation

/// Lightweight accountability system — share progress via deep links, no server needed
struct AccountabilityPartner: Codable, Identifiable {
    let id: UUID
    var name: String
    var emoji: String
    var addedAt: Date

    init(name: String, emoji: String = "🤝") {
        id = UUID()
        self.name = name
        self.emoji = emoji
        addedAt = Date()
    }
}

/// Weekly accountability report — shareable summary of habit progress
struct AccountabilityReport {
    let weekOf: Date
    let totalHabits: Int
    let completionRate: Double
    let bestStreak: Int
    let bestHabitName: String
    let completedDays: Int
    let totalDays: Int

    /// Generate shareable text for messaging apps
    var shareText: String {
        let pct = Int(completionRate * 100)
        let weekFormatter = DateFormatter()
        weekFormatter.dateFormat = "MMM d"
        let weekLabel = weekFormatter.string(from: weekOf)

        return """
        🌱 Tendril — Week of \(weekLabel)

        📊 \(pct)% consistency (\(completedDays)/\(totalDays) days)
        🔥 Best streak: \(bestStreak) days (\(bestHabitName))
        🌿 Tracking \(totalHabits) habits

        Keep growing! 💪
        """
    }

    /// Generate share URL with encoded stats (no server needed)
    var shareURL: URL? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "theknack2020-sketch.github.io"
        components.path = "/Tendril/share"
        components.queryItems = [
            URLQueryItem(name: "w", value: "\(Int(weekOf.timeIntervalSince1970))"),
            URLQueryItem(name: "r", value: "\(Int(completionRate * 100))"),
            URLQueryItem(name: "s", value: "\(bestStreak)"),
            URLQueryItem(name: "h", value: "\(totalHabits)"),
        ]
        return components.url
    }
}
