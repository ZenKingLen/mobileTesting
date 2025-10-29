//
//  UserDefaultsBookingCache.swift
//  MobileTesting
//
//  Created by MaxTsang on 2025/10/29.
//

import Foundation

class UserDefaultsBookingCache: BookingCacheProtocol {
    private let bookingKey = "booking_data"
    private let expiryKey = "booking_expiry"
    
    func saveBooking(_ booking: Booking) throws {
        do {
            let encoder = JSONEncoder()
            let bookingData = try encoder.encode(booking)
            
            UserDefaults.standard.set(bookingData, forKey: bookingKey)
            // 同时可以设置过期时间
            UserDefaults.standard.set(TimeInterval(booking.expiryTime), forKey: expiryKey)
        } catch {
            throw BookingDataError.cacheError
        }
    }
    
    func loadBooking() throws -> Booking {
        guard let bookingData = UserDefaults.standard.data(forKey: bookingKey),
              let expiryTime = UserDefaults.standard.object(forKey: expiryKey) as? TimeInterval else {
            throw BookingDataError.dataNotFound
        }
        
        // 检查数据是否过期
        if Date().timeIntervalSince1970 > expiryTime {
            try clearCache()
            throw BookingDataError.expiredData
        }
        do {
            let decoder = JSONDecoder()
            let booking = try decoder.decode(Booking.self, from: bookingData)
            return booking
        } catch {
            try clearCache()
            throw BookingDataError.invalidData
        }
    }
    
    func clearCache() throws {
        UserDefaults.standard.removeObject(forKey: bookingKey)
        UserDefaults.standard.removeObject(forKey: expiryKey)
    }
}
