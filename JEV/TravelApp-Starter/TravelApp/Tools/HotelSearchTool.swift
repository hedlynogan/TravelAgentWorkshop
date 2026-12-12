import Foundation
import FoundationModels

struct HotelSearchTool: Tool {

    let httpClient: HTTPClient

    let name = "searchHotelsByCity"

    let description = """
    Search only for hotels, lodging, accommodations, or places to stay in a city.
    Use only for explicit requests about hotels or accommodations.
    Never use for flights, airlines, or airports.
    """

    @Generable
    struct Arguments {

        @Guide(description: "The city where the user wants to stay")
        let city: String
    }

    func call(arguments: Arguments) async throws -> some PromptRepresentable {

        let resource = Resource(
            url: APIEndpoints.hotels,
            responseType: [HotelDTO].self
        )

        let hotels = try await httpClient.fetch(resource: resource)

        let matchingHotels = hotels.filter { hotel in
            hotel.city.localizedCaseInsensitiveCompare(arguments.city) == .orderedSame
        }

        guard !matchingHotels.isEmpty else {
            return "No hotels found in \(arguments.city)."
        }

        return matchingHotels.enumerated().map { index, hotel in
            """
            Hotel \(index + 1):
            Name: \(hotel.name)
            City: \(hotel.city)
            Check-in date: \(hotel.checkInDate)
            Check-out date: \(hotel.checkOutDate)
            Price per night: $\(hotel.pricePerNight)
            Rating: \(hotel.rating) out of 5
            """
        }.joined(separator: "\n\n")
    }
}
