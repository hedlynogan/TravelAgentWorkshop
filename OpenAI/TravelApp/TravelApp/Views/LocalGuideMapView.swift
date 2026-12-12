//
//  LocalGuideMapView.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/5/26.
//

import SwiftUI
import MapKit
import FoundationModels

struct LocalGuideMapView: View {

    let places: [LocalPlaceDTO.PartiallyGenerated]

    var body: some View {

        Map {
            ForEach(places) { place in

                if let latitude = place.latitude,
                   let longitude = place.longitude {

                    Marker(
                        place.name ?? "Unknown",
                        coordinate: CLLocationCoordinate2D(
                            latitude: latitude,
                            longitude: longitude
                        )
                    )
                    .tint(.blue)
                }
            }
        }
        .mapStyle(.standard)
        .mapControls {
            MapCompass()
            MapScaleView()
        }
        .frame(height: 300)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {

    let places = [
        LocalPlaceDTO(
            name: "Houston Museum of Natural Science",
            address: "5555 Hermann Park Drive",
            latitude: 29.7221,
            longitude: -95.3896
        ),
        LocalPlaceDTO(
            name: "Houston Zoo",
            address: "6200 Hermann Park Drive",
            latitude: 29.7158,
            longitude: -95.3903
        )
    ]

    LocalGuideMapView(
        places: places.map { $0.asPartiallyGenerated() }
    )
    .padding()
}
