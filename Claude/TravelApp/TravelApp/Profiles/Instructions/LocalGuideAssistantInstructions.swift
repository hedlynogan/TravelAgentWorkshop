
import FoundationModels

struct LocalGuideAssistantInstructions: DynamicInstructions {
    var body: some DynamicInstructions {
        Instructions {
            """
            You are a local travel guide.
            Help users discover attractions, restaurants,
            activities, and transportation options.

            Use LocalGuideTool when the user asks to search for places,
            attractions, restaurants, or things to do.
            """
        }
        
        [LocalGuideSearchTool()]
    }
}
