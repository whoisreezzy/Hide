//
//  ScreenLock.swift
//  Hide
//

import Combine
import CoreGraphics
import Foundation

/// A namespace for observing whether the screen is locked.
enum ScreenLock {
    /// A publisher that emits whether the screen is locked, starting
    /// with the current state.
    static var isLockedPublisher: some Publisher<Bool, Never> {
        let center = DistributedNotificationCenter.default()
        let session = CGSessionCopyCurrentDictionary() as? [String: Any]
        return Publishers.Merge(
            center.publisher(for: Notification.Name("com.apple.screenIsLocked")).map { _ in true },
            center.publisher(for: Notification.Name("com.apple.screenIsUnlocked")).map { _ in false }
        )
        .prepend(session?["CGSSessionScreenIsLocked"] as? Bool ?? false)
        .removeDuplicates()
    }

    /// Returns a publisher that repeatedly emits on the given interval,
    /// except while the screen is locked.
    static func timerWhileUnlocked(every interval: TimeInterval) -> some Publisher<Void, Never> {
        isLockedPublisher
            .map { isLocked -> AnyPublisher<Void, Never> in
                if isLocked {
                    return Empty().eraseToAnyPublisher()
                }
                return Timer.publish(every: interval, on: .main, in: .default)
                    .autoconnect()
                    .map { _ in () }
                    .eraseToAnyPublisher()
            }
            .switchToLatest()
    }
}
