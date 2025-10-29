//
//  BookingCacheProtocol.swift
//  MobileTesting
//
//  Created by MaxTsang on 2025/10/29.
//

import Foundation

protocol BookingCacheProtocol {
    func saveBooking(_ booking: Booking) throws
    func loadBooking() throws -> Booking
    func clearCache() throws
}
