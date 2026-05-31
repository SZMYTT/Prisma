import SwiftUI

@main
struct HealthOSApp: App {
    @StateObject private var api = APIClient.shared
    @StateObject private var hkManager = HealthKitManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(api)
                .environmentObject(hkManager)
                .task {
                    await hkManager.requestAuthorization()
                    await hkManager.syncToday()
                }
        }
    }
}
