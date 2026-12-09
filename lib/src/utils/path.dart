/// Path string helpers that stay platform-agnostic by treating `\` as a
/// separator too.
library;

/// The file name of [path], with no directory part.
String basename(String path) => path.replaceAll('\\', '/').split('/').last;

/// The lowercase extension of [path], including the leading dot, or an empty
/// string when it has none. A leading dot marks a dotfile, not an extension.
String extension(String path) {
  final name = basename(path);
  final dot = name.lastIndexOf('.');
  if (dot <= 0) return '';
  return name.substring(dot).toLowerCase();
}

/// Replaces the home-directory prefix in [path] with `~`.
String pathStyling(String path) {
  final p = path.replaceAll('\\', '/');
  final posix = RegExp(r'^/home/[^/]+(?=[/]|$)');
  final win = RegExp(r'^[a-zA-Z]:/(?:.*/)?Users/[^/]+', caseSensitive: false);
  for (final re in [posix, win]) {
    final m = re.firstMatch(p);
    if (m != null) return '~${p.substring(m.end)}';
  }
  return path;
}
