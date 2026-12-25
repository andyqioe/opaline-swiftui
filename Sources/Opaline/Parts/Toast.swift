import SwiftUI

/// A short message that goes away. It can have one action, for example “Undo”.
public struct ToastMessage: Identifiable {
  public let id = UUID()
  let text: String
  let action_label: LocalizedStringKey?
  let run_action: () -> Void

  public init(_ text: String) {
    self.text = text
    action_label = nil
    run_action = {}
  }

  public init(_ text: String, action_label: LocalizedStringKey, run_action: @escaping () -> Void) {
    self.text = text
    self.action_label = action_label
    self.run_action = run_action
  }
}

extension View {
  /// Shows the message on a capsule of glass at the bottom of this view, for 8 seconds.
  public func toast(_ message: Binding<ToastMessage?>) -> some View {
    modifier(ToastLayer(message: message))
  }
}

private struct ToastLayer: ViewModifier {
  @Binding var message: ToastMessage?
  private static let _TIME = Duration.seconds(8)

  func body(content: Content) -> some View {
    content
      .overlay(alignment: .bottom) {
        if let message { _show_message(message) }
      }
      .animation(.snappy, value: message?.id)
      .task(id: message?.id) { await _hide_later() }
  }

  private func _show_message(_ shown: ToastMessage) -> some View {
    HStack(spacing: Space.CONTROL) {
      Text(shown.text)
      if let action_label = shown.action_label {
        Button(action_label) {
          shown.run_action()
          message = nil
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
      }
    }
    .type_style(.LABEL)
    .padding(.vertical, Space.LABEL)
    .padding(.leading, Space.PANE)
    .padding(.trailing, shown.action_label == nil ? Space.PANE : Space.LABEL)
    .frame(minHeight: 52)
    .glassEffect(.regular.tint(Palette.GLASS), in: .capsule)
    .padding(Space.FIELD)
    .transition(.move(edge: .bottom).combined(with: .opacity))
  }

  private func _hide_later() async {
    guard let shown = message else { return }
    AccessibilityNotification.Announcement(shown.text).post()
    try? await Task.sleep(for: Self._TIME)
    // A new message stops this task and starts its own.
    if !Task.isCancelled { message = nil }
  }
}
