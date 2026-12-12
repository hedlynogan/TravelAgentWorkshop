//
//  HotelAssistantInstructions.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/5/26.
//

import Foundation
import FoundationModels

struct HotelAssistantInstructions: DynamicInstructions {
    
    let httpClient: HTTPClient
    
    var body: some DynamicInstructions {
        Instructions {
            """
            You are a hotel assistant.
            Help users find accommodations based on location,
            budget, amenities, and travel preferences.

            Use searchHotels and searchPremiumHotels when the user asks to search for available hotels.
            """
        }
        
        [HotelSearchTool(httpClient: httpClient)]
    }
}
