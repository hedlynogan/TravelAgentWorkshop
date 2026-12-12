//
//  LocalGuideSearchTool.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/5/26.
//

import Foundation
import FoundationModels
import MapKit

struct LocalGuideSearchTool: Tool {

    let name = "searchLocalPlaces"

    let description = """
        Search for local attractions, restaurants, museums,
        parks, landmarks, and other points of interest in a city.

        Use this tool when the user wants to explore a destination
        or find places to visit.

        Never use this tool to search for flights or hotels.
        """

    @Generable
    struct Arguments {

        @Guide(description: "The name of the city to explore.")
        let city: String

        @Guide(description: """
            The type of place to search for, such as museums,
            restaurants, parks, or tourist attractions.
            """)
        let query: String
    }

    func call(arguments: Arguments) async throws -> some PromptRepresentable {

        let request = MKLocalSearch.Request()

        request.naturalLanguageQuery =
            "\(arguments.query) in \(arguments.city)"

        request.resultTypes = .pointOfInterest

        let search = MKLocalSearch(request: request)
        let response = try await search.start()

        return response.mapItems.prefix(5).map { mapItem in
            LocalPlaceDTO(
                name: mapItem.name ?? "",
                address: mapItem.address?.fullAddress ?? "",
                latitude: mapItem.location.coordinate.latitude,
                longitude: mapItem.location.coordinate.longitude
            )
        }
    }
}
