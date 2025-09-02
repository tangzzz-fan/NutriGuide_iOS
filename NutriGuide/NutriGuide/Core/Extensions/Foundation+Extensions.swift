//
//  Foundation+Extensions.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

// MARK: - Date Extensions

extension Date {
    /// 获取当天开始时间
    var startOfDay: Date {
        return Calendar.current.startOfDay(for: self)
    }
    
    /// 获取当天结束时间
    var endOfDay: Date {
        var components = DateComponents()
        components.day = 1
        components.second = -1
        return Calendar.current.date(byAdding: components, to: startOfDay) ?? self
    }
    
    /// 格式化为字符串
    func formatted(_ format: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        return formatter.string(from: self)
    }
    
    /// 是否是今天
    var isToday: Bool {
        return Calendar.current.isDateInToday(self)
    }
    
    /// 是否是本周
    var isThisWeek: Bool {
        return Calendar.current.isDate(self, equalTo: Date(), toGranularity: .weekOfYear)
    }
}

// MARK: - String Extensions

extension String {
    /// 去除首尾空格
    var trimmed: String {
        return trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// 是否为空（包括空格）
    var isBlank: Bool {
        return trimmed.isEmpty
    }
    
    /// 验证邮箱格式
    var isValidEmail: Bool {
        let emailRegex = #"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$"#
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: self)
    }
    
    /// 本地化
    var localized: String {
        return NSLocalizedString(self, comment: "")
    }
}

// MARK: - Double Extensions

extension Double {
    /// 保留指定小数位数
    func rounded(to places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
    
    /// 格式化为字符串
    func formatted(digits: Int = 1) -> String {
        return String(format: "%.0\(digits)f", self)
    }
    
    /// 格式化为营养素显示
    var nutritionFormatted: String {
        if self >= 1000 {
            return "\((self / 1000).rounded(to: 1))k"
        }
        return "\(Int(self))"
    }
}

// MARK: - Array Extensions

extension Array {
    /// 安全获取元素
    subscript(safe index: Int) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
    
    /// 移除重复元素（需要元素遵循Equatable）
    func removingDuplicates() -> [Element] where Element: Equatable {
        var result: [Element] = []
        for element in self {
            if !result.contains(element) {
                result.append(element)
            }
        }
        return result
    }
}

// MARK: - UserDefaults Extensions

extension UserDefaults {
    enum Keys {
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let userProfile = "userProfile"
        static let appSettings = "appSettings"
        static let lastSyncDate = "lastSyncDate"
    }
    
    var hasCompletedOnboarding: Bool {
        get { bool(forKey: Keys.hasCompletedOnboarding) }
        set { set(newValue, forKey: Keys.hasCompletedOnboarding) }
    }
    
    var lastSyncDate: Date? {
        get { object(forKey: Keys.lastSyncDate) as? Date }
        set { set(newValue, forKey: Keys.lastSyncDate) }
    }
}