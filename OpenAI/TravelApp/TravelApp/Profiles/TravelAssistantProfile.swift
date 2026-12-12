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

struct TravelAssistantProfile: LanguageModelSession.DynamicProfile {
    
    let intentSelection: AssistantIntentSelection
    let httpClient: HTTPClient
    
    var body: some LanguageModelSession.DynamicProfile {
        switch intentSelection.selectedIntent {
        case .flight:
            let _ = print("Flight Assistant")
            Profile {
                FlightAssistantInstructions(httpClient: httpClient)
            }
        case .hotel:
            let _ = print("Hotel Assistant")
            Profile {
                HotelAssistantInstructions(httpClient: httpClient) 
            }
        case .localGuide:
            let _ = print("LocalGuide Assistant")
            Profile {
                LocalGuideAssistantInstructions() 
            }
        }
    }
    
}


