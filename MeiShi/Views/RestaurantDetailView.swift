import CoreLocation
import MapKit
import SwiftData
import SwiftUI
import UIKit

/// 餐厅详情：照片画廊、评分、笔记、地图、导航和分享。
struct RestaurantDetailView: View {
@Environment(\.modelContext) private var modelContext

var restaurant: Restaurant

@State private var showEditForm = false
@State private var showShareSheet = false
@State private var showDeleteConfirm = false
@Environment(\.dismiss) private var dismiss

private var sortedPhotos: [RestaurantPhoto] {
restaurant.photos.sorted(by: { $0.createdAt < $1.createdAt})
}

var body: some View {
ScrollView {
VStack(alignment:.leading, spacing: 16) {
if !sortedPhotos.isEmpty {
TabView {
ForEach(sortedPhotos) { photo in
if let image = PhotoStore.image(from: photo.imageData) {
image
.resizable()
.scaledToFill()
}
}
}
.tabViewStyle(.page)
.frame(height: 280)
.clipShape(RoundedRectangle(cornerRadius: 12))
}

VStack(alignment:.leading, spacing: 8) {
Text(restaurant.name)
.font(.title2)
.fontWeight(.bold)
StarRatingView(staticRating: restaurant.rating, starSize: 22)
HStack(spacing: 12) {
if !restaurant.cuisine.isEmpty {
Label(restaurant.cuisine, systemImage: "fork.knife")
}
if restaurant.pricePerPerson > 0 {
Label("人均 ¥\(String(format: "%g", restaurant.pricePerPerson))", systemImage: "yensign.circle")
}
}
.font(.subheadline)
.foregroundStyle(.secondary)
}

if !restaurant.notes.isEmpty {
VStack(alignment:.leading, spacing: 6) {
Text("笔记")
.font(.headline)
Text(restaurant.notes)
}
}

if restaurant.hasLocation, let latitude = restaurant.latitude, let longitude = restaurant.longitude {
VStack(alignment:.leading, spacing: 8) {
Text("位置")
.font(.headline)
if !restaurant.address.isEmpty {
Text(restaurant.address)
.font(.subheadline)
.foregroundStyle(.secondary)
}
let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
Map(initialPosition:.region(
MKCoordinateRegion(center: coordinate, span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01))
)) {
Marker(restaurant.name, coordinate: coordinate)
}
.frame(height: 220)
.clipShape(RoundedRectangle(cornerRadius: 12))
Button {
openInAppleMaps(coordinate: coordinate)
} label: {
Label("在苹果地图中导航", systemImage: "map")
.frame(maxWidth:.infinity)
}
.buttonStyle(.bordered)
}
} else if !restaurant.address.isEmpty {
VStack(alignment:.leading, spacing: 6) {
Text("地址")
.font(.headline)
Text(restaurant.address)
.font(.subheadline)
.foregroundStyle(.secondary)
}
}

Text("记录于 \(restaurant.createdAt, format:.dateTime.year().month().day())")
.font(.footnote)
.foregroundStyle(.secondary)
}
.padding()
}
.navigationTitle(restaurant.name)
.navigationBarTitleDisplayMode(.inline)
.toolbar {
ToolbarItemGroup(placement:.primaryAction) {
Button {
showShareSheet = true
} label: {
Image(systemName: "square.and.arrow.up")
}
Button {
showEditForm = true
} label: {
Image(systemName: "pencil")
}
Button(role:.destructive) {
showDeleteConfirm = true
} label: {
Image(systemName: "trash")
}
}
}
.sheet(isPresented: $showEditForm) {
RestaurantFormView(restaurant: restaurant)
}
.sheet(isPresented: $showShareSheet) {
ShareSheet(items: shareItems)
}
.alert("确定删除这家店吗？", isPresented: $showDeleteConfirm) {
Button("删除", role:.destructive) {
modelContext.delete(restaurant)
try? modelContext.save()
dismiss()
}
Button("取消", role:.cancel) {}
} message: {
Text("删除后照片和评分都会一起删掉。")
}
}

private var shareItems: [Any] {
var items: [Any] = [shareText]
if let firstPhoto = sortedPhotos.first,
let uiImage = UIImage(data: firstPhoto.imageData) {
items.append(uiImage)
}
return items
}

private var shareText: String {
var lines = [""]
lines.append("评分：\(String(repeating: "★", count: restaurant.rating))\(String(repeating: "☆", count: 5 - restaurant.rating))")
if !restaurant.cuisine.isEmpty {
lines.append("菜系：\(restaurant.cuisine)")
}
if restaurant.pricePerPerson > 0 {
lines.append("人均：¥\(String(format: "%g", restaurant.pricePerPerson))")
}
if !restaurant.address.isEmpty {
lines.append("地址：\(restaurant.address)")
}
if !restaurant.notes.isEmpty {
lines.append("笔记：\(restaurant.notes)")
}
return lines.joined(separator: "\n")
}

private func openInAppleMaps(coordinate: CLLocationCoordinate2D) {
let item = MKMapItem(placemark: MKPlacemark(coordinate: coordinate))
item.name = restaurant.name
item.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
}
}

/// 系统分享面板（UIActivityViewController）的 SwiftUI 包装。
private struct ShareSheet: UIViewControllerRepresentable {
var items: [Any]

func makeUIViewController(context: Context) -> UIActivityViewController {
UIActivityViewController(activityItems: items, applicationActivities: nil)
}

func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
