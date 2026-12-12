//
//  APIEndpoints.swift
//  FixMyCityClient
//
//  Created by Mohammad Azam on 10/24/26.
//

import Foundation
import CoreLocation

nonisolated enum APIEndpoints {

    private static let baseURL = URL(
        string: "http://localhost:8080/api"
    )!
    
    static var flights: URL {
        URL(string: "https://gist.githubusercontent.com/azamsharpschool/838add29c659c2723238e534c4e82085/raw/9efbc550e2fff284b917cce773c119cf8ef17a78/flights.json")!
    }
    
    static var hotels: URL {
        URL(string: "https://gist.githubusercontent.com/azamsharpschool/e7c88cd078dd01f69135873612ebce84/raw/84ef330800c28aa7aae0a184d7e2f639717fdfad/hotels.json")!
    }
    
    static var claudeMessages: URL {
        URL(string: "https://api.anthropic.com/v1/messages")!
    }
}
