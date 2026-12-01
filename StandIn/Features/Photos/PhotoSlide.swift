import SwiftUI
import UIKit

struct PhotoSlide: View {
    @Environment(\.theme) private var theme

    let image: UIImage
    let size: CGSize
    var softPortraitEdges = true

    var body: some View {
        ZStack {
            if image.size.height > image.size.width {
                if softPortraitEdges {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: size.width, height: size.height)
                        .clipped()
                        .blur(radius: Metrics.photoBlurRadius)
                        .overlay(theme.background.opacity(Theme.Opacity.portraitEdgeShade))
                }
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            }
        }
        .frame(width: size.width, height: size.height)
        .clipped()
        .saturation(theme.isNight ? 0 : 1)
        .colorMultiply(theme.photoTint ?? Theme.Palette.white)
        .opacity(theme.isNight ? Theme.Opacity.photoTint : 1)
        .background(theme.background)
    }
}
