/// Plain version data owned by the package. Apps convert to/from their model.
class VersionInfo {
  const VersionInfo({
    required this.version,
    required this.tagName,
    required this.downloadUrl,
    required this.releaseNotes,
    required this.publishedAt,
  });

  final String version;
  final String tagName;
  final String downloadUrl;
  final String releaseNotes;
  final String publishedAt;
}

abstract interface class UpdateBackend {
  /// Returns the newest release, or `null` when the check should be skipped.
  Future<VersionInfo?> fetchLatest({bool nightly = false});

  /// Returns the running build as `<version>+<build>`.
  Future<String> currentVersion();

  /// Returns the running version string without the build number.
  Future<String> currentVersionName();

  /// Downloads and installs [version]. Returns `true` on success.
  Future<bool> downloadAndInstall(
    VersionInfo version, {
    void Function(double progress)? onProgress,
  });
}
