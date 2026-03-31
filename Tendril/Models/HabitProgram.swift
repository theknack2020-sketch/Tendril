import SwiftUI

/// Pre-built habit program templates — curated routines users can add with one tap
struct HabitTemplate: Identifiable {
    let id: String
    let name: String
    let icon: String
    let color: String
    let timeBlock: TimeBlock
    let hasDuration: Bool
    let targetDuration: TimeInterval
    let healthKitType: String?
    let healthKitGoal: Double
}

/// Curated program — a collection of habits designed to work together
struct HabitProgram: Identifiable {
    let id: String
    let name: String
    let subtitle: String
    let icon: String
    let accentColor: String
    let duration: String // "7 days", "21 days", "Ongoing"
    let habits: [HabitTemplate]
    let isPro: Bool

    var habitCount: String {
        "\(habits.count) habits"
    }
}

// MARK: - Program Library

enum ProgramLibrary {
    static let all: [HabitProgram] = [
        healthyMorning,
        mindfulEvening,
        fitnessKickstart,
        deepFocus,
        selfCareWeek,
        hydrationChallenge,
    ]

    static let free: [HabitProgram] = [healthyMorning, hydrationChallenge]

    // MARK: - Healthy Morning (FREE)

    static let healthyMorning = HabitProgram(
        id: "healthy_morning",
        name: "Healthy Morning",
        subtitle: "Start every day with intention",
        icon: "sunrise.fill",
        accentColor: "coral",
        duration: "Ongoing",
        habits: [
            HabitTemplate(
                id: "hm_meditate", name: "Meditate", icon: "brain.head.profile.fill",
                color: "sage", timeBlock: .morning,
                hasDuration: true, targetDuration: 300,
                healthKitType: nil, healthKitGoal: 0
            ),
            HabitTemplate(
                id: "hm_water", name: "Drink Water", icon: "drop.fill",
                color: "sky", timeBlock: .morning,
                hasDuration: false, targetDuration: 0,
                healthKitType: "dietaryWater", healthKitGoal: 500
            ),
            HabitTemplate(
                id: "hm_stretch", name: "Morning Stretch", icon: "figure.flexibility",
                color: "coral", timeBlock: .morning,
                hasDuration: true, targetDuration: 600,
                healthKitType: nil, healthKitGoal: 0
            ),
            HabitTemplate(
                id: "hm_journal", name: "Gratitude Journal", icon: "book.fill",
                color: "amber", timeBlock: .morning,
                hasDuration: false, targetDuration: 0,
                healthKitType: nil, healthKitGoal: 0
            ),
        ],
        isPro: false
    )

    // MARK: - Mindful Evening (PRO)

    static let mindfulEvening = HabitProgram(
        id: "mindful_evening",
        name: "Mindful Evening",
        subtitle: "Wind down and sleep better",
        icon: "moon.stars.fill",
        accentColor: "lavender",
        duration: "Ongoing",
        habits: [
            HabitTemplate(
                id: "me_screens", name: "Screens Off", icon: "iphone.slash",
                color: "lavender", timeBlock: .evening,
                hasDuration: false, targetDuration: 0,
                healthKitType: nil, healthKitGoal: 0
            ),
            HabitTemplate(
                id: "me_read", name: "Read 20 min", icon: "book.fill",
                color: "sky", timeBlock: .evening,
                hasDuration: true, targetDuration: 1200,
                healthKitType: nil, healthKitGoal: 0
            ),
            HabitTemplate(
                id: "me_breathe", name: "Breathing Exercise", icon: "wind",
                color: "sage", timeBlock: .evening,
                hasDuration: true, targetDuration: 300,
                healthKitType: nil, healthKitGoal: 0
            ),
            HabitTemplate(
                id: "me_reflect", name: "Daily Reflection", icon: "pencil.line",
                color: "amber", timeBlock: .evening,
                hasDuration: false, targetDuration: 0,
                healthKitType: nil, healthKitGoal: 0
            ),
        ],
        isPro: true
    )

    // MARK: - Fitness Kickstart (PRO)

