import SwiftUI

/// App 首页就是餐厅列表。
struct ContentView: View {
    var body: some View {
        RestaurantListView()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Restaurant.self, RestaurantPhoto.self], inMemory: true)
}
