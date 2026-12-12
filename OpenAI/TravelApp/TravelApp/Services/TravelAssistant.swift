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
        
        let request = IntentClassificationRequest(
            model: "gpt-6-luna",
            input: prompt,
            questions: [
                .init(
                    type: "choice",
                    instructions: Constants.Instructions.intentClassification,
                    choices: IntentType.allCases.map {
                        .init(value: $0)
                    }
                )
            ]
        )
        
        //let headers = ["Authorization": "Bearer \(AppConfig.openAIDecisionsAPI)"]
        // Keep the key secure and don't add the key in the code.
        // It is a good idea to setup your custom server, which can return the key. 
        let headers = ["Authorization": "Bearer OPENAI KEY"]
        let resource = Resource(url: APIEndpoints.decisions, headers: headers, method: .post(try JSONEncoder().encode(request)), responseType: IntentClassificationResponse.self)
        let response = try await httpClient.fetch(resource: resource)
        
        guard let answer = response.answers.first else {
            throw IntentClassificationError.missingAnswer
        }
        
        return answer.choice
    }
}