    static let fitnessKickstart = HabitProgram(
        id: "fitness_kickstart",
        name: "Fitness Kickstart",
        subtitle: "Build an active lifestyle in 21 days",
        icon: "figure.run",
        accentColor: "coral",
        duration: "21 days",
        habits: [
            HabitTemplate(
                id: "fk_steps", name: "10K Steps", icon: "figure.walk",
                color: "coral", timeBlock: .anytime,
                hasDuration: false, targetDuration: 0,
                healthKitType: "stepCount", healthKitGoal: 10000
            ),
            HabitTemplate(
                id: "fk_workout", name: "Workout", icon: "dumbbell.fill",
                color: "ember", timeBlock: .morning,
                hasDuration: true, targetDuration: 1800,
                healthKitType: nil, healthKitGoal: 0
            ),
            HabitTemplate(
                id: "fk_water", name: "Hydrate (2L)", icon: "drop.fill",
                color: "sky", timeBlock: .anytime,
                hasDuration: false, targetDuration: 0,
                healthKitType: "dietaryWater", healthKitGoal: 2000
            ),
            HabitTemplate(
                id: "fk_sleep", name: "Sleep by 11 PM", icon: "bed.double.fill",
                color: "lavender", timeBlock: .evening,
                hasDuration: false, targetDuration: 0,
                healthKitType: nil, healthKitGoal: 0
            ),
        ],
        isPro: true
    )

    // MARK: - Deep Focus (PRO)

    static let deepFocus = HabitProgram(
        id: "deep_focus",
        name: "Deep Focus",
        subtitle: "Sharpen concentration and productivity",
        icon: "target",
        accentColor: "ember",
        duration: "Ongoing",
        habits: [
            HabitTemplate(
                id: "df_focus", name: "Deep Work Block", icon: "timer",
                color: "ember", timeBlock: .morning,
                hasDuration: true, targetDuration: 2700,
                healthKitType: nil, healthKitGoal: 0
            ),
            HabitTemplate(
                id: "df_plan", name: "Plan Tomorrow", icon: "checklist",
                color: "sage", timeBlock: .evening,
                hasDuration: false, targetDuration: 0,
                healthKitType: nil, healthKitGoal: 0
            ),
            HabitTemplate(
                id: "df_nophone", name: "Phone-Free Hour", icon: "iphone.slash",
                color: "lavender", timeBlock: .afternoon,
                hasDuration: true, targetDuration: 3600,
                healthKitType: nil, healthKitGoal: 0
            ),
        ],
        isPro: true
    )

    // MARK: - Self-Care Week (PRO)

    static let selfCareWeek = HabitProgram(
        id: "selfcare_week",
        name: "Self-Care Reset",
        subtitle: "7 days of intentional wellness",
        icon: "heart.fill",
        accentColor: "sage",
        duration: "7 days",
        habits: [
            HabitTemplate(
                id: "sc_walk", name: "Nature Walk", icon: "leaf.fill",
                color: "sage", timeBlock: .afternoon,
                hasDuration: true, targetDuration: 1200,
                healthKitType: nil, healthKitGoal: 0
            ),
            HabitTemplate(
                id: "sc_cook", name: "Cook a Meal", icon: "fork.knife",
                color: "amber", timeBlock: .evening,
                hasDuration: false, targetDuration: 0,
                healthKitType: nil, healthKitGoal: 0
            ),
            HabitTemplate(
                id: "sc_creative", name: "Creative Time", icon: "paintpalette.fill",
                color: "coral", timeBlock: .afternoon,
                hasDuration: true, targetDuration: 1800,
                healthKitType: nil, healthKitGoal: 0
            ),
            HabitTemplate(
                id: "sc_unplug", name: "Digital Detox", icon: "wifi.slash",
                color: "lavender", timeBlock: .evening,
                hasDuration: true, targetDuration: 3600,
                healthKitType: nil, healthKitGoal: 0
            ),
        ],
        isPro: true
    )

    // MARK: - Hydration Challenge (FREE)

    static let hydrationChallenge = HabitProgram(
        id: "hydration_challenge",
        name: "Hydration Challenge",
        subtitle: "Drink enough water every day",
        icon: "drop.fill",
        accentColor: "sky",
        duration: "30 days",
        habits: [
            HabitTemplate(
                id: "hc_morning", name: "Morning Glass", icon: "cup.and.saucer.fill",
                color: "sky", timeBlock: .morning,
                hasDuration: false, targetDuration: 0,
                healthKitType: nil, healthKitGoal: 0
            ),
            HabitTemplate(
                id: "hc_lunch", name: "Lunch Hydration", icon: "drop.fill",
                color: "sky", timeBlock: .afternoon,
                hasDuration: false, targetDuration: 0,
                healthKitType: nil, healthKitGoal: 0
            ),
            HabitTemplate(
                id: "hc_evening", name: "Evening Water", icon: "drop.fill",
                color: "sage", timeBlock: .evening,
                hasDuration: false, targetDuration: 0,
                healthKitType: nil, healthKitGoal: 0
            ),
        ],
        isPro: false
    )
}
