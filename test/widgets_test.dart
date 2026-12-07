import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nadeko_ui/nadeko_ui.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('SectionHeader shows its title and slots', (tester) async {
    await tester.pumpWidget(
      _host(
        const SectionHeader(
          title: 'Library',
          leading: Icon(Icons.music_note),
          trailing: Icon(Icons.more_horiz),
        ),
      ),
    );

    expect(find.text('Library'), findsOneWidget);
    expect(find.byIcon(Icons.music_note), findsOneWidget);
    expect(find.byIcon(Icons.more_horiz), findsOneWidget);
  });

  testWidgets('WindowControls forwards each button', (tester) async {
    var minimized = 0;
    var toggled = 0;
    var closed = 0;

    await tester.pumpWidget(
      _host(
        WindowControls(
          isMaximized: false,
          onMinimize: () => minimized++,
          onToggleMaximize: () => toggled++,
          onClose: () => closed++,
        ),
      ),
    );

    expect(find.byIcon(Icons.crop_square_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.minimize_rounded));
    await tester.tap(find.byIcon(Icons.crop_square_rounded));
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();

    expect(minimized, 1);
    expect(toggled, 1);
    expect(closed, 1);
  });

  testWidgets('WindowControls uses the restore icon when maximized', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        WindowControls(
          isMaximized: true,
          onMinimize: () {},
          onToggleMaximize: () {},
          onClose: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.filter_none_rounded), findsOneWidget);
  });

  testWidgets('AccountSwitcher shows the username and host', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      _host(
        AccountSwitcher(
          username: 'alice',
          host: 'music.example.com',
          onTap: () => tapped = true,
        ),
      ),
    );

    expect(find.text('alice'), findsOneWidget);
    expect(find.text('music.example.com'), findsOneWidget);

    await tester.tap(find.byType(AccountSwitcher));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('AccountSwitcher names the loopback host Local Session', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const AccountSwitcher(username: null, host: '127.0.0.1')),
    );

    expect(find.text('Local Session'), findsNWidgets(2));
  });
}
