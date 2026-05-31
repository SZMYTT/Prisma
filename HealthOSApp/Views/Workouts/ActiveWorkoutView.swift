import SwiftUI

struct ActiveWorkoutView: View {
    @EnvironmentObject var api: APIClient
    @EnvironmentObject var hk: HealthKitManager

    let logId: Int
    let template: WorkoutTemplate?
    let onFinish: () -> Void

    @State private var exercises: [Exercise] = []
    @State private var currentExerciseIndex = 0
    @State private var sets: [LoggedSet] = []
    @State private var weight: String = ""
    @State private var reps: Int = 8
    @State private var rir: Int = 2
    @State private var restSeconds = 0
    @State private var restTimer: Timer?
    @State private var ghostSets: [ExerciseHistoryEntry] = []
    @State private var startDate = Date()
    @State private var isFinishing = false

    private var currentExercise: Exercise? { exercises[safe: currentExerciseIndex] }
    private var setNumber: Int { sets.filter { $0.exerciseId == currentExercise?.id }.count + 1 }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Exercise navigation header
                if !exercises.isEmpty {
                    ExerciseNavigator(exercises: exercises,
                                      currentIndex: $currentExerciseIndex,
                                      onSelect: { loadGhostSets(for: exercises[$0]) })
                }

                ScrollView {
                    VStack(spacing: 16) {
                        // Ghost values from history
                        if !ghostSets.isEmpty {
                            GhostValuesCard(sets: ghostSets)
                        }

                        // Input card
                        if let exercise = currentExercise {
                            SetInputCard(
                                exerciseName: exercise.name,
                                setNumber: setNumber,
                                weight: $weight,
                                reps: $reps,
                                rir: $rir,
                                onLog: { logCurrentSet() }
                            )
                        }

                        // Rest timer
                        if restSeconds > 0 {
                            RestTimerCard(seconds: restSeconds, onSkip: { stopRestTimer() })
                        }

                        // Logged sets this session
                        if !sets.isEmpty {
                            LoggedSetsCard(sets: sets, exercises: exercises)
                        }
                    }
                    .padding()
                }

                // Finish button
                Button {
                    Task { await finishWorkout() }
                } label: {
                    Label(isFinishing ? "Finishing..." : "Finish Workout",
                          systemImage: "checkmark.circle.fill")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.green)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .padding()
                }
                .disabled(isFinishing)
            }
            .navigationTitle(template?.name ?? "Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onFinish() }
                }
            }
            .task { await loadExercises() }
        }
    }

    // MARK: - Actions

    private func loadExercises() async {
        exercises = (try? await api.getExercises()) ?? []
        if let first = exercises.first { loadGhostSets(for: first) }
    }

    private func loadGhostSets(for exercise: Exercise) {
        Task {
            ghostSets = (try? await api.getExerciseHistory(exerciseId: exercise.id, limit: 5)) ?? []
        }
    }

    private func logCurrentSet() {
        guard let exercise = currentExercise else { return }
        let w = Double(weight)
        Task {
            let resp = try? await api.logSet(logId: logId, exerciseId: exercise.id,
                                              setNumber: setNumber, weight: w, reps: reps, rir: rir)
            if resp != nil {
                let logged = LoggedSet(exerciseId: exercise.id, exerciseName: exercise.name,
                                       setNumber: setNumber, weight: w, reps: reps, rir: rir)
                sets.append(logged)
                startRestTimer(seconds: rir <= 1 ? 180 : 90)
            }
        }
    }

    private func startRestTimer(seconds: Int) {
        restSeconds = seconds
        restTimer?.invalidate()
        restTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if restSeconds > 0 { restSeconds -= 1 } else { stopRestTimer() }
        }
    }

    private func stopRestTimer() {
        restTimer?.invalidate()
        restTimer = nil
        restSeconds = 0
    }

    private func finishWorkout() async {
        isFinishing = true
        stopRestTimer()
        try? await api.finishWorkout(logId: logId)
        let totalKcal = Double(sets.count) * 5  // rough estimate
        await hk.writeWorkout(start: startDate, end: Date(), kcal: totalKcal)
        isFinishing = false
        onFinish()
    }
}

// MARK: - Sub-components

struct ExerciseNavigator: View {
    let exercises: [Exercise]
    @Binding var currentIndex: Int
    let onSelect: (Int) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(exercises.enumerated()), id: \.element.id) { i, ex in
                    Button {
                        currentIndex = i
                        onSelect(i)
                    } label: {
                        Text(ex.name)
                            .font(.caption)
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(i == currentIndex ? Color.green : Color(.systemGray5))
                            .foregroundStyle(i == currentIndex ? .white : .primary)
                            .clipShape(Capsule())
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
    }
}

struct SetInputCard: View {
    let exerciseName: String
    let setNumber: Int
    @Binding var weight: String
    @Binding var reps: Int
    @Binding var rir: Int
    let onLog: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Text("Set \(setNumber)").font(.headline)

            HStack(spacing: 20) {
                VStack {
                    TextField("kg", text: $weight)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.center)
                        .font(.title2.bold())
                        .frame(width: 80)
                        .padding(8)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    Text("Weight (kg)").font(.caption2).foregroundStyle(.secondary)
                }

                VStack {
                    Stepper("\(reps)", value: $reps, in: 1...50)
                        .labelsHidden()
                    Text("Reps").font(.caption2).foregroundStyle(.secondary)
                }

                VStack {
                    Picker("RIR", selection: $rir) {
                        ForEach(0...4, id: \.self) { Text("\($0)").tag($0) }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 60, height: 60)
                    .clipped()
                    Text("RIR").font(.caption2).foregroundStyle(.secondary)
                }
            }

            Button("Log Set") { onLog() }
                .buttonStyle(.borderedProminent)
                .tint(.green)
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

struct GhostValuesCard: View {
    let sets: [ExerciseHistoryEntry]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Last session").font(.caption).foregroundStyle(.secondary)
            ForEach(sets.prefix(3)) { s in
                HStack {
                    Text("Set \(s.setNumber)")
                    Spacer()
                    Text(s.weight.map { "\($0)kg" } ?? "BW")
                    Text("× \(s.reps ?? 0)")
                    Text("RIR \(s.rir ?? 0)").foregroundStyle(.secondary)
                }
                .font(.caption)
            }
        }
        .padding()
        .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 12))
    }
}

struct RestTimerCard: View {
    let seconds: Int
    let onSkip: () -> Void

    var body: some View {
        HStack {
            Image(systemName: "timer").foregroundStyle(.orange)
            Text("Rest: \(seconds / 60):\(String(format: "%02d", seconds % 60))")
                .font(.headline.monospacedDigit())
            Spacer()
            Button("Skip", action: onSkip).font(.caption)
        }
        .padding()
        .background(.orange.opacity(0.15), in: RoundedRectangle(cornerRadius: 12))
    }
}

struct LoggedSetsCard: View {
    let sets: [LoggedSet]
    let exercises: [Exercise]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("This session").font(.caption).foregroundStyle(.secondary)
            ForEach(sets.indices, id: \.self) { i in
                let s = sets[i]
                HStack {
                    Text(s.exerciseName).lineLimit(1)
                    Spacer()
                    if let w = s.weight { Text("\(w, specifier: "%.1f")kg") }
                    Text("× \(s.reps)")
                }
                .font(.caption)
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Local models

struct LoggedSet: Identifiable {
    let id = UUID()
    let exerciseId: Int
    let exerciseName: String
    let setNumber: Int
    let weight: Double?
    let reps: Int
    let rir: Int
}

// MARK: - Safe array subscript

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
