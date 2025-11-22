import SwiftUI
import MapKit

struct LocalizationView: View {
    
    @State private var mapRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: -22.82483167866621, longitude: -47.06225233862889),
        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
    )
    
    @State private var selectedLocation = 0
    
    let locations = [
        "Unicamp": CLLocationCoordinate2D(latitude: -22.82483167866621, longitude: -47.06225233862889),
        "Mário Gatti": CLLocationCoordinate2D(latitude: -22.915535838563653, longitude: -47.06851008465723),
        "Sumaré": CLLocationCoordinate2D(latitude: -22.815844074209643, longitude: -47.241716830685554),
        "Piracicaba": CLLocationCoordinate2D(latitude: -22.73644502197342, longitude: -47.64314350794335)
    ]
    
    var locationNames: [String] {
        Array(locations.keys)
    }
    
    var mapPoints: [MapPoint] {
        locationNames.map { name in
            MapPoint(name: name, coordinate: locations[name]!)
        }
    }
    
    var body: some View {
        VStack(spacing: 8) {
            Picker("Localização", selection: $selectedLocation) {
                ForEach(0..<locationNames.count, id: \.self) { index in
                    Text(locationNames[index])
                }
            }
            .pickerStyle(.menu)
            .onChange(of: selectedLocation) { newValue in
                let selectedName = locationNames[newValue]
                if let coordinate = locations[selectedName] {
                    print("Movendo para: \(selectedName) em \(coordinate)")
                    withAnimation {
                        mapRegion = MKCoordinateRegion(
                            center: coordinate,
                            span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
                        )
                    }
                }
            }
            
            Map(coordinateRegion: $mapRegion, annotationItems: mapPoints) { point in
                MapMarker(coordinate: point.coordinate)
            }
            .frame(width: UIScreen.main.bounds.width - 64, height: 250)
            .cornerRadius(5)
        }
        .padding(.horizontal)
        .onAppear {
            let initialName = locationNames[selectedLocation]
            if let coordinate = locations[initialName] {
                mapRegion = MKCoordinateRegion(
                    center: coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
                )
            }
        }
    }
}

struct MapPoint: Identifiable {
    let id = UUID()
    let name: String
    let coordinate: CLLocationCoordinate2D
}

#Preview {
    LocalizationView()
}
