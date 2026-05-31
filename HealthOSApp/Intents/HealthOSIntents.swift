import AppIntents
import Foundation

// MARK: - Log Weight

struct LogWeightIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Weight"
    static var description = IntentDescription("Log your current weight to HealthOS")

    @Parameter(title: "Weight (kg)", description: "Your current weight in kilograms")
    var weightKg: Double

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        try await APIClient.shared.logMetric(type: "weight", value: weightKg, unit: "kg")
        return .result(dialog: "Logged \(String(format: "%.1f", weightKg))kg. Keep it consistent!")
    }
}

// MARK: - Readiness Score

struct ReadinessIntent: AppIntent {
    static var title: LocalizedStringResource = "Get Readiness Score"
    static var description = IntentDescription("Check your today's readiness score")

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let score = try await APIClient.shared.getReadinessToday()
        return .result(dialog: "Your readiness today is \(score.score) — \(score.label).")
    }
}

// MARK: - Log Water

struct LogWaterIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Water"
    static var description = IntentDescription("Log a glass of water (250ml)")

    @Parameter(title: "Amount (ml)", default: 250)
    var amount: Int

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        try await APIClient.shared.logMetric(type: "water_ml", value: Double(amount), unit: "ml")
        return .result(dialog: "Logged \(amount)ml of water. Stay hydrated!")
    }
}

// MARK: - Meal Suggestion

struct MealSuggestionIntent: AppIntent {
    static var title: LocalizedStringResource = "Meal Suggestion"
    static var description = IntentDescription("Ask your AI coach what to eat based on remaining macros")

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let resp = try await APIClient.shared.chatWithAI(
            message: "What should I eat for my next meal based on my remaining macros today?"
        )
        return .result(dialog: "\(resp.reply)")
    }
}

// MARK: - Shortcuts provider

struct HealthOSShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: LogWeightIntent(),
            phrases: [
                "Log my weight in \(.applicationName)",
                "Update my weight in \(.applicationName)",
                "I weigh \(\.$weightKg) kg in \(.applicationName)",
            ],
            shortTitle: "Log Weight",
            systemImageName: "scalemass.fill"
        )
        AppShortcut(
            intent: ReadinessIntent(),
            phrases: [
                "What's my readiness in \(.applicationName)",
                "How recovered am I in \(.applicationName)",
                "Check my readiness score in \(.applicationName)",
            ],
            shortTitle: "Readiness Score",
            systemImageName: "heart.circle.fill"
        )
        AppShortcut(
            intent: LogWaterIntent(),
            phrases: [
                "Log water in \(.applicationName)",
                "I drank water in \(.applicationName)",
            ],
            shortTitle: "Log Water",
            systemImageName: "drop.fill"
        )
        AppShortcut(
            intent: MealSuggestionIntent(),
            phrases: [
                "What should I eat in \(.applicationName)",
                "Suggest a meal in \(.applicationName)",
            ],
            shortTitle: "Meal Suggestion",
            systemImageName: "fork.knife"
        )
    }
}
