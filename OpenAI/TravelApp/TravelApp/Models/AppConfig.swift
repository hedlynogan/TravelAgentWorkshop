//
//  AppConfig.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/5/26.
//

import Foundation

struct AppConfig {

    static var openAIDecisionsAPI: String {
        guard let apiKey = ProcessInfo.processInfo
            .environment["OPEN_AI_DECISIONS_API"] else {
            fatalError("OPEN_AI_DECISIONS_API is missing.")
        }

        return apiKey
    }
}
