import ActivityKit
import Foundation
import OSLog

private let logger = Logger(subsystem: "com.ufuk.tendril", category: "LiveActivity")

/// Manages the daily habit progress Live Activity
enum LiveActivityManager {
    /// Start a Live Activity for today's habit tracking
    @MainActor
    static func startActivity(totalHabits: Int, habitNames: [String], completedCount: Int, currentStreak: Int) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            logger.info("Live Activities not enabled")
            return
        }

        // End any existing activity first
        endAllActivities()

        let attributes = HabitProgressAttributes(
            totalHabits: totalHabits,
            habitNames: Array(habitNames.prefix(5))
        )

        let state = HabitProgressAttributes.ContentState(
            completedCount: completedCount,
            lastCompletedHabit: nil,
            currentStreak: currentStreak
        )

        let content = ActivityContent(state: state, staleDate: nil, relevanceScore: 75)

        do {
            _ = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
            logger.info("Live Activity started: \(completedCount)/\(totalHabits)")
        } catch {
            logger.error("Failed to start Live Activity: \(error.localizedDescription)")
        }
    }

    /// Update the Live Activity when a habit is completed
    @MainActor
    static func updateActivity(completedCount: Int, totalHabits: Int, lastHabit: String?, currentStreak: Int) {
        let state = HabitProgressAttributes.ContentState(
            completedCount: completedCount,
            lastCompletedHabit: lastHabit,
            currentStreak: currentStreak
        )

        let content = ActivityContent(state: state, staleDate: nil, relevanceScore: Double(completedCount * 20))

        Task {
            for activity in Activity<HabitProgressAttributes>.activities {
                await activity.update(content)
                logger.info("Live Activity updated: \(completedCount)/\(totalHabits)")
            }
        }
    }

    /// End all habit progress Live Activities
    @MainActor
    static func endAllActivities() {
        Task {
            for activity in Activity<HabitProgressAttributes>.activities {
                let finalState = HabitProgressAttributes.ContentState(
                    completedCount: activity.content.state.completedCount,
                    lastCompletedHabit: activity.content.state.lastCompletedHabit,
                    currentStreak: activity.content.state.currentStreak
                )
                let content = ActivityContent(state: finalState, staleDate: nil, relevanceScore: 0)
                await activity.end(content, dismissalPolicy: .immediate)
            }
        }
    }
}
