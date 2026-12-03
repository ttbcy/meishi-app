import SwiftUI

/// 星级评分。传入绑定时可点选（1～5 星），不传时只做展示。
struct StarRatingView: View {
    @Binding var rating: Int
    var editable: Bool = true
    var starSize: CGFloat = 28

    init(rating: Binding<Int>, editable: Bool = true, starSize: CGFloat = 28) {
        self._rating = rating
        self.editable = editable
        self.starSize = starSize
    }

    /// 只读展示用的便捷构造。
    init(staticRating: Int, starSize: CGFloat = 16) {
        self._rating = .constant(staticRating)
        self.editable = false
        self.starSize = starSize
    }

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...5, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .resizable()
                    .scaledToFit()
                    .frame(width: starSize, height: starSize)
                    .foregroundStyle(star <= rating ? .orange : .gray)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        guard editable else { return }
                        rating = star
                    }
            }
        }
    }
}
