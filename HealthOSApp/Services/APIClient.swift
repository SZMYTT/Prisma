import Foundation

// MARK: - Configuration
// Update BASE_URL if your Mac's Tailscale IP changes.
// API_KEY must match the API_KEY value set in healthOS/.env on the server.
private let BASE_URL = "http://100.76.139.41:4002"
private let API_KEY  = "REPLACE_WITH_KEY_FROM_SERVER_ENV"

// MARK: - Errors

enum APIError: Error, LocalizedError {
    case invalidURL
    case networkError(Error)
    case httpError(Int, String)
    case decodingError(Error)
    case notConnectedToTailscale

    var errorDescription: String? {
        switch self {
        case .invalidURL:                  return "Invalid URL"
        case .networkError(let e):         return "Network error: \(e.localizedDescription)"
        case .httpError(let code, let m):  return "HTTP \(code): \(m)"
        case .decodingError(let e):        return "Decode error: \(e.localizedDescription)"
        case .notConnectedToTailscale:     return "Not connected to Tailscale VPN"
        }
    }
}

// MARK: - APIClient

@MainActor
class APIClient: ObservableObject {
    static let shared = APIClient()

    private let session: URLSession
    private let decoder: JSONDecoder

    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest  = 15
        config.timeoutIntervalForResource = 30
        session = URLSession(configuration: config)

        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
    }

    // MARK: - Core request

    func request<T: Decodable>(
        _ path: String,
        method: String = "GET",
        body: [String: Any]? = nil
    ) async throws -> T {
        guard let url = URL(string: BASE_URL + path) else { throw APIError.invalidURL }

        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("Bearer \(API_KEY)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let body {
            req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        }

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: req)
        } catch {
            let urlErr = error as? URLError
            if urlErr?.code == .notConnectedToInternet || urlErr?.code == .cannotConnectToHost {
                throw APIError.notConnectedToTailscale
            }
            throw APIError.networkError(error)
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.networkError(URLError(.badServerResponse))
        }
        guard (200..<300).contains(http.statusCode) else {
            let msg = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw APIError.httpError(http.statusCode, msg)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    // MARK: - Convenience wrappers

    func getDashboardToday() async throws -> DashboardResponse {
        try await request("/api/v1/dashboard/today")
    }

    func getReadinessToday() async throws -> ReadinessScore {
        try await request("/api/v1/readiness/today")
    }

    func getMacrosToday() async throws -> MacroTargets {
        try await request("/api/v1/macros/today")
    }

    func getInventory() async throws -> [InventoryItem] {
        try await request("/api/v1/inventory")
    }

    func consumeInventoryItem(id: Int, servings: Double = 1.0, mealType: String = "meal") async throws -> ConsumeResponse {
        try await request("/api/v1/inventory/\(id)/consume", method: "POST",
                          body: ["servings": servings, "meal_type": mealType])
    }

    func logMetric(type: String, value: Double, unit: String) async throws {
        let _: EmptyResponse = try await request("/api/v1/metrics", method: "POST",
            body: ["metric_type": type, "value": value, "unit": unit])
    }

    func getMetrics(type: String, days: Int = 30) async throws -> [MetricEntry] {
        try await request("/api/v1/metrics?type=\(type)&days=\(days)")
    }

    func getMealPlanWeek() async throws -> MealPlanWeekResponse {
        try await request("/api/v1/meal-plan/week")
    }

    func chatWithAI(message: String) async throws -> ChatResponse {
        try await request("/api/v1/ai/chat", method: "POST", body: ["message": message])
    }

    func getLatestInsights(limit: Int = 5) async throws -> [AIInsight] {
        try await request("/api/v1/insights/latest?limit=\(limit)")
    }

    func getTemplates() async throws -> [WorkoutTemplate] {
        try await request("/api/v1/templates")
    }

    func getExercises() async throws -> [Exercise] {
        try await request("/api/v1/exercises")
    }

    func getExerciseHistory(exerciseId: Int, limit: Int = 5) async throws -> [ExerciseHistoryEntry] {
        try await request("/api/v1/exercises/\(exerciseId)/history?limit=\(limit)")
    }

    func startWorkout(templateId: Int? = nil, name: String? = nil) async throws -> WorkoutStartResponse {
        var body: [String: Any] = [:]
        if let templateId { body["template_id"] = templateId }
        if let name { body["name"] = name }
        return try await request("/api/v1/workouts/start", method: "POST", body: body)
    }

    func logSet(logId: Int, exerciseId: Int, setNumber: Int, weight: Double?, reps: Int?, rir: Int?) async throws -> SetLogResponse {
        var body: [String: Any] = ["exercise_id": exerciseId, "set_number": setNumber]
        if let weight { body["weight"] = weight }
        if let reps   { body["reps"]   = reps   }
        if let rir    { body["rir"]     = rir    }
        return try await request("/api/v1/workouts/\(logId)/sets", method: "POST", body: body)
    }

    func finishWorkout(logId: Int) async throws {
        let _: EmptyResponse = try await request("/api/v1/workouts/\(logId)/finish", method: "PUT")
    }
}
