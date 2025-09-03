//
//  AnalyticsProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

// MARK: - 分析和追踪协议

/// 分析事件协议
protocol AnalyticsTrackable {
    func trackEvent(_ event: AnalyticsEvent)
    func trackScreen(_ screenName: String)
    func setUserProperty(_ value: String, forName propertyName: String)
}

/// 分析事件定义
struct AnalyticsEvent {
    let name: String
    let parameters: [String: Any]
    
    init(name: String, parameters: [String: Any] = [:]) {
        self.name = name
        self.parameters = parameters
    }
}