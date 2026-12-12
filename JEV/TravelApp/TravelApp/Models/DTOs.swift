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


// MARK: - TypeSafe Jev System One API (intent classification)

// POST https://api.typesafe.ai/v1/systemone
// {"model": "jev-latest", "state": "<prompt>",
//  "questions": {"intent": {"type": "choice", "instructions": "...",
//                           "criteria": {"flight": "...", "hotel": "...", "localGuide": "..."}}}}
struct JevSystemOneRequest: Encodable {

    let model: String
    let state: String
    let questions: Questions

    struct Questions: Encodable {
        let intent: ChoiceQuestion
    }

    struct ChoiceQuestion: Encodable {
        let type = "choice"
        let instructions: String
        // Choice name -> description. Keys must match IntentType raw values.
        let criteria: [String: String]
    }
}

// {"model": "jev-1.14.0",
//  "answers": {"intent": {"type": "choice", "choice": "hotel", "confidence": 0.9,
//                         "probabilities": {"flight": 0.05, "hotel": 0.9, "localGuide": 0.05}}},
//  "usage": {"input_tokens": 0, "output_tokens": 0}}
struct JevSystemOneResponse: Decodable {

    let model: String
    let answers: Answers

    struct Answers: Decodable {
        let intent: ChoiceAnswer
    }

    struct ChoiceAnswer: Decodable {
        let choice: IntentType
        let confidence: Double
        let probabilities: [String: Double]
    }
}
