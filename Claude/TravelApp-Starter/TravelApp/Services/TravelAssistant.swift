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
    case refused
    case truncated
}

@Observable
class TravelAssistant {
    
    private(set) var chatMessages: [ChatMessage] = []
    private let session: LanguageModelSession
    private let httpClient: HTTPClient

    init(session: LanguageModelSession, httpClient: HTTPClient) {
        self.session = session
        self.httpClient = httpClient
    }
    
    func ask(_ prompt: String) async throws {
        
        // Call the intent classification
        
        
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
            }
            
        }
    }
    
    // TODO: Send a ClaudeMessagesRequest to APIEndpoints.claudeMessages and decode IntentClassification.
    private func classifyIntent(_ prompt: String) async throws -> IntentType {
        return .flight
    }
}
