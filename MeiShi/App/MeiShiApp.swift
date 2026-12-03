import SwiftData
import SwiftUI

@main
struct MeiShiApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Restaurant.self, RestaurantPhoto.self])
    }
}
