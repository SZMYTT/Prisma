import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var api: APIClient

    @State private var readiness: ReadinessScore?
    @State private var macros: MacroTargets?
    @State private var dashboard: DashboardResponse?
    @State private var isLoading = true
    @State private var error: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let err = error {
                        OfflineBanner(message: err)
                    }

                    // Readiness hero
                    if let r = readiness {
                        ReadinessRingCard(readiness: r)
                    } else if isLoading {
                        ReadinessRingCard(readiness: .placeholder)
                            .redacted(reason: .placeholder)
                    }

                    // Vitals row
                    if let m = dashboard?.metrics {
                        VitalsTileRow(metrics: m)
                    } else if isLoading {
                        VitalsTileRow(metrics: .placeholder)
                            .redacted(reason: .placeholder)
                    }

                    // Macro progress
                    if let mac = macros {
                        MacroProgressSection(macros: mac)
                    } else if isLoading {
                        MacroProgressSection(macros: .placeholder)
                            .redacted(reason: .placeholder)
                    }

                    // Today's meals
                    if let meals = dashboard?.todayMeals, !meals.isEmpty {
                        TodayMealsPreview(meals: meals)
                    }
                }
                .padding()
            }
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.large)
            .refreshable { await loadAll() }
            .task { await loadAll() }
        }
    }

    private func loadAll() async {
        isLoading = true
        error = nil
        async let r = api.getReadinessToday()
        async let m = api.getMacrosToday()
        async let d = api.getDashboardToday()
        do {
            let (rs, ms, ds) = try await (r, m, d)
            readiness = rs
            macros    = ms
            dashboard = ds
            // Keep widget cache current
            WidgetCache.write(
                readiness: rs.score,
                sleep:    ds.metrics?.sleepHrs.map { Int($0) },
                hr:       ds.metrics?.restingHr,
                protein:  ms.consumed.proteinG,
                kcal:     ms.consumed.kcal,
                targetKcal: ms.effective.kcal
            )
        } catch APIError.notConnectedToTailscale {
            error = "Connect to Tailscale to sync data"
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
}

// MARK: - Readiness Ring Card

struct ReadinessRingCard: View {
    let readiness: ReadinessScore

    var ringColor: Color {
        switch readiness.score {
        case 80...100: return .green
        case 65..<80:  return Color.orange
        case 50..<65:  return .yellow
        default:       return .red
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(ringColor.opacity(0.2), lineWidth: 14)
                Circle()
                    .trim(from: 0, to: CGFloat(readiness.score) / 100)
                    .stroke(ringColor, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(duration: 0.8), value: readiness.score)

                VStack(spacing: 2) {
                    Text("\(readiness.score)")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                    Text(readiness.label)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 140, height: 140)

            // Factor bars
            VStack(spacing: 8) {
                FactorBar(label: "Sleep",    value: readiness.sleepFactor ?? 0,    color: .blue)
                FactorBar(label: "Resting HR", value: readiness.hrFactor ?? 0,   color: .red)
                FactorBar(label: "HRV",      value: readiness.hrvFactor ?? 0,     color: .purple)
                FactorBar(label: "Recovery", value: readiness.strengthFactor ?? 0, color: .orange)
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}

struct FactorBar: View {
    let label: String
    let value: Int
    let color: Color

    var body: some View {
        HStack {
            Text(label)
                .font(.caption)
                .frame(width: 80, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(color.opacity(0.2))
                    Capsule()
                        .fill(color)
                        .frame(width: geo.size.width * CGFloat(value) / 100)
                }
            }
            .frame(height: 8)
            Text("\(value)")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .frame(width: 28, alignment: .trailing)
        }
    }
}

// MARK: - Vitals Row

struct VitalsTileRow: View {
    let metrics: DashboardMetrics

    var body: some View {
        HStack(spacing: 12) {
            VitalTile(icon: "moon.fill",     color: .indigo,
                      label: "Sleep",
                      value: metrics.sleepHrs.map { String(format: "%.1fh", $0) } ?? "--")
            VitalTile(icon: "heart.fill",    color: .red,
                      label: "Resting HR",
                      value: metrics.restingHr.map { "\($0) bpm" } ?? "--")
            VitalTile(icon: "figure.walk",   color: .green,
                      label: "Steps",
                      value: metrics.steps.map { "\($0)" } ?? "--")
        }
    }
}

struct VitalTile: View {
    let icon: String
    let color: Color
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon).foregroundStyle(color).font(.title3)
            Text(value).font(.system(.body, design: .rounded, weight: .semibold))
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Macro Progress

struct MacroProgressSection: View {
    let macros: MacroTargets

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Macros")
                    .font(.headline)
                if macros.isTrainingDay {
                    Label("Training day", systemImage: "bolt.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }

            MacroBar(label: "Protein",   color: .blue,   consumed: macros.consumed.proteinG, target: macros.effective.proteinG, unit: "g")
            MacroBar(label: "Carbs",     color: .orange, consumed: macros.consumed.carbsG,   target: macros.effective.carbsG,   unit: "g")
            MacroBar(label: "Fat",       color: .yellow, consumed: macros.consumed.fatG,     target: macros.effective.fatG,     unit: "g")
            MacroBar(label: "Calories",  color: .red,    consumed: macros.consumed.kcal,     target: macros.effective.kcal,     unit: "kcal")
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

struct MacroBar: View {
    let label: String
    let color: Color
    let consumed: Double
    let target: Double
    let unit: String

    private var progress: Double { target > 0 ? min(consumed / target, 1.0) : 0 }
    private var remaining: Double { max(target - consumed, 0) }

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Text(label).font(.caption).foregroundStyle(.secondary)
                Spacer()
                Text("\(Int(consumed)) / \(Int(target))\(unit)").font(.caption2).foregroundStyle(.secondary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(color.opacity(0.2))
                    Capsule()
                        .fill(color)
                        .frame(width: geo.size.width * progress)
                        .animation(.spring(duration: 0.6), value: progress)
                }
            }
            .frame(height: 8)
        }
    }
}

// MARK: - Today's Meals Preview

struct TodayMealsPreview: View {
    let meals: [MealPlanEntry]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Today's Meals").font(.headline)
            ForEach(meals) { meal in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(meal.mealType.capitalized).font(.caption).foregroundStyle(.secondary)
                        Text(meal.recipeName ?? "Planned").font(.subheadline)
                    }
                    Spacer()
                    if let m = meal.macros {
                        Text("\(Int(m.kcal)) kcal").font(.caption).foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
                if meal.id != meals.last?.id { Divider() }
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Offline banner

struct OfflineBanner: View {
    let message: String

    var body: some View {
        HStack {
            Image(systemName: "wifi.slash")
            Text(message).font(.caption)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.red.opacity(0.8), in: RoundedRectangle(cornerRadius: 10))
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Placeholders for redacted loading state

extension ReadinessScore {
    static var placeholder: ReadinessScore {
        ReadinessScore(date: "2026-01-01", score: 75,
                       sleepFactor: 80, hrFactor: 70, hrvFactor: 65, strengthFactor: 85)
    }
}

extension DashboardMetrics {
    static var placeholder: DashboardMetrics {
        DashboardMetrics(weight: 78.5, restingHr: 54, sleepHrs: 7.5, steps: 8200)
    }
}

extension MacroTargets {
    static var placeholder: MacroTargets {
        let v = MacroValues(kcal: 2000, proteinG: 120, carbsG: 200, fatG: 60)
        return MacroTargets(date: "", effective: v, consumed: v, remaining: v,
                            isTrainingDay: false, fitbitBurn: nil)
    }
}
