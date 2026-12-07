import 'package:flutter_test/flutter_test.dart';
import 'package:nadeko_ui/nadeko_ui.dart';

class _RetreatPolicy implements WindowPolicy {
  bool closed = false;

  @override
  bool get retreatToTray => true;

  @override
  Future<void> onCloseRequested() async {
    closed = true;
  }
}

void main() {
  test('CloseWindowPolicy never retreats and forwards the close', () async {
    var closed = false;
    final policy = CloseWindowPolicy(() async => closed = true);

    expect(policy.retreatToTray, isFalse);

    await policy.onCloseRequested();
    expect(closed, isTrue);
  });

  test('a retreating policy keeps the app alive on close', () async {
    final policy = _RetreatPolicy();

    expect(policy.retreatToTray, isTrue);
    expect(policy.closed, isFalse);
  });
}
