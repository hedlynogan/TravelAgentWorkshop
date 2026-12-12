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


// MARK: - Claude Messages API (intent classification)

struct ClaudeMessagesRequest: Encodable {

    let model: String
    let maxTokens: Int
    let system: String
    let messages: [Message]
    let outputConfig: OutputConfig
    let fallbacks: String

    enum CodingKeys: String, CodingKey {
        case model, system, messages, fallbacks
        case maxTokens = "max_tokens"
        case outputConfig = "output_config"
    }

    struct Message: Encodable {
        let role: String
        let content: String
    }

    struct OutputConfig: Encodable {
        let effort: String
        let format: Format
    }

    struct Format: Encodable {
        let type = "json_schema"
        let schema: Schema
    }

    // {"type":"object","properties":{"intent":{"type":"string","enum":[...]}},
    //  "required":["intent"],"additionalProperties":false}
    struct Schema: Encodable {
        let type = "object"
        let properties: Properties
        let required = ["intent"]
        let additionalProperties = false
    }

    struct Properties: Encodable {
        let intent: EnumProperty
    }

    struct EnumProperty: Encodable {
        let type = "string"
        let `enum`: [IntentType]
    }
}

struct ClaudeMessagesResponse: Decodable {

    let content: [ContentBlock]
    let stopReason: String?

    enum CodingKeys: String, CodingKey {
        case content
        case stopReason = "stop_reason"
    }

    // Only text blocks carry the JSON answer; thinking/fallback blocks are ignored.
    struct ContentBlock: Decodable {
        let type: String
        let text: String?
    }
}

struct IntentClassification: Decodable {
    let intent: IntentType
}
