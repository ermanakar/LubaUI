//
//  LubaHaptics.swift
//  LubaUI
//
//  Haptic feedback utilities for a premium tactile experience.
//

import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

// MARK: - Haptic Feedback

/// LubaUI's haptic feedback system for tactile responses.
public enum LubaHaptics {
    #if os(iOS)
    /// Keep a synchronous response to taps. Calls from a background task hop
    /// to the main actor before creating UIKit feedback generators.
    static func onMain(_ operation: @escaping @MainActor @Sendable () -> Void) {
        if Thread.isMainThread {
            MainActor.assumeIsolated { operation() }
        } else {
            Task { @MainActor in operation() }
        }
    }
    #endif
    
    /// Light impact — for subtle interactions
    public static func light(intensity: CGFloat? = nil) {
        #if os(iOS)
        onMain {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred(intensity: intensity ?? LubaConfig.shared.hapticIntensity)
        }
        #endif
    }

    /// Medium impact — for button presses
    public static func medium(intensity: CGFloat? = nil) {
        #if os(iOS)
        onMain {
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred(intensity: intensity ?? LubaConfig.shared.hapticIntensity)
        }
        #endif
    }

    /// Heavy impact — for significant actions
    public static func heavy(intensity: CGFloat? = nil) {
        #if os(iOS)
        onMain {
            let generator = UIImpactFeedbackGenerator(style: .heavy)
            generator.impactOccurred(intensity: intensity ?? LubaConfig.shared.hapticIntensity)
        }
        #endif
    }

    /// Soft impact — for gentle feedback
    public static func soft(intensity: CGFloat? = nil) {
        #if os(iOS)
        onMain {
            let generator = UIImpactFeedbackGenerator(style: .soft)
            generator.impactOccurred(intensity: intensity ?? LubaConfig.shared.hapticIntensity)
        }
        #endif
    }
    
    /// Success notification
    public static func success() {
        #if os(iOS)
        onMain {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
        #endif
    }
    
    /// Warning notification
    public static func warning() {
        #if os(iOS)
        onMain {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.warning)
        }
        #endif
    }
    
    /// Error notification
    public static func error() {
        #if os(iOS)
        onMain {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
        }
        #endif
    }
    
    /// Selection changed
    public static func selection() {
        #if os(iOS)
        onMain {
            let generator = UISelectionFeedbackGenerator()
            generator.selectionChanged()
        }
        #endif
    }
}
