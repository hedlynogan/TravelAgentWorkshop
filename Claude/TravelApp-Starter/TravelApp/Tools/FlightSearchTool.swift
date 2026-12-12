//
//  FlightSearchTool.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/5/26.
//

import Foundation
import FoundationModels

struct FlightSearchTool: Tool {
    
    let httpClient: HTTPClient
    
    let name = "searchFlightsByDepartureCity"

    let description = """
    Search only for airline flights departing from a city or airport.
    Use only for explicit requests about flights, airlines, or airports.
    Never use for hotels, lodging, accommodations, or places to stay.
    """
    
    @Generable
    struct Arguments {

        @Guide(description: "The departure city or airport")
        let city: String
    }
    
    func call(arguments: Arguments) async throws -> some PromptRepresentable {
        
        let resource = Resource(
            url: APIEndpoints.flights,
            responseType: [FlightDTO].self
        )
        
        let flights = try await httpClient.fetch(resource: resource)
        let matchingFlights = flights.filter { flight in
            flight.origin.localizedCaseInsensitiveCompare(arguments.city) == .orderedSame
        }

        return matchingFlights
    }
    
}
