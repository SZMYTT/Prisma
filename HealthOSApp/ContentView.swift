import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("Today", systemImage: "heart.fill") }

            MealPrepView()
                .tabItem { Label("Nutrition", systemImage: "fork.knife") }

            WorkoutListView()
                .tabItem { Label("Workouts", systemImage: "dumbbell.fill") }

            InsightsView()
                .tabItem { Label("Insights", systemImage: "chart.line.uptrend.xyaxis") }

            ChatView()
                .tabItem { Label("Coach", systemImage: "bubble.left.and.bubble.right.fill") }
        }
        .tint(.green)
    }
}
