/// App policy for the window lifecycle.
///
/// The service owns show/hide/focus/close mechanics; the app owns the two
/// decisions that differ per product.
abstract interface class WindowPolicy {
  /// When `true`, a close request hides the window instead of exiting.
  bool get retreatToTray;

  /// Called when a close request should actually end the app.
  Future<void> onCloseRequested();
}

/// A policy that always closes and never retreats.
class CloseWindowPolicy implements WindowPolicy {
  const CloseWindowPolicy(this._onClose);

  final Future<void> Function() _onClose;

  @override
  bool get retreatToTray => false;

  @override
  Future<void> onCloseRequested() => _onClose();
}
