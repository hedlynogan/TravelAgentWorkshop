//
//  AssistantProfile.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/5/26.
//

import Foundation
import FoundationModels

enum IntentType: String, Codable, CaseIterable {

    case flight
    case hotel
    case localGuide

    var title: String {
        switch self {
        case .flight:
            return "Flight Assistant"
        case .hotel:
            return "Hotel Assistant"
        case .localGuide:
            return "Local Guide"
        }
    }
}

// implement TravelAssistantProfile

