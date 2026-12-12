//
//  ChatMessage.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/4/26.
//

import Foundation

enum MessageType {
    case agent
    case user
}

struct ChatMessage: Identifiable {
    
    let id: UUID 
    var text: String? 
    let messageType: MessageType
    var flights: [FlightDTO.PartiallyGenerated]?
    var hotels: [HotelDTO.PartiallyGenerated]?
    var places: [LocalPlaceDTO.PartiallyGenerated]?

}
