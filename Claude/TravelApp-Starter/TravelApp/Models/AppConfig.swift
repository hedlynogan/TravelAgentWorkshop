//
//  AppConfig.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/5/26.
//

import Foundation

struct AppConfig {

    static var anthropicAPIKey: String {
        guard let apiKey = ProcessInfo.processInfo
            .environment["ANTHROPIC_API_KEY"] else {
            fatalError("ANTHROPIC_API_KEY is missing.")
        }

        return apiKey
    }
}
