//
//  Assistant.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/4/26.
//

import Foundation
import FoundationModels
import Observation

enum IntentClassificationError: Error {
    case missingAnswer
}

@Observable
class TravelAssistant {
    
    private(set) var chatMessages: [ChatMessage] = []
    private let session: LanguageModelSession
    private let httpClient: HTTPClient
    let intentSelection: AssistantIntentSelection
    
    init(session: LanguageModelSession, httpClient: HTTPClient, intentSelection: AssistantIntentSelection) {
        self.session = session
        self.httpClient = httpClient
        self.intentSelection = intentSelection
    }
    
    func ask(_ prompt: String) async throws {
        
        // perform the intent classification
        intentSelection.selectedIntent = try await classifyIntent(prompt)
        
        let chatMessage = ChatMessage(id: UUID(), text: prompt, messageType: .user)
        
        chatMessages.append(chatMessage)
        
        // now add the response which will be later filled
        let agentMessageId = UUID()
        let agentMessage = ChatMessage(id: agentMessageId, text: "", messageType: .agent)
        chatMessages.append(agentMessage)
        
        let stream = session.streamResponse(to: prompt, generating: AgentResponse.self)
        
        for try await partialResponse in stream {
            // find the agentMessageId and update it
            
            let partialContent = partialResponse.content
            
            if let index = chatMessages.firstIndex(where: { $0.id == agentMessageId }) {
                chatMessages[index].text = partialContent.text ?? ""
                chatMessages[index].flights = partialContent.flights
                chatMessages[index].hotels = partialContent.hotels
                chatMessages[index].places = partialContent.places
            }
            
        }
    }
    
    private func classifyIntent(_ prompt: String) async throws -> IntentType {

        let request = JevSystemOneRequest(
            model: "jev-latest",
            state: prompt,
            questions: .init(intent: .init(
                instructions: Constants.Instructions.intentClassification,
                criteria: [
                    IntentType.flight.rawValue: "Flights, airlines, airports, routes, or air travel.",
                    IntentType.hotel.rawValue: "Hotels, lodging, accommodations, or places to stay.",
                    IntentType.localGuide.rawValue: "Restaurants, cafes, museums, parks, landmarks, or things to do in a city."
                ]
            ))
        )

        // Keep the key secure and don't ship it in the app.
        // For production, call Jev from your own server instead of from the device.
        let headers = ["Authorization": "Bearer \(AppConfig.jevAPIKey)"]

        let resource = Resource(
            url: APIEndpoints.jevSystemOne,
            headers: headers,
            method: .post(try JSONEncoder().encode(request)),
            responseType: JevSystemOneResponse.self
        )
        let response = try await httpClient.fetch(resource: resource)

        let answer = response.answers.intent
        print("Jev (\(response.model)) chose \(answer.choice.rawValue), confidence \(answer.confidence), probabilities \(answer.probabilities)")
        return answer.choice
    }
}
