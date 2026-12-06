//
//  Item.swift
//  SparPulse
//
//  Created by Yasser Ghannam on 06.12.26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
