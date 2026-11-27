/// Modes supported by the PIN screen. Passed as `Get.arguments` when
/// navigating to `AppRoutes.pin`.
enum PinMode {
  /// First launch: enter a new PIN, then confirm it.
  create,

  /// App launch with an existing PIN: verify it to enter the app.
  verify,

  /// From Settings: verify the current PIN, enter a new one, then confirm it.
  change,
}
