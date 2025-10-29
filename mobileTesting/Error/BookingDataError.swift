//
//  BookingDataError.swift
//  MobileTesting
//
//  Created by MaxTsang on 2025/10/29.
//

import Foundation

enum BookingDataError: Error {
    case expiredData
    case dataNotFound
    case invalidData
    case cacheError
    case networkError(Error)
    case fileNotFound
    case jsonParsingError
    
    var localizedDescription: String {
        switch self {
        case .expiredData:
            return "数据已过期，请刷新"
        case .dataNotFound:
            return "未找到相关数据"
        case .invalidData:
            return "数据格式错误"
        case .cacheError:
            return "缓存操作失败"
        case .networkError(let error):
            return "网络错误: \(error.localizedDescription)"
        case .fileNotFound:
            return "数据文件不存在"
        case .jsonParsingError:
            return "数据解析失败"
        }
    }
}
