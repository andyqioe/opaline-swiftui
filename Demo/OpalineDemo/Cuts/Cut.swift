import Foundation

/// A piece of opal that a person cuts and sets.
struct Cut: Identifiable, Equatable {
  let id = UUID()
  var name: String
  var weight_ct: Double
  var origin: String
  var is_set: Bool

  var note: String { "\(weight_ct.formatted(.number.precision(.fractionLength(2)))) ct, \(origin)" }

  static let ORIGINS = ["Queensland", "New South Wales", "South Australia", "Wollo", "Querétaro"]

  static let SAMPLES = [
    Cut(name: "Blue ridge 7", weight_ct: 4.2, origin: "Queensland", is_set: true),
    Cut(name: "Night vein 2", weight_ct: 2.85, origin: "New South Wales", is_set: false),
    Cut(name: "Coral line 11", weight_ct: 6.1, origin: "Wollo", is_set: false),
  ]
}
