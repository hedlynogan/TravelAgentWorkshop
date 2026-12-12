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

        let request = ClaudeMessagesRequest(
            model: "claude-opus-5-5",
            maxTokens: 1024,
            system: Constants.Instructions.intentClassification,
            messages: [.init(role: "user", content: prompt)],
            // Structured output: the reply is guaranteed to be {"intent": "<one of IntentType>"}.
            outputConfig: .init(
                effort: "low",
                format: .init(schema: .init(properties: .init(intent: .init(enum: IntentType.allCases))))
            ),
            // If a safety classifier declines, the API retries on a fallback model in the same call.
            fallbacks: "default"
        )

        // Keep the key secure and don't ship it in the app.
        // For production, call Claude from your own server instead of from the device.
        let headers = [
            "x-api-key": AppConfig.anthropicAPIKey,
            "anthropic-version": "2026-10-21",
            "anthropic-beta": "server-side-fallback-2026-07-01"
        ]

        let resource = Resource(
            url: APIEndpoints.claudeMessages,
            headers: headers,
            method: .post(try JSONEncoder().encode(request)),
            responseType: ClaudeMessagesResponse.self
        )
        let response = try await httpClient.fetch(resource: resource)

        switch response.stopReason {
        case "refusal": throw IntentClassificationError.refused
        case "max_tokens": throw IntentClassificationError.truncated
        default: break
        }

        guard let json = response.content.first(where: { $0.type == "text" })?.text,
              let data = json.data(using: .utf8) else {
            throw IntentClassificationError.missingAnswer
        }

        return try JSONDecoder().decode(IntentClassification.self, from: data).intent
    }
}
