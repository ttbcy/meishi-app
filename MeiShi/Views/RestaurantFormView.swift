import CoreLocation
import PhotosUI
import SwiftData
import SwiftUI

/// 新增 / 编辑餐厅。店名必填，其他都可以先空着以后补。
struct RestaurantFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    /// 传 nil 表示新增，传已有对象表示编辑。
    var restaurant: Restaurant?

    @State private var name = ""
    @State private var cuisine = ""
    @State private var priceText = ""
    @State private var rating = 5
    @State private var notes = ""
    @State private var address = ""
    @State private var coordinate: CLLocationCoordinate2D?
    @State private var existingPhotos: [RestaurantPhoto] = []
    @State private var newPhotoItems: [PhotosPickerItem] = []
    @State private var newPhotoData: [Data] = []
    @State private var showPhotoPicker = false
    @State private var showLocationPicker = false
    @State private var showNameAlert = false

    private let cuisines = ["", "中餐", "川菜", "湘菜", "粤菜", "豫菜", "火锅", "烧烤", "日料", "韩餐", "西餐", "小吃", "甜品", "其他"]

    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TextField("店名（必填）", text: $name)
                    Picker("菜系", selection: $cuisine) {
                        ForEach(cuisines, id: \.self) { item in
                            Text(item.isEmpty ? "未选择" : item).tag(item)
                        }
                    }
                    HStack {
                        Text("人均")
                        TextField("0", text: $priceText)
                            .keyboardType(.decimalPad)
                        Text("元")
                    }
                }

                Section("评分") {
                    HStack {
                        Text("我的评分")
                        Spacer()
                        StarRatingView(rating: $rating)
                    }
                }

                Section("照片") {
                    PhotosPicker(selection: $newPhotoItems, maxSelectionCount: 9, matching: .images) {
                        Label("从相册选择照片", systemImage: "photo.on.rectangle")
                    }
                    .onChange(of: newPhotoItems) { _, items in
                        Task {
                            for item in items {
                                if let data = await PhotoStore.jpegData(for: item) {
                                    newPhotoData.append(data)
                                }
                            }
                            newPhotoItems = []
                        }
                    }

                    if !existingPhotos.isEmpty || !newPhotoData.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(existingPhotos) { photo in
                                    photoThumbnail(data: photo.imageData) {
                                        existingPhotos.removeAll { $0.id == photo.id }
                                        modelContext.delete(photo)
                                    }
                                }
                                ForEach(newPhotoData.indices, id: \.self) { index in
                                    photoThumbnail(data: newPhotoData[index]) {
                                        newPhotoData.remove(at: index)
                                    }
                                }
                            }
                        }
                    }
                }

                Section("位置") {
                    Button {
                        showLocationPicker = true
                    } label: {
                        Label(
                            coordinate == nil ? "在地图上选位置" : "已选位置，点击修改",
                            systemImage: "mappin.and.ellipse"
                        )
                    }
                    TextField("地址（可选）", text: $address)
                }

                Section("笔记") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 100)
                }
            }
            .navigationTitle(restaurant == nil ? "添加餐厅" : "编辑餐厅")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                }
            }
            .sheet(isPresented: $showLocationPicker) {
                NavigationStack {
                    LocationPickerView(coordinate: $coordinate, address: $address)
                        .padding()
                        .navigationTitle("选择位置")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button("完成") { showLocationPicker = false }
                            }
                        }
                }
            }
            .alert("店名不能为空", isPresented: $showNameAlert) {
                Button("知道了", role: .cancel) {}
            }
            .onAppear(perform: loadExisting)
        }
    }

    private func photoThumbnail(data: Data, onDelete: @escaping () -> Void) -> some View {
        ZStack(alignment: .topTrailing) {
            if let image = PhotoStore.image(from: data) {
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.white, .black.opacity(0.6))
            }
            .offset(x: 4, y: -4)
        }
    }

    private func loadExisting() {
        guard let restaurant else { return }
        name = restaurant.name
        cuisine = restaurant.cuisine
        priceText = restaurant.pricePerPerson > 0 ? String(format: "%g", restaurant.pricePerPerson) : ""
        rating = restaurant.rating
        notes = restaurant.notes
        address = restaurant.address
        if let latitude = restaurant.latitude, let longitude = restaurant.longitude {
            coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        }
        existingPhotos = restaurant.photos
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            showNameAlert = true
            return
        }
        let price = Double(priceText) ?? 0
        let latitude = coordinate?.latitude
        let longitude = coordinate?.longitude

        if let restaurant {
            restaurant.name = trimmedName
            restaurant.cuisine = cuisine
            restaurant.pricePerPerson = price
            restaurant.rating = rating
            restaurant.notes = notes
            restaurant.address = address
            restaurant.latitude = latitude
            restaurant.longitude = longitude
            restaurant.photos = existingPhotos
            for data in newPhotoData {
                restaurant.photos.append(RestaurantPhoto(imageData: data))
            }
        } else {
            let photos = newPhotoData.map { RestaurantPhoto(imageData: $0) }
            let newRestaurant = Restaurant(
                name: trimmedName,
                cuisine: cuisine,
                pricePerPerson: price,
                rating: rating,
                notes: notes,
                address: address,
                latitude: latitude,
                longitude: longitude,
                photos: photos
            )
            modelContext.insert(newRestaurant)
        }
        try? modelContext.save()
        dismiss()
    }
}
