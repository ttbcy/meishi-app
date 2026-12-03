import Foundation
import SwiftData

/// 一家吃过的餐厅。所有数据只存在本地（SwiftData），没有后端。
@Model
final class Restaurant {
    var id: UUID
    var name: String
    var cuisine: String
    var pricePerPerson: Double
    var rating: Int
    var notes: String
    var address: String
    var latitude: Double?
    var longitude: Double?
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \RestaurantPhoto.restaurant)
    var photos: [RestaurantPhoto]

    init(
        name: String,
        cuisine: String = "",
        pricePerPerson: Double = 0,
        rating: Int = 5,
        notes: String = "",
        address: String = "",
        latitude: Double? = nil,
        longitude: Double? = nil,
        createdAt: Date = Date(),
        photos: [RestaurantPhoto] = []
    ) {
        self.id = UUID()
        self.name = name
        self.cuisine = cuisine
        self.pricePerPerson = pricePerPerson
        self.rating = rating
        self.notes = notes
        self.address = address
        self.latitude = latitude
        self.longitude = longitude
        self.createdAt = createdAt
        self.photos = photos
    }

    /// 是否记录了经纬度。
    var hasLocation: Bool {
        latitude != nil && longitude != nil
    }
}

/// 一张餐厅照片。图片经压缩后以 JPEG 数据存在 SwiftData 里。
@Model
final class RestaurantPhoto {
    var id: UUID
    var imageData: Data
    var createdAt: Date
    var restaurant: Restaurant?

    init(imageData: Data, createdAt: Date = Date()) {
        self.id = UUID()
        self.imageData = imageData
        self.createdAt = createdAt
    }
}
