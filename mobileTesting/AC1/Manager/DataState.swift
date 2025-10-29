//
//  DataState.swift
//  MobileTesting
//
//  Created by MaxTsang on 2025/10/29.
//

import Foundation

enum DataState {
    case cached(Booking)
    case fresh(Booking)
    case expired(Booking)
    case empty
    case error(BookingDataError)
}
