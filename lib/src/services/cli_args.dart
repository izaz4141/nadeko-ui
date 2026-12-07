import 'dart:async';

import 'package:package_info_plus/package_info_plus.dart';

import 'io/io_service.dart';

/// Decides whether a command-line argument names a file this app opens.
typedef TargetPredicate = bool Function(String path);

/// What the process was asked to do on the command line.
sealed class CliAction {
  const CliAction(this.io);

  final IOService io;

  /// Carries out the command. Returns normally if the app should keep starting;
  /// commands that print and exit never come back.
  Future<void> run() async {}
}

class ShowVersion extends CliAction {
  const ShowVersion(super.io, {required this.appName});

  final String appName;

  @override
  Future<void> run() async {
    final info = await PackageInfo.fromPlatform();
    io.writeLine('$appName ${info.version}+${info.buildNumber}');
    io.exit(0);
  }
}

class ShowHelp extends CliAction {
  const ShowHelp(super.io, {required this.usage});

  final String usage;

  @override
  Future<void> run() async {
    io.writeLine(usage);
    io.exit(0);
  }
}

/// Open the files the desktop environment handed us, either as local paths or
/// as `file://` URIs.
class OpenTarget extends CliAction {
  const OpenTarget(super.io, this.targets);

  final List<String> targets;
}

class RunNormally extends CliAction {
  const RunNormally(super.io);
}

/// Interprets the command line the OS handed to this process.
///
/// [isTarget] is the app's file-type policy. Only call this where a real
/// filesystem exists, since confirming a local path goes through [IOService].
Future<CliAction> parseCliArgs(
  List<String> args,
  IOService io, {
  required String appName,
  required String usage,
  required TargetPredicate isTarget,
}) async {
  for (final arg in args) {
    switch (arg) {
      case '--version':
      case '-v':
        return ShowVersion(io, appName: appName);
      case '--help':
      case '-h':
        return ShowHelp(io, usage: usage);
    }
  }

  final targets = await _openTargets(args, io, isTarget);
  if (targets.isNotEmpty) {
    return OpenTarget(io, targets);
  }

  return RunNormally(io);
}

Future<List<String>> _openTargets(
  List<String> args,
  IOService io,
  TargetPredicate isTarget,
) async {
  final targets = <String>[];
  for (final arg in args) {
    final target = _normalizeTarget(arg);
    if (target == null) continue;
    if (!isTarget(target)) continue;
    // Skipping a path that is not really there keeps a stale file association
    // from opening an error dialog.
    if (!await io.fileExists(target)) continue;
    targets.add(target);
  }
  return targets;
}

/// Turns a `file://` URI into a path, leaving anything else untouched.
String? _normalizeTarget(String arg) {
  if (arg.isEmpty) return null;

  if (arg.toLowerCase().startsWith('file://')) {
    try {
      return Uri.parse(arg).toFilePath();
    } on FormatException {
      return null;
    }
  }

  return arg;
}

/// Carries open targets from the OS into the widget tree.
///
/// A forwarded target can arrive before the UI is listening, while the primary
/// process is still starting up, so buffering here is what keeps it from being
/// dropped.
class OpenTargetService {
  OpenTargetService._();

  static final OpenTargetService instance = OpenTargetService._();

  // Deliberately not broadcast: a single subscription stream buffers events
  // until the app listens, which is exactly the late subscriber case.
  final _controller = StreamController<List<String>>();

  List<String>? _startupTargets;

  Stream<List<String>> get targets => _controller.stream;

  void setStartupTargets(List<String> targets) {
    if (targets.isEmpty) return;
    _startupTargets = targets;
  }

  /// Returns and clears the command line targets, if any.
  List<String>? takeStartupTargets() {
    final targets = _startupTargets;
    _startupTargets = null;
    return targets;
  }

  /// Records targets handed over by a second instance.
  void deliver(List<String> targets) {
    if (targets.isEmpty) return;
    _controller.add(targets);
  }
}
