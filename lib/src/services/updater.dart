import 'dart:async';

import '../interfaces/log_sink.dart';
import '../interfaces/update_backend.dart';

export '../interfaces/update_backend.dart';

/// Compares two dotted version strings.
///
/// Returns a positive number when [a] is newer, negative when older, and zero
/// when they are equivalent. Build metadata after `+` is ignored; a version
/// without a prerelease outranks the same version with one.
int compareVersions(String a, String b) {
  final left = _ParsedVersion.parse(a);
  final right = _ParsedVersion.parse(b);

  for (var i = 0; i < 3; i++) {
    final cmp = left.numbers[i].compareTo(right.numbers[i]);
    if (cmp != 0) return cmp;
  }

  if (left.prerelease == null && right.prerelease != null) return 1;
  if (left.prerelease != null && right.prerelease == null) return -1;

  final lp = left.prerelease;
  final rp = right.prerelease;
  if (lp != null && rp != null) {
    final lparts = lp.split('.');
    final rparts = rp.split('.');
    final length = lparts.length < rparts.length
        ? lparts.length
        : rparts.length;
    for (var i = 0; i < length; i++) {
      final ln = int.tryParse(lparts[i]);
      final rn = int.tryParse(rparts[i]);
      final cmp = (ln != null && rn != null)
          ? ln.compareTo(rn)
          : lparts[i].compareTo(rparts[i]);
      if (cmp != 0) return cmp;
    }
    return lparts.length.compareTo(rparts.length);
  }

  return 0;
}

class _ParsedVersion {
  _ParsedVersion(this.numbers, this.prerelease);

  final List<int> numbers;
  final String? prerelease;

  static _ParsedVersion parse(String raw) {
    var value = raw.trim();
    if (value.startsWith('v') || value.startsWith('V')) {
      value = value.substring(1);
    }

    final plus = value.indexOf('+');
    if (plus >= 0) value = value.substring(0, plus);

    String? prerelease;
    final dash = value.indexOf('-');
    if (dash >= 0) {
      prerelease = value.substring(dash + 1);
      value = value.substring(0, dash);
    }

    final parts = value.split('.');
    final numbers = List<int>.filled(3, 0);
    for (var i = 0; i < 3 && i < parts.length; i++) {
      numbers[i] = int.tryParse(parts[i]) ?? 0;
    }

    return _ParsedVersion(numbers, prerelease);
  }
}

/// Checks for and installs updates through the app's [UpdateBackend].
///
/// The package owns the comparison and the user-facing progress contract; the
/// app owns where releases come from and how an artifact is installed.
class Updater {
  Updater({required this.backend, this.log});

  final UpdateBackend backend;
  final LogSink? log;

  /// Returns the newest release when it is newer than the running build.
  Future<VersionInfo?> checkForUpdate({bool checkNightly = false}) async {
    try {
      final current = await backend.currentVersion();
      final shouldCheckNightly = current.contains('-') || checkNightly;

      final latest = await backend.fetchLatest(nightly: shouldCheckNightly);
      if (latest == null || latest.version.isEmpty) return null;

      if (compareVersions(latest.version, current) > 0) return latest;
      return null;
    } catch (e) {
      _log('Error checking for updates: $e', LogLevel.error);
      return null;
    }
  }

  /// Checks and, when an update exists, hands it to the backend to install.
  ///
  /// Returns `null` when the app is up to date or the platform cannot
  /// self-update, otherwise whatever the backend reports.
  Future<bool?> checkAndUpdate({
    void Function(double progress)? onProgress,
  }) async {
    final version = await checkForUpdate();
    if (version == null) return null;

    try {
      return await backend.downloadAndInstall(version, onProgress: onProgress);
    } catch (e) {
      _log('Error installing update: $e', LogLevel.error);
      return false;
    }
  }

  void _log(String message, LogLevel level) => log?.call(message, level);
}
