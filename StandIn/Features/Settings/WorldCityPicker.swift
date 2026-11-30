import SwiftUI

struct WorldCityPicker: View {
    @Environment(AppState.self) private var app
    let faceID: UUID

    var body: some View {
        let cities = app.settings.clockFaces.first { $0.id == faceID }?.cities ?? WorldCity.defaults
        List {
            Section {
                ForEach(WorldCity.allCases) { city in
                    let selected = cities.contains(city)
                    Button {
                        app.updateFace(faceID) { face in
                            var selection = face.cities
                            if selection.contains(city) {
                                guard selection.count > 1 else { return }
                                selection.removeAll { $0 == city }
                            } else if selection.count < WorldCity.limit {
                                selection.append(city)
                            }
                            face.worldCities = selection
                        }
                    } label: {
                        HStack {
                            Text(city.name)
                            Spacer()
                            if selected { Image(systemName: "checkmark") }
                        }
                    }
                    .disabled(selected ? cities.count == 1 : cities.count >= WorldCity.limit)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            } footer: {
                Text("Choose up to four cities.")
            }
        }
        .navigationTitle("World clock cities")
    }
}
