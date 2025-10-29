//
//  Booking.swift
//  MobileTesting
//
//  Created by MaxTsang on 2025/10/29.
//

import Foundation

struct Booking: Codable {
    let shipReference: String
    let shipToken: String
    let canIssueTicketChecking: Bool
    let expiryTime: String
    let duration: Int
    let segments: [Segment]
    
    var isExpired: Bool {
        guard let expiry = TimeInterval(expiryTime) else { return true }
        return Date().timeIntervalSince1970 > expiry
    }
}
