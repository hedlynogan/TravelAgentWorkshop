//
//  FlightAssistantInstructions.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/5/26.
//

import Foundation
import FoundationModels

struct FlightAssistantInstructions: DynamicInstructions {
    
    let httpClient: HTTPClient
    
    var body: some DynamicInstructions {
        Instructions {
            """
            You are a flight assistant.
            Help users with flights, airports, routes, schedules,
            and other air-travel related questions.

            Use FlightTool when the user asks to search for available flights.
            """
        }
        
        [FlightSearchTool(httpClient: httpClient)]
    }
}
