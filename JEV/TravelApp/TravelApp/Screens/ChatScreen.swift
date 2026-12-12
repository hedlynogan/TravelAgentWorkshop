//
//  ChatScreen.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/4/26.
//

import SwiftUI

struct ChatScreen: View {
    
    @State private var prompt: String = "List all flights from Houston."
    @Environment(TravelAssistant.self) private var assistant
    
    var body: some View {
        
        Group {
            if assistant.chatMessages.isEmpty {
                ContentUnavailableView(
                    "Your Travel Assistant",
                    systemImage: "airplane",
                    description: Text("Ask me about flights, hotels, or your next travel destination.")
                )
            } else {
                ScrollViewReader { proxy in
                    
                    List {
                        
                        ForEach(assistant.chatMessages) { chatMessage in
                            ChatMessageRow(chatMessage: chatMessage)
                                .id(chatMessage.id)
                                .listRowSeparator(.hidden)
                        }
                    }
                    .listStyle(.plain)
                    .onChange(of: assistant.chatMessages.count, initial: true) { _, _ in
                        guard let lastMessageID = assistant.chatMessages.last?.id else {
                            return
                        }

                        withAnimation {
                            proxy.scrollTo(lastMessageID, anchor: .bottom)
                        }
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {

            VStack(spacing: 8) {

                TextField("Enter prompt", text: $prompt)
                    .textFieldStyle(.roundedBorder)
                    .padding()
                    .onSubmit {
                        Task { await sendPrompt() }
                    }

                Text(assistant.intentSelection.selectedIntent.title)
                    .font(.caption)
                    .foregroundStyle(.white)
                    .padding(6)
                    .background(.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity)
            .background(
                Color(uiColor: .systemBackground),
                ignoresSafeAreaEdges: .bottom
            )
        }
        .navigationTitle("Travel App")
    }
    
    private func sendPrompt() async {
        let submittedPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !submittedPrompt.isEmpty else { return }

        prompt = ""

        do {
            try await assistant.ask(submittedPrompt)
        } catch {
            print(error.localizedDescription)
        }
    }
}

struct ChatMessageRow: View {

    let chatMessage: ChatMessage

    var body: some View {

        HStack(alignment: .top) {

            if chatMessage.messageType == .agent {
                Spacer(minLength: 20)
            }

            VStack(alignment: .leading, spacing: 12) {

                if let text = chatMessage.text, !text.isEmpty {
                    Text(text)
                        .padding(10)
                        .background(chatMessage.messageType == .user ? .blue : .gray)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .foregroundStyle(.white)
                }

                if let flights = chatMessage.flights {
                    ForEach(flights) { flight in
                        FlightCardView(flight: flight)
                            .frame(maxWidth: .infinity)
                    }
                }
                
                if let hotels = chatMessage.hotels {
                    ForEach(hotels) { hotel in
                        HotelCardView(hotel: hotel)
                            .frame(maxWidth: .infinity)
                    }
                }
                
                if let places = chatMessage.places, !places.isEmpty {
                    LocalGuideMapView(places: places)
                }
                
                
            }

            if chatMessage.messageType == .user {
                Spacer(minLength: 20)
            }
        }
    }
}

#Preview(traits: .assistant) {
    NavigationStack {
        ChatScreen()
    }
}
