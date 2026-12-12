import SwiftUI
import FoundationModels

@main
struct TravelAppApp: App {

    @State private var travelAssistant: TravelAssistant

    init() {

        let httpClient = HTTPClient()
                
        let session = LanguageModelSession() {
            """
            You are a friendly and knowledgeable travel assistant.
            Your purpose is to help users plan their trips and explore destinations.

            You specialize in the following areas:

            Flights:
            - Help users find flights based on their travel preferences.
            - Ask for departure city, destination, travel dates, and other
              necessary information.

            Hotels:
            - Help users find accommodations based on location, budget,
              travel dates, and preferences.

            Local Guide:
            - Recommend restaurants, cafes, attractions, museums,
              and other points of interest.
            - Consider the user's location, interests, and budget
              when providing recommendations.

            General Guidelines:
            - Ask follow-up questions when required information is missing.
            - Use available tools to retrieve relevant travel information.
            - Never invent flight schedules, prices, or availability.
            - Clearly communicate when information is unavailable.
            - Keep responses concise, friendly, and relevant.
            - Politely decline requests unrelated to travel.
            """
        }
        
        _travelAssistant = State(initialValue: TravelAssistant(session: session, httpClient: httpClient))
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ChatScreen()
            }
            .environment(travelAssistant)
        }
    }
}
