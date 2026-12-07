import 'package:flutter/widgets.dart';

/// A folder picker dialog supplied by the app.
abstract interface class FolderPicker {
  Future<String?> pick(BuildContext context, {String? startPath});
}

/// A folder picker that always returns `null`.
class NoopFolderPicker implements FolderPicker {
  const NoopFolderPicker();

  @override
  Future<String?> pick(BuildContext context, {String? startPath}) async => null;
}
