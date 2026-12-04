import CoreLocation
import MapKit
import SwiftUI

/// 地图选点：在地图上点一下就落一个图钉，也可以点按钮用当前位置。
struct LocationPickerView: View {
    @Binding var coordinate: CLLocationCoordinate2D?
    @Binding var address: String

    @StateObject private var locationManager = LocationManager()
    @State private var cameraPosition: MapCameraPosition

    /// 默认中心：郑州（用户所在地附近），用户可自行拖动。
    static let defaultCenter = CLLocationCoordinate2D(latitude: 34.7466, longitude: 113.6253)

    init(coordinate: Binding<CLLocationCoordinate2D?>, address: Binding<String>) {
        self._coordinate = coordinate
        self._address = address
        let center = coordinate.wrappedValue ?? Self.defaultCenter
        self._cameraPosition = State(initialValue: .region(
            MKCoordinateRegion(center: center, span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02))
        ))
    }

    var body: some View {
        VStack(spacing: 12) {
            MapReader { proxy in
                Map(position: $cameraPosition) {
                    if let coordinate {
                        Marker("这家店", coordinate: coordinate)
                    }
                }
                .onTapGesture { position in
                    if let tapped = proxy.convert(position, from: .local) {
                        coordinate = tapped
                    }
                }
            }
            .frame(height: 320)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            HStack {
                Button {
                    locationManager.requestCurrentLocation()
                } label: {
                    Label("使用当前位置", systemImage: "location.fill")
                }
                .buttonStyle(.bordered)

                Spacer()

                if coordinate != nil {
                    Button("清除图钉", role: .destructive) {
                        coordinate = nil
                    }
                }
            }

            if let error = locationManager.locationError {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            TextField("地址（可选）", text: $address)
                .textFieldStyle(.roundedBorder)

            Text("在地图上点一下落图钉，再点一下可以移动图钉。")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onChange(of: locationManager.currentLocation) { _, newLocation in
            guard let newLocation else { return }
            coordinate = newLocation
            cameraPosition = .region(
                MKCoordinateRegion(center: newLocation, span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01))
            )
        }
    }
}

/// CLLocationCoordinate2D 本身没有实现 Equatable，补上才能用 onChange 监听坐标变化。
extension CLLocationCoordinate2D: Equatable {
    public static func == (lhs: CLLocationCoordinate2D, rhs: CLLocationCoordinate2D) -> Bool {
        lhs.latitude == rhs.latitude && lhs.longitude == rhs.longitude
    }
}
