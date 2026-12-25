// The tilt of the device moves the light on the opal, as when a person turns a stone in the hand.

import CoreMotion
import Observation
import UIKit

@MainActor
@Observable
final class Tilt {
  static let SHARED = Tilt()
  /// Largest tilt of the light on each axis.
  static let RANGE = 0.34

  /// Tilt of the light on the x axis and the y axis. It does not change while the device is at rest.
  private(set) var angle = SIMD2<Double>.zero

  private static let _REST_PULL = SIMD2(0, -0.7)  // Gravity on the screen when a person holds the device at 45 degrees.
  private static let _SHARE = 0.15                // Part of the remaining distance for each update.
  private static let _REST_GAP = 0.006            // The light stops at this distance. A hand is never fully still.

  @ObservationIgnored private let _motion = CMMotionManager()
  @ObservationIgnored private var _watcher_count = 0

  /// The sensor runs while one or more stones are visible.
  func add_watcher() {
    _watcher_count += 1
    guard _watcher_count == 1, _motion.isDeviceMotionAvailable else { return }
    _motion.deviceMotionUpdateInterval = 1 / 60
    _motion.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
      guard let gravity = motion?.gravity else { return }
      let pull = SIMD2(gravity.x, gravity.y)
      MainActor.assumeIsolated { self?._follow_pull(pull) }
    }
  }

  func remove_watcher() {
    _watcher_count -= 1
    if _watcher_count == 0 { _motion.stopDeviceMotionUpdates() }
  }

  private func _follow_pull(_ pull: SIMD2<Double>) {
    let limit = SIMD2(repeating: Self.RANGE)
    let target = (_turn_pull(pull) - Self._REST_PULL).clamped(lowerBound: -limit, upperBound: limit)
    let gap = target - angle
    guard (gap * gap).sum() > Self._REST_GAP * Self._REST_GAP else { return }
    angle += gap * Self._SHARE
  }

  /// Turns the direction of gravity from the axes of the device to the axes of the screen.
  private func _turn_pull(_ pull: SIMD2<Double>) -> SIMD2<Double> {
    let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
    switch scene?.effectiveGeometry.interfaceOrientation {
    case .landscapeLeft: return SIMD2(pull.y, -pull.x)
    case .landscapeRight: return SIMD2(-pull.y, pull.x)
    case .portraitUpsideDown: return -pull
    default: return pull
    }
  }
}
