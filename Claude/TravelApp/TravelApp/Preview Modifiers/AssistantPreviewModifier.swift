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
        let flightSearchTool = FlightSearchTool(httpClient: httpClient)
        
        let intentSelection = AssistantIntentSelection()
        
        let session = LanguageModelSession(tools: [flightSearchTool])
        let assistant = TravelAssistant(session: session, httpClient: httpClient, intentSelection: intentSelection)
        return assistant
    }
    
    func body(content: Content, context: Context) -> some View {
        content
            .environment(context)
    }
    
}
