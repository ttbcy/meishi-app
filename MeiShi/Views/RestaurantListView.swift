import CoreLocation
import SwiftData
import SwiftUI

/// 餐厅列表：按最新添加排序，可按店名搜索，左滑删除。
struct RestaurantListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Restaurant.createdAt, order: .reverse) private var restaurants: [Restaurant]

    @State private var searchText = ""
    @State private var showAddForm = false
    @State private var restaurantToDelete: Restaurant?
    @StateObject private var locationManager = LocationManager()

    private var filteredRestaurants: [Restaurant] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return restaurants }
        return restaurants.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if filteredRestaurants.isEmpty {
                    ContentUnavailableView {
                        Label(restaurants.isEmpty ? "还没有记录" : "没有找到匹配的店", systemImage: "fork.knife")
                    } description: {
                        Text(restaurants.isEmpty ? "点右上角 + ，把吃过的好店记下来。" : "换个关键词再试试。")
                    }
                } else {
                    List(filteredRestaurants) { restaurant in
                        NavigationLink(destination: RestaurantDetailView(restaurant: restaurant)) {
                            RestaurantRow(restaurant: restaurant, userLocation: locationManager.currentLocation)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                restaurantToDelete = restaurant
                            } label: {
                                Label("删除", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .navigationTitle("我的美食")
            .searchable(text: $searchText, prompt: "搜索店名")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddForm = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddForm) {
                RestaurantFormView()
            }
            .alert("确定删除这家店吗？", isPresented: Binding(
                get: { restaurantToDelete != nil },
                set: { if !$0 { restaurantToDelete = nil } }
            )) {
                Button("删除", role: .destructive) {
                    if let restaurant = restaurantToDelete {
                        modelContext.delete(restaurant)
                        try? modelContext.save()
                    }
                    restaurantToDelete = nil
                }
                Button("取消", role: .cancel) {
                    restaurantToDelete = nil
                }
            } message: {
                Text("删除后照片和评分都会一起删掉。")
            }
            .onAppear {
                // 列表需要当前位置时才请求，用于算距离。
                if locationManager.authorizationStatus == .authorizedWhenInUse
                    || locationManager.authorizationStatus == .authorizedAlways {
                    locationManager.requestCurrentLocation()
                }
            }
        }
    }
}

/// 列表里的一行：缩略图、店名、星级、菜系 / 笔记摘要、距离。
private struct RestaurantRow: View {
    var restaurant: Restaurant
    var userLocation: CLLocationCoordinate2D?

    var body: some View {
        HStack(spacing: 12) {
            if let firstPhoto = restaurant.photos.sorted(by: { $0.createdAt < $1.createdAt }).first,
               let image = PhotoStore.image(from: firstPhoto.imageData) {
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                Image(systemName: "fork.knife.circle.fill")
                    .resizable()
                    .frame(width: 64, height: 64)
                    .foregroundStyle(.orange.opacity(0.7))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(restaurant.name)
                    .font(.headline)
                    .lineLimit(1)
                StarRatingView(staticRating: restaurant.rating)
                HStack(spacing: 6) {
                    if !restaurant.cuisine.isEmpty {
                        Text(restaurant.cuisine)
                    }
                    if restaurant.pricePerPerson > 0 {
                        Text("人均 ¥\(String(format: "%g", restaurant.pricePerPerson))")
                    }
                    if let distanceText = distanceText {
                        Text(distanceText)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                if !restaurant.notes.isEmpty {
                    Text(restaurant.notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var distanceText: String? {
        guard let userLocation,
              let latitude = restaurant.latitude,
              let longitude = restaurant.longitude else { return nil }
        let from = CLLocation(latitude: userLocation.latitude, longitude: userLocation.longitude)
        let to = CLLocation(latitude: latitude, longitude: longitude)
        let meters = from.distance(from: to)
        if meters < 1000 {
            return "约 \(Int(meters)) 米"
        }
        return "约 \(String(format: "%.1f", meters / 1000)) 公里"
    }
}
