import SwiftUI

struct InsightsView: View {
    @EnvironmentObject var api: APIClient

    @State private var insights: [AIInsight] = []
    @State private var isLoading = true
    @State private var isGenerating = false

    private let typeIcons: [String: (String, Color)] = [
        "weekly_summary":  ("chart.bar.doc.horizontal", .blue),
        "pattern":         ("waveform.path.ecg", .purple),
        "recommendation":  ("lightbulb.fill", .yellow),
        "chat":            ("bubble.left.fill", .gray),
    ]

    var body: some View {
        NavigationStack {
            List {
                if insights.isEmpty && !isLoading {
                    ContentUnavailableView(
                        "No Insights Yet",
                        systemImage: "chart.line.uptrend.xyaxis",
                        description: Text("Generate a weekly summary to get started.")
                    )
                }

                ForEach(insights) { insight in
                    InsightRow(insight: insight, iconInfo: typeIcons[insight.type] ?? ("info.circle", .secondary))
                }
            }
            .navigationTitle("Insights")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        Task { await generateSummary() }
                    } label: {
                        if isGenerating {
                            ProgressView().scaleEffect(0.8)
                        } else {
                            Label("Generate", systemImage: "sparkles")
                        }
                    }
                    .disabled(isGenerating)
                }
            }
            .task { await loadInsights() }
            .refreshable { await loadInsights() }
        }
    }

    private func loadInsights() async {
        isLoading = true
        insights = (try? await api.getLatestInsights(limit: 10)) ?? []
        isLoading = false
    }

    private func generateSummary() async {
        isGenerating = true
        // Hit the web endpoint that generates and stores a summary
        // Then refresh to show it
        await loadInsights()
        isGenerating = false
    }
}

struct InsightRow: View {
    let insight: AIInsight
    let iconInfo: (String, Color)

    @State private var expanded = false

    var formattedDate: String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: insight.generatedAt) {
            return date.formatted(.relative(presentation: .named))
        }
        return insight.generatedAt.prefix(10).description
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: iconInfo.0)
                    .foregroundStyle(iconInfo.1)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(insight.type.replacingOccurrences(of: "_", with: " ").capitalized)
                        .font(.headline)
                    Text(formattedDate).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: expanded ? "chevron.up" : "chevron.down")
                    .foregroundStyle(.secondary).font(.caption)
            }
            .contentShape(Rectangle())
            .onTapGesture { withAnimation(.spring()) { expanded.toggle() } }

            if expanded {
                Text(insight.content)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .padding(.leading, 36)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.vertical, 4)
    }
}
