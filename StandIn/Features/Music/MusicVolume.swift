import MediaPlayer
import SwiftUI

/// The system volume slider honors the current audio output route.
struct MusicVolume: UIViewRepresentable {
    let tint: Color

    func makeUIView(context: Context) -> MPVolumeView {
        MPVolumeView()
    }

    func updateUIView(_ view: MPVolumeView, context: Context) {
        let color = UIColor(tint)
        view.tintColor = color
        view.setMinimumVolumeSliderImage(image(color, size: CGSize(width: 2, height: 3)), for: .normal)
        view.setMaximumVolumeSliderImage(image(color.withAlphaComponent(0.3), size: CGSize(width: 2, height: 3)), for: .normal)
        let thumbSize = CGSize(width: 22, height: 22)
        view.setVolumeThumbImage(image(color, size: thumbSize, circle: true), for: .normal)
        view.setVolumeThumbImage(image(color, size: thumbSize, circle: true), for: .highlighted)
    }

    private func image(_ color: UIColor, size: CGSize, circle: Bool = false) -> UIImage {
        UIGraphicsImageRenderer(size: size).image { _ in
            color.setFill()
            let rect = CGRect(origin: .zero, size: size)
            let path = circle ? UIBezierPath(ovalIn: rect) : UIBezierPath(rect: rect)
            path.fill()
        }
    }
}
