//
//  MockBookingService.swift
//  MobileTesting
//
//  Created by MaxTsang on 2025/10/29.
//

import Foundation
import Combine

class LocalJSONBookingService: BookingServiceProtocol {
    private let fileName: String
    private let bundle: Bundle
    
    init(fileName: String = "booking", bundle: Bundle = .main) {
        self.fileName = fileName
        self.bundle = bundle
    }
    
    func fetchBooking() -> AnyPublisher<Booking, BookingDataError> {
        Future { promise in
            // 模拟网络延迟
            DispatchQueue.global().asyncAfter(deadline: .now() + 1.0) {
                do {
                    let booking = try self.loadBookingFromJSONFile()
                    promise(.success(booking))
                } catch let error as BookingDataError {
                    promise(.failure(error))
                } catch {
                    promise(.failure(.jsonParsingError))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    private func loadBookingFromJSONFile() throws -> Booking {
        guard let filePath = bundle.path(forResource: fileName, ofType: "json") else {
            throw BookingDataError.fileNotFound
        }

        let fileURL = URL(fileURLWithPath: filePath)
        do {
            let jsonData = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            var booking = try decoder.decode(Booking.self, from: jsonData)
            // 这里就假设把json的 expiryTime 记录当前时间，duration作为计算过期时间记录，以秒为单位的，更新过期时间则为当前时间加上duration
            // MARK: 假如需求细节是 expiryTime 不能作为过期时间处理的话，则需要记录下来当前的时间与设置过期时长，对应的存取方法也可以放在 UserDefaultsBookingCache 的 saveBooking 处理。expiryTime = currentTime + expiryDuration, Booking 的 isExpired 的校验也需要变更。
            booking = updateExpiryTime(booking)
            return booking
        } catch let decodingError as DecodingError {
            debugPrint("JSON解析错误: \(decodingError)")
            throw BookingDataError.jsonParsingError
        } catch {
            debugPrint("文件读取错误: \(error)")
            throw BookingDataError.fileNotFound
        }
    }
    
    private func updateExpiryTime(_ booking: Booking) -> Booking {
        let newExpiryTime = Date().timeIntervalSince1970 + TimeInterval(booking.duration)
        return Booking(
            shipReference: booking.shipReference,
            shipToken: booking.shipToken,
            canIssueTicketChecking: booking.canIssueTicketChecking,
            expiryTime: String(newExpiryTime),
            duration: booking.duration,
            segments: booking.segments
        )
    }
    
}

