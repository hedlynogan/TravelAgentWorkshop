//
//  AgentResponse.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/4/26.
//

import FoundationModels

@Generable
struct AgentResponse {

    @Guide(description: """
        A concise conversational response for general questions,
        clarification, or when no search results are available.
        Must be nil when flights, hotels, or places are returned.
        """)
    let text: String?

    @Guide(description: """
        Flight results returned by the flight search tool.
        Must be nil unless the user requested flights.
        """)
    let flights: [FlightDTO]?

    @Guide(description: """
        Hotel results returned by the hotel search tool.
        Must be nil unless the user requested hotels.
        """)
    let hotels: [HotelDTO]?

    @Guide(description: """
        Local places returned by the local guide search tool,
        including restaurants, museums, parks, landmarks,
        and tourist attractions.
        Must be nil unless the user requested local places.
        """)
    let places: [LocalPlaceDTO]?
}
