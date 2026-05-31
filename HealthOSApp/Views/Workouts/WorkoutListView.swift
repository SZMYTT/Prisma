import SwiftUI

struct WorkoutListView: View {
    @EnvironmentObject var api: APIClient
    @State private var templates: [WorkoutTemplate] = []
    @State private var activeLogId: Int?
    @State private var showingActive = false
    @State private var selectedTemplate: WorkoutTemplate?

    var body: some View {
        NavigationStack {
            List {
                Section("Start a Workout") {
                    Button {
                        selectedTemplate = nil
                        Task { await startQuickWorkout() }
                    } label: {
                        Label("Quick Workout", systemImage: "plus.circle.fill")
                    }
                }

                Section("Templates") {
                    ForEach(templates) { template in
                        Button {
                            selectedTemplate = template
                            Task { await startFromTemplate(template) }
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(template.name).font(.headline)
                                Text("\(template.exerciseCount) exercises")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Workouts")
            .task { await loadTemplates() }
            .fullScreenCover(isPresented: $showingActive) {
                if let logId = activeLogId {
                    ActiveWorkoutView(logId: logId, template: selectedTemplate,
                                      onFinish: { showingActive = false })
                }
            }
        }
    }

    private func loadTemplates() async {
        templates = (try? await api.getTemplates()) ?? []
    }

    private func startQuickWorkout() async {
        guard let resp = try? await api.startWorkout(name: "Quick Workout") else { return }
        activeLogId = resp.logId
        showingActive = true
    }

    private func startFromTemplate(_ t: WorkoutTemplate) async {
        guard let resp = try? await api.startWorkout(templateId: t.id, name: t.name) else { return }
        activeLogId = resp.logId
        showingActive = true
    }
}
