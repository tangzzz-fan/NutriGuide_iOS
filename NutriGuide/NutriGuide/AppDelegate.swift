//
//  AppDelegate.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import UIKit
import SwiftyBeaver

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        // 配置日志
        setupLogging()
        
        // 初始化依赖注入容器
        _ = DIContainer.shared
        
        // 配置应用外观
        configureAppearance()
        
        log.info("Application did finish launching")
        
        return true
    }
    
    // MARK: - Private Methods
    
    private func setupLogging() {
        let console = ConsoleDestination()
        console.format = "$DHH:mm:ss$d $L $M"
        log.addDestination(console)
        
        #if DEBUG
        // SwiftyBeaver 不支持 minLevel，我们使用默认设置
        #endif
    }
    
    private func configureAppearance() {
        // 配置导航栏外观
        let navigationBarAppearance = UINavigationBarAppearance()
        navigationBarAppearance.configureWithOpaqueBackground()
        navigationBarAppearance.backgroundColor = UIColor.systemGreen
        navigationBarAppearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        navigationBarAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        
        UINavigationBar.appearance().standardAppearance = navigationBarAppearance
        UINavigationBar.appearance().compactAppearance = navigationBarAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navigationBarAppearance
        
        // 配置标签栏外观
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        tabBarAppearance.backgroundColor = UIColor.systemBackground
        
        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        log.debug("Configuring scene session")
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        log.debug("Did discard scene sessions: \(sceneSessions.count)")
    }
    
    // MARK: - Background Tasks
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        log.info("Application did enter background")
        // 保存重要数据
        saveApplicationData()
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        log.info("Application will terminate")
        // 清理资源
        saveApplicationData()
    }
    
    private func saveApplicationData() {
        // 这里可以触发数据同步或保存重要状态
        // DIContainer.shared.resolve(CoreDataStorageProtocol.self)?.save()
    }

    // MARK: - Global Logging
    let log = SwiftyBeaver.self

}

