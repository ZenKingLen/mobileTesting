//
//  OriginDestinationPair.swift
//  MobileTesting
//
//  Created by MaxTsang on 2025/10/29.
//

import Foundation

struct OriginDestinationPair: Codable {
    let destination: Location
    let destinationCity: String
    let origin: Location
    let originCity: String
}
