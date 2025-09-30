//
//  TaskMasterPinApp.swift
//  TaskMasterPin
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI
import UserNotifications

@main
struct TaskMasterPinApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    // Request notification permissions on app launch
                    NotificationService.shared.requestPermission()
                }
        }
    }
}

class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        // Set notification delegate
        UNUserNotificationCenter.current().delegate = self
        
        // Configure navigation bar appearance
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color(hex: "#0d1017"))
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        
        // Configure tint color
        UINavigationBar.appearance().tintColor = UIColor(Color(hex: "#06dbab"))
        
        return true
    }
    
    // MARK: - UNUserNotificationCenterDelegate
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Show notification even when app is in foreground
        completionHandler([.alert, .sound, .badge])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        // Handle notification tap
        let identifier = response.notification.request.identifier
        
        if identifier.hasPrefix("task-") {
            // Handle task notification
            print("Task notification tapped: \(identifier)")
        } else if identifier.hasPrefix("automated-task-") {
            // Handle automated task notification
            print("Automated task notification tapped: \(identifier)")
        } else if identifier.hasPrefix("reading-") {
            // Handle reading reminder notification
            print("Reading reminder notification tapped: \(identifier)")
        }
        
        completionHandler()
    }
}
