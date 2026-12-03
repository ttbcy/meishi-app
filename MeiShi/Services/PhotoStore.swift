import PhotosUI
import SwiftUI
import UIKit

/// 照片压缩工具：把系统相册选中的图片压成 JPEG，避免数据库过大。
enum PhotoStore {
    /// 目标最长边（像素）。超过就等比缩小。
    static let maxDimension: CGFloat = 1600

    /// JPEG 压缩质量 0～1。
    static let jpegQuality: CGFloat = 0.8

    /// 把 PhotosPicker 选中的一项读出来并压缩成 JPEG 数据。
    static func jpegData(for item: PhotosPickerItem) async -> Data? {
        guard let data = try? await item.loadTransferable(type: Data.self) else {
            return nil
        }
        guard let image = UIImage(data: data) else {
            return nil
        }
        return compressedJPEGData(for: image)
    }

    /// 把 UIImage 等比缩小并转成 JPEG 数据。
    static func compressedJPEGData(for image: UIImage) -> Data? {
        let resized = resizedImage(image, maxDimension: maxDimension)
        return resized.jpegData(compressionQuality: jpegQuality)
    }

    private static func resizedImage(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        let longest = max(size.width, size.height)
        guard longest > maxDimension else { return image }
        let scale = maxDimension / longest
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }

    /// 把存好的图片数据显示成 SwiftUI Image。
    static func image(from data: Data) -> Image? {
        guard let uiImage = UIImage(data: data) else { return nil }
        return Image(uiImage: uiImage)
    }
}
