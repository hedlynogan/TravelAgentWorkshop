//
//  DTOs.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/5/26.
//

import Foundation
import FoundationModels

@Generable
struct FlightDTO: Codable, Identifiable {
    let id = UUID()
    let origin: String
    let destination: String
    let departureDate: String
    let returnDate: String?

    private enum CodingKeys: String, CodingKey {
        case origin
        case destination
        case departureDate
        case returnDate
    }
}

@Generable
struct HotelDTO: Codable, Identifiable {

    let name: String
    let city: String
    let checkInDate: String
    let checkOutDate: String
    let pricePerNight: Double
    let rating: Double

    var id: String {
        "\(name)-\(city)-\(checkInDate)-\(checkOutDate)"
    }
}

@Generable
struct LocalPlaceDTO: Codable, Identifiable {

    let name: String
    let address: String
    let latitude: Double
    let longitude: Double

    var id: String {
        "\(name)-\(latitude)-\(longitude)"
    }
}


struct IntentClassificationRequest: Encodable {

    let model: String
    let input: String
    let questions: [Question]

    struct Question: Encodable {
        let type: String
        let instructions: String
        let choices: [Choice]
    }

    struct Choice: Encodable {
        let value: IntentType
    }
}

struct IntentClassificationResponse: Decodable {

    let answers: [Answer]

    struct Answer: Decodable {
        let choice: IntentType
        let confidence: Double
    }
}
