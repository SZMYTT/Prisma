import SwiftUI

struct MealPrepView: View {
    @EnvironmentObject var api: APIClient

    @State private var inventory: [InventoryItem] = []
    @State private var macros: MacroTargets?
    @State private var mealPlan: MealPlanWeekResponse?
    @State private var isLoading = true
    @State private var consumingId: Int?
    @State private var confirmItem: InventoryItem?

    var fridgeItems: [InventoryItem] { inventory.filter { $0.storageType == "fridge" } }
    var freezerItems: [InventoryItem] { inventory.filter { $0.storageType == "freezer" } }
    var expiringItems: [InventoryItem] { inventory.filter { $0.expiringSoon } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Macro ring
                    if let m = macros {
                        MacroRingSummary(macros: m)
                    }

                    // Expiring soon (fridge alerts)
                    if !expiringItems.isEmpty {
                        ExpiringSoonSection(items: expiringItems, onEat: { confirmItem = $0 })
                    }

                    // Freezer vault
                    if !freezerItems.isEmpty {
                        InventorySection(title: "Freezer Vault",
                                         icon: "snowflake",
                                         items: freezerItems,
                                         onEat: { confirmItem = $0 })
                    }

                    // Fridge (non-expiring)
                    let nonExpiring = fridgeItems.filter { !$0.expiringSoon }
                    if !nonExpiring.isEmpty {
                        InventorySection(title: "Fridge",
                                         icon: "thermometer.medium",
                                         items: nonExpiring,
                                         onEat: { confirmItem = $0 })
                    }

                    // Weekly meal plan grid
                    if let plan = mealPlan {
                        WeeklyMealGrid(plan: plan)
                    }
                }
                .padding()
            }
            .navigationTitle("Nutrition")
            .task { await loadAll() }
            .refreshable { await loadAll() }
            .confirmationDialog(
                confirmItem.map { "Eat from \($0.name)?" } ?? "",
                isPresented: Binding(get: { confirmItem != nil }, set: { if !$0 { confirmItem = nil } }),
                titleVisibility: .visible
            ) {
                if let item = confirmItem {
                    Button("Eat 1 Portion (\(Int(item.macrosPerServing.kcal)) kcal)") {
                        Task { await eatPortion(item: item) }
                        confirmItem = nil
                    }
                    Button("Cancel", role: .cancel) { confirmItem = nil }
                }
            } message: {
                if let item = confirmItem {
                    Text("P: \(Int(item.macrosPerServing.proteinG))g · C: \(Int(item.macrosPerServing.carbsG))g · F: \(Int(item.macrosPerServing.fatG))g")
                }
            }
        }
    }

    private func loadAll() async {
        isLoading = true
        async let inv = api.getInventory()
        async let mac = api.getMacrosToday()
        async let mp  = api.getMealPlanWeek()
        inventory = (try? await inv) ?? []
        macros    = try? await mac
        mealPlan  = try? await mp
        isLoading = false
    }

    private func eatPortion(item: InventoryItem) async {
        consumingId = item.id
        // Optimistic update
        if let idx = inventory.firstIndex(where: { $0.id == item.id }) {
            var updated = inventory[idx]
            inventory[idx] = InventoryItem(
                id: updated.id, name: updated.name,
                portionsLeft: max(0, updated.portionsLeft - 1),
                storageType: updated.storageType,
                preparedAt: updated.preparedAt, expirationAt: updated.expirationAt,
                expiringSoon: updated.expiringSoon,
                macrosPerServing: updated.macrosPerServing
            )
        }
        _ = try? await api.consumeInventoryItem(id: item.id)
        // Refresh to get accurate server state
        inventory = (try? await api.getInventory()) ?? inventory
        macros    = try? await api.getMacrosToday()
        consumingId = nil
    }
}

// MARK: - Macro Ring Summary

struct MacroRingSummary: View {
    let macros: MacroTargets

    private var proteinPct: Double {
        macros.effective.proteinG > 0
            ? min(macros.consumed.proteinG / macros.effective.proteinG, 1.0) : 0
    }

