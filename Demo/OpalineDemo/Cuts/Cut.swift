import Foundation
import Observation

/// A piece of opal that a person cuts and sets.
@MainActor
@Observable
final class Cut: Identifiable {
  static let ORIGINS = ["Queensland", "New South Wales", "South Australia", "Wollo", "Querétaro"]

  let name: String
  let weight_ct: Double
  let origin: String
  var is_set: Bool

  init(name: String, weight_ct: Double, origin: String, is_set: Bool) {
    self.name = name
    self.weight_ct = weight_ct
    self.origin = origin
    self.is_set = is_set
  }

  var note: String { "\(weight_ct.formatted(.number.precision(.fractionLength(2)))) ct, \(origin)" }

  static func make_samples() -> [Cut] {
    [
      Cut(name: "Blue ridge 7", weight_ct: 4.2, origin: "Queensland", is_set: true),
      Cut(name: "Night vein 2", weight_ct: 2.85, origin: "Wollo", is_set: false),
      Cut(name: "Coral line 11", weight_ct: 6.1, origin: "Querétaro", is_set: false),
    ]
  }
}
