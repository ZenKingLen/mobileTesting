//
//  BookingDataManager.swift
//  MobileTesting
//
//  Created by MaxTsang on 2025/10/29.
//

import Foundation
import Combine

class BookingDataManager {
    static let shared = BookingDataManager()
    
    private let service: BookingServiceProtocol
    private let cache: BookingCacheProtocol
    private var cancellables = Set<AnyCancellable>()
    
    @Published var booking: Booking?
    @Published var error: BookingDataError?
    @Published var dataState: DataState?
    
    private init(service: BookingServiceProtocol = LocalJSONBookingService(),
                cache: BookingCacheProtocol = UserDefaultsBookingCache()) {
        self.service = service
        self.cache = cache
        loadCachedData()
    }
    
    // MARK: - 公开接口
    ///  AC 1
    func loadBooking(with useCache: Bool = true) {
        guard useCache else {
            refreshBooking()
            return
        }
        let currentState = getCurrentBooking()
        dataState = currentState
        
        switch currentState {
        case .cached(let booking):
            // 没有过期，不需要重新load cache
            self.booking = booking
        case .expired(let booking):
            // 场景：1.4.1 对缓存数据，新数据做合理处理并无缝展示到UI层面上
            self.booking = booking
            refreshBooking()
        case .empty:
            // 场景：没有数据，需要刷新
            refreshBooking()
        case .error(let error):
            self.error = error
        case .fresh(let booking):
            self.booking = booking
        }
    }
    
    /// 清除缓存
    func clearCache() throws {
        try cache.clearCache()
        booking = nil
        error = nil
        dataState = nil
    }
    
    /// 网络请求获取数据
    private func refreshBooking() {
        
        service.fetchBooking()
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case let .failure(err) = completion {
                    self.error = err
                    self.dataState = .error(err)
                }
            } receiveValue: { booking in
                try? self.cache.saveBooking(booking)
                self.booking = booking
                self.dataState = .fresh(booking)
            }
            .store(in: &cancellables)
        
    }
    
    ///  缓存获取数据
    private func getCurrentBooking() -> DataState {
        if let booking = booking {
            let state = booking.isExpired ? DataState.expired(booking) : .cached(booking)
            dataState = state
            return state
        } else {
            return .empty
        }
    }
    
    private func loadCachedData() {
        do {
            let cachedBooking = try cache.loadBooking()
            self.booking = cachedBooking
            let state: DataState = cachedBooking.isExpired ? .expired(cachedBooking) : .cached(cachedBooking)
            dataState = state
        } catch {
            booking = nil
        }
    }
    
}