    var body: some View {
        HStack(spacing: 20) {
            ZStack {
                Circle().stroke(Color.blue.opacity(0.2), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: proteinPct)
                    .stroke(Color.blue, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 0) {
                    Text("\(Int(macros.consumed.proteinG))g")
                        .font(.system(.headline, design: .rounded, weight: .bold))
                    Text("protein").font(.caption2).foregroundStyle(.secondary)
                }
            }
            .frame(width: 90, height: 90)

            VStack(alignment: .leading, spacing: 8) {
                CalorieLine(consumed: macros.consumed.kcal, target: macros.effective.kcal)
                Text("\(Int(macros.remaining.proteinG))g protein left")
                    .font(.caption).foregroundStyle(.secondary)
                Text("\(Int(macros.remaining.carbsG))g carbs · \(Int(macros.remaining.fatG))g fat left")
                    .font(.caption2).foregroundStyle(.secondary)
                if macros.isTrainingDay {
                    Label("Training day — targets boosted", systemImage: "bolt.fill")
                        .font(.caption2).foregroundStyle(.orange)
                }
            }

            Spacer()
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

struct CalorieLine: View {
    let consumed: Double
    let target: Double

    var body: some View {
        HStack {
            Text("\(Int(consumed))")
                .font(.system(.title2, design: .rounded, weight: .bold))
            Text("/ \(Int(target)) kcal").font(.caption).foregroundStyle(.secondary)
        }
    }
}

// MARK: - Expiring Soon

struct ExpiringSoonSection: View {
    let items: [InventoryItem]
    let onEat: (InventoryItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Expiring Soon", systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(.red)
                .font(.headline)

            ForEach(items) { item in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.name).font(.subheadline)
                        if let exp = item.expirationAt {
                            Text("Expires \(exp)").font(.caption).foregroundStyle(.red)
                        }
                        Text("\(item.portionsLeft, specifier: "%.1f") portions left").font(.caption2).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("Eat") { onEat(item) }
                        .buttonStyle(.borderedProminent).tint(.red)
                }
                .padding()
                .background(.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}

// MARK: - Inventory Section

struct InventorySection: View {
    let title: String
    let icon: String
    let items: [InventoryItem]
    let onEat: (InventoryItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon).font(.headline)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(items) { item in
                    InventoryCard(item: item, onEat: { onEat(item) })
                }
            }
        }
    }
}

struct InventoryCard: View {
    let item: InventoryItem
    let onEat: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(item.name)
                .font(.subheadline.bold())
                .lineLimit(2)
            Text("\(Int(item.macrosPerServing.proteinG))g protein · \(Int(item.macrosPerServing.kcal)) kcal")
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text("\(item.portionsLeft, specifier: "%.1f") left")
                .font(.caption)
                .foregroundStyle(item.portionsLeft < 2 ? .orange : .secondary)
            Button("Eat 1 Portion", action: onEat)
                .font(.caption)
                .buttonStyle(.bordered)
                .tint(.green)
                .frame(maxWidth: .infinity)
        }
        .padding(10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Weekly Meal Grid

struct WeeklyMealGrid: View {
    let plan: MealPlanWeekResponse

    private let days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    private let mealTypes = ["breakfast", "lunch", "dinner", "snack"]

    func entry(day: Int, type: String) -> MealPlanEntry? {
        plan.entries.first { $0.dayOfWeek == day && $0.mealType == type }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("This Week").font(.headline)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 12) {
                    ForEach(Array(days.enumerated()), id: \.offset) { i, day in
                        VStack(spacing: 6) {
                            Text(day).font(.caption.bold()).frame(width: 70)
                            ForEach(mealTypes, id: \.self) { type in
                                if let e = entry(day: i, type: type) {
                                    Text(e.recipeName ?? type.capitalized)
                                        .font(.caption2)
                                        .lineLimit(2)
                                        .frame(width: 70, height: 44)
                                        .padding(4)
                                        .background(Color(.systemGray6))
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                } else {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color(.systemGray6).opacity(0.4))
                                        .frame(width: 70, height: 44)
                                }
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}
