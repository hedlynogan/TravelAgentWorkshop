//
//  AssistantPreviewModifier.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/4/26.
//

import Foundation
import FoundationModels
import SwiftUI

struct AssistantPreviewModifier: PreviewModifier {
    
    typealias Context = TravelAssistant
    
    static func makeSharedContext() async throws -> Context {
        
        let httpClient = HTTPClient()
        
        /*
        let intentSelection = AssistantIntentSelection()
         */
        
        let session = LanguageModelSession() {
            """
            You are a friendly and knowledgeable travel assistant.

            Your purpose is to help users explore destinations and find
            flights, hotels, restaurants, cafes, and local attractions.

            Flights:
            - Help users find flights for the specified city.

            Hotels:
            - Help users find hotels in the specified city.

            Local Guide:
            - Recommend restaurants, cafes, museums, attractions,
              and other points of interest in the specified city.

            General Guidelines:
            - The only required information is the city name.
            - If the city name is missing, ask the user to provide it.
            - Do not ask for travel dates, budget, or other preferences.
            - Use the appropriate tool when available.
            - Never invent information returned by external tools.
            - Clearly communicate when information is unavailable.
            - Keep responses concise, friendly, and relevant.
            - Politely decline requests unrelated to travel.
            """
        }
        
        let assistant = TravelAssistant(session: session, httpClient: httpClient)
        return assistant
    }
    
    func body(content: Content, context: Context) -> some View {
        content
            .environment(context)
    }
    
}
