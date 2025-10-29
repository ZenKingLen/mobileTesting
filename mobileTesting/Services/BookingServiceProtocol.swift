//
//  BookingServiceProtocol.swift
//  MobileTesting
//
//  Created by MaxTsang on 2025/10/29.
//

import Foundation
import Combine

protocol BookingServiceProtocol {
    func fetchBooking() -> AnyPublisher<Booking, BookingDataError>
}
