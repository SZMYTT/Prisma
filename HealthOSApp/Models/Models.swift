import Foundation

// MARK: - Dashboard

struct DashboardResponse: Codable {
    let readiness: ReadinessScore?
    let metrics: DashboardMetrics?
    let todayMeals: [MealPlanEntry]?

    enum CodingKeys: String, CodingKey {
        case readiness, metrics
        case todayMeals = "today_meals"
    }
}

// MARK: - Readiness

struct ReadinessScore: Codable, Identifiable {
    var id: String { date }
    let date: String
    let score: Int
    let sleepFactor: Int?
    let hrFactor: Int?
    let hrvFactor: Int?
    let strengthFactor: Int?

    enum CodingKeys: String, CodingKey {
        case date, score
        case sleepFactor    = "sleep_factor"
        case hrFactor       = "hr_factor"
        case hrvFactor      = "hrv_factor"
        case strengthFactor = "strength_factor"
    }

    var label: String {
        switch score {
        case 80...100: return "Excellent"
        case 65..<80:  return "Good"
        case 50..<65:  return "Moderate"
        default:       return "Low"
        }
    }
}

// MARK: - Macros

struct MacroTargets: Codable {
    let date: String
    let effective: MacroValues
    let consumed: MacroValues
    let remaining: MacroValues
    let isTrainingDay: Bool
    let fitbitBurn: Int?

    enum CodingKeys: String, CodingKey {
        case date, effective, consumed, remaining
        case isTrainingDay = "is_training_day"
        case fitbitBurn    = "fitbit_burn"
    }
}

struct MacroValues: Codable {
    let kcal: Double
    let proteinG: Double
    let carbsG: Double
    let fatG: Double

    enum CodingKeys: String, CodingKey {
        case kcal
        case proteinG = "protein_g"
        case carbsG   = "carbs_g"
        case fatG     = "fat_g"
    }
}

// MARK: - Dashboard metrics tile

struct DashboardMetrics: Codable {
    let weight: Double?
    let restingHr: Int?
    let sleepHrs: Double?
    let steps: Int?

    enum CodingKeys: String, CodingKey {
        case weight
        case restingHr = "resting_hr"
        case sleepHrs  = "sleep_hrs"
        case steps
    }
}

// MARK: - Metrics history

struct MetricEntry: Codable, Identifiable {
    var id: String { createdAt }
    let value: Double
    let unit: String
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case value, unit
        case createdAt = "created_at"
    }
}

// MARK: - Meal plan

struct MealPlanWeekResponse: Codable {
    let weekStart: String
    let entries: [MealPlanEntry]

    enum CodingKeys: String, CodingKey {
        case weekStart = "week_start"
        case entries
    }
}

struct MealPlanEntry: Codable, Identifiable {
    var id: UUID = UUID()
    let dayOfWeek: Int?
    let dayName: String?
    let mealType: String
    let recipeName: String?
    let macros: MacroValues?

    enum CodingKeys: String, CodingKey {
        case dayOfWeek  = "day_of_week"
        case dayName    = "day_name"
        case mealType   = "meal_type"
        case recipeName = "recipe_name"
        case macros
    }
}

// MARK: - Inventory

struct InventoryItem: Codable, Identifiable {
    let id: Int
    let name: String
    let portionsLeft: Double
    let storageType: String
    let preparedAt: String
    let expirationAt: String?
    let expiringSoon: Bool
    let macrosPerServing: MacroValues

    enum CodingKeys: String, CodingKey {
        case id, name
        case portionsLeft     = "portions_left"
        case storageType      = "storage_type"
        case preparedAt       = "prepared_at"
        case expirationAt     = "expiration_at"
        case expiringSoon     = "expiring_soon"
        case macrosPerServing = "macros_per_serving"
    }
}

struct ConsumeResponse: Codable {
    let mealLogId: Int
    let portionsLeft: Double
    let consumedAt: String

    enum CodingKeys: String, CodingKey {
        case mealLogId    = "meal_log_id"
        case portionsLeft = "portions_left"
        case consumedAt   = "consumed_at"
    }
}

// MARK: - AI

struct ChatResponse: Codable {
    let reply: String
}

struct AIInsight: Codable, Identifiable {
    var id: String { generatedAt }
    let type: String
    let content: String
    let generatedAt: String

    enum CodingKeys: String, CodingKey {
        case type, content
        case generatedAt = "generated_at"
    }
}

// MARK: - Workouts

struct WorkoutTemplate: Codable, Identifiable {
    let id: Int
    let name: String
    let notes: String?
    let exerciseCount: Int

    enum CodingKeys: String, CodingKey {
        case id, name, notes
        case exerciseCount = "exercise_count"
    }
}

struct Exercise: Codable, Identifiable {
    let id: Int
    let name: String
    let muscleGroup: String?
    let equipment: String?

    enum CodingKeys: String, CodingKey {
        case id, name
        case muscleGroup = "muscle_group"
        case equipment
    }
}

struct ExerciseHistoryEntry: Codable, Identifiable {
    var id: String { loggedAt }
    let setNumber: Int
    let weight: Double?
    let reps: Int?
    let rir: Int?
    let loggedAt: String

    enum CodingKeys: String, CodingKey {
        case setNumber = "set_number"
        case weight, reps, rir
        case loggedAt = "logged_at"
    }
}

struct WorkoutStartResponse: Codable {
    let logId: Int
    enum CodingKeys: String, CodingKey { case logId = "log_id" }
}

struct SetLogResponse: Codable {
    let id: Int
    let volume: Double?
}

struct EmptyResponse: Codable {}
