import WidgetKit
import SwiftUI

// MARK: - Shared App Group cache
// Main app writes here after every API refresh. Widget reads from here — no network calls.
private let appGroupId = "group.com.healthos.shared"

struct WidgetCache {
    static func write(readiness: Int, sleep: Int?, hr: Int?, protein: Double?, kcal: Double?, targetKcal: Double?) {
        let defaults = UserDefaults(suiteName: appGroupId)
        defaults?.set(readiness,   forKey: "w_readiness")
        defaults?.set(sleep ?? 0,  forKey: "w_sleep")
        defaults?.set(hr ?? 0,     forKey: "w_hr")
        defaults?.set(protein ?? 0, forKey: "w_protein")
        defaults?.set(kcal ?? 0,   forKey: "w_kcal")
        defaults?.set(targetKcal ?? 0, forKey: "w_target_kcal")
        defaults?.set(Date(), forKey: "w_updated_at")
    }

    static var readiness: Int    { UserDefaults(suiteName: appGroupId)?.integer(forKey: "w_readiness") ?? 0 }
    static var sleep: Int        { UserDefaults(suiteName: appGroupId)?.integer(forKey: "w_sleep") ?? 0 }
    static var hr: Int           { UserDefaults(suiteName: appGroupId)?.integer(forKey: "w_hr") ?? 0 }
    static var protein: Double   { UserDefaults(suiteName: appGroupId)?.double(forKey: "w_protein") ?? 0 }
    static var kcal: Double      { UserDefaults(suiteName: appGroupId)?.double(forKey: "w_kcal") ?? 0 }
    static var targetKcal: Double { UserDefaults(suiteName: appGroupId)?.double(forKey: "w_target_kcal") ?? 0 }
    static var updatedAt: Date?  { UserDefaults(suiteName: appGroupId)?.object(forKey: "w_updated_at") as? Date }
}

// MARK: - Widget Entry

struct HealthOSEntry: TimelineEntry {
    let date: Date
    let readiness: Int
    let sleep: Int
    let hr: Int
    let protein: Double
    let kcal: Double
    let targetKcal: Double
}

// MARK: - Provider

struct HealthOSProvider: TimelineProvider {
    func placeholder(in context: Context) -> HealthOSEntry {
        HealthOSEntry(date: Date(), readiness: 72, sleep: 7, hr: 56, protein: 120, kcal: 1400, targetKcal: 2500)
    }

    func getSnapshot(in context: Context, completion: @escaping (HealthOSEntry) -> Void) {
        completion(entryFromCache())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HealthOSEntry>) -> Void) {
        let entry = entryFromCache()
        // Refresh every 15 minutes (main app will overwrite cache on open)
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func entryFromCache() -> HealthOSEntry {
        HealthOSEntry(
            date: WidgetCache.updatedAt ?? Date(),
            readiness: WidgetCache.readiness,
            sleep: WidgetCache.sleep,
            hr: WidgetCache.hr,
            protein: WidgetCache.protein,
            kcal: WidgetCache.kcal,
            targetKcal: WidgetCache.targetKcal
        )
    }
}

// MARK: - Small Widget (Readiness)

struct ReadinessWidgetView: View {
    let entry: HealthOSEntry

    var ringColor: Color {
        switch entry.readiness {
        case 80...100: return .green
        case 65..<80:  return .orange
        case 50..<65:  return .yellow
        default:       return .red
        }
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(ringColor.opacity(0.2), lineWidth: 8)
            Circle()
                .trim(from: 0, to: CGFloat(entry.readiness) / 100)
                .stroke(ringColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text("\(entry.readiness)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                Text("Readiness").font(.system(size: 9)).foregroundStyle(.secondary)
            }
        }
        .padding(10)
        .containerBackground(.background, for: .widget)
    }
}

// MARK: - Medium Widget (Macros)

struct MacroWidgetView: View {
    let entry: HealthOSEntry

    private var kcalPct: Double { entry.targetKcal > 0 ? min(entry.kcal / entry.targetKcal, 1) : 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "heart.fill").foregroundStyle(.green)
                Text("HealthOS").font(.caption.bold())
                Spacer()
                Text("R: \(entry.readiness)").font(.caption).foregroundStyle(.secondary)
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(Int(entry.kcal)) kcal").font(.system(.headline, design: .rounded))
                    Text("of \(Int(entry.targetKcal))").font(.caption2).foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(Int(entry.protein))g").font(.system(.headline, design: .rounded))
                    Text("protein").font(.caption2).foregroundStyle(.secondary)
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.green.opacity(0.2))
                    Capsule().fill(Color.green)
                        .frame(width: geo.size.width * kcalPct)
                }
            }
            .frame(height: 6)

            HStack(spacing: 12) {
                Label("\(entry.sleep)h sleep", systemImage: "moon.fill").font(.caption2)
                Label("\(entry.hr) bpm", systemImage: "heart.fill").font(.caption2)
            }
            .foregroundStyle(.secondary)
        }
        .padding(12)
        .containerBackground(.background, for: .widget)
    }
}

// MARK: - Widget bundle

struct HealthOSReadinessWidget: Widget {
    let kind = "HealthOSReadiness"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HealthOSProvider()) { entry in
            ReadinessWidgetView(entry: entry)
        }
        .configurationDisplayName("Readiness")
        .description("Your daily readiness score at a glance.")
        .supportedFamilies([.systemSmall])
    }
}

struct HealthOSMacroWidget: Widget {
    let kind = "HealthOSMacros"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HealthOSProvider()) { entry in
            MacroWidgetView(entry: entry)
        }
        .configurationDisplayName("Macros")
        .description("Calorie and macro progress for today.")
        .supportedFamilies([.systemMedium])
    }
}

@main
struct HealthOSWidgetBundle: WidgetBundle {
    var body: some Widget {
        HealthOSReadinessWidget()
        HealthOSMacroWidget()
    }
}
