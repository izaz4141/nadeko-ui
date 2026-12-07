/// The extensions and display metadata an app wants registered.
abstract interface class FileTypeRegistry {
  /// Lower-case extensions without a leading dot.
  List<String> get extensions;

  /// Human-readable description used by the OS association entry.
  String get description;

  /// ProgID / identifier used by the Windows association.
  String get progId;
}
