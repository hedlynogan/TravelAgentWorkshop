//
//  View+Extensions.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/4/26.
//

import Foundation
import SwiftUI

extension PreviewTrait where T == Preview.ViewTraits {

    static var assistant: Self {
        .modifier(AssistantPreviewModifier())
    }
}
