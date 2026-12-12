import SwiftUI
import FoundationModels

@main
struct TravelAppApp: App {

    @State private var travelAssistant: TravelAssistant

    init() {

        let httpClient = HTTPClient()
        let intentSelection = AssistantIntentSelection()
                
        let session = LanguageModelSession(profile: TravelAssistantProfile(intentSelection: intentSelection, httpClient: httpClient))
        
        _travelAssistant = State(initialValue: TravelAssistant(session: session, httpClient: httpClient, intentSelection: intentSelection))
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ChatScreen()
            }
            .environment(travelAssistant)
            .environment(\.colorScheme, .light)
        }
    }
}
