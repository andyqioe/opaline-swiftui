import CoreGraphics

/// Distances. The name tells where to use the value.
public enum Space {
  /// Between an icon and its text.
  public static let ICON: CGFloat = 4
  /// Between a label and its control.
  public static let LABEL: CGFloat = 8
  /// Between controls in one row.
  public static let CONTROL: CGFloat = 12
  /// Between fields. Also the side margin of a screen on a phone.
  public static let FIELD: CGFloat = 16
  /// Between panes. Also the padding of a pane.
  public static let PANE: CGFloat = 24
  /// Between groups in a pane.
  public static let GROUP: CGFloat = 32
}

/// Corner radii.
public enum Radius {
  /// The corners of a pane.
  public static let PANE: CGFloat = 28
}
