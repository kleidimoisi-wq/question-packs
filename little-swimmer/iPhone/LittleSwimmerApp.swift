import SwiftUI

@main
struct LittleSwimmerApp: App {
    @StateObject private var store = Store()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(store)
                .tint(.pool)
        }
    }
}
