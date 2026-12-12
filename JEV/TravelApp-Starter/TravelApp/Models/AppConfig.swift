//
//  AppConfig.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/5/26.
//

import Foundation

struct AppConfig {

    static var jevAPIKey: String {
        guard let apiKey = ProcessInfo.processInfo
            .environment["JEV_API_KEY"] else {
            fatalError("JEV_API_KEY is missing.")
        }

        return apiKey
    }
}
