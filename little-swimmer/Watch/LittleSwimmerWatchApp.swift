import SwiftUI

@main
struct LittleSwimmerWatchApp: App {
    @StateObject private var store = Store()

    var body: some Scene {
        WindowGroup {
            WatchHomeView().environmentObject(store)
        }
    }
}
