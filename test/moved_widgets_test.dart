import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nadeko_ui/nadeko_ui.dart';

import 'fakes/fake_io_service.dart';

class _TestVSync implements TickerProvider {
  const _TestVSync();

  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);
}

class _PickingIOService extends FakeIOService {
  _PickingIOService(this.result);

  final PickFileResult? result;

  @override
  Future<PickFileResult?> pickFile({List<String>? allowedExtensions}) async =>
      result;
}

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('ListButton renders its row and forwards presses', (
    tester,
  ) async {
    var pressed = 0;

    await tester.pumpWidget(
      _host(
        ListButton(
          title: 'Theme',
          subtitle: 'Appearance',
          icon: Icons.palette,
          label: 'Configure',
          onPressed: () => pressed++,
        ),
      ),
    );

    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);

    await tester.tap(find.text('Configure'));
    expect(pressed, 1);
  });

  testWidgets('ListChoice updates the notifier and resets', (tester) async {
    final value = ValueNotifier<String>('b');

    await tester.pumpWidget(
      _host(
        ListChoice<String>(
          title: 'Mode',
          subtitle: '',
          valueListenable: value,
          defaultValue: 'a',
          items: const <(String, String, IconData?)>[
            ('a', 'A', null),
            ('b', 'B', null),
          ],
        ),
      ),
    );

    expect(find.text('Mode'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    expect(value.value, 'a');
  });

  testWidgets('ListSwitch toggles and resets', (tester) async {
    final value = ValueNotifier<bool>(false);

    await tester.pumpWidget(
      _host(
        ListSwitch(
          title: 'Tray',
          subtitle: '',
          valueListenable: value,
          defaultValue: true,
        ),
      ),
    );

    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    expect(value.value, isTrue);
    expect(find.byIcon(Icons.arrow_back), findsNothing);

    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(value.value, isFalse);
  });

  testWidgets('ListDropdown resets to its default value', (tester) async {
    final value = ValueNotifier<String>('b');

    await tester.pumpWidget(
      _host(
        ListDropdown(
          title: 'Quality',
          subtitle: '',
          valueListenable: value,
          defaultValue: 'a',
          items: const [
            DropdownMenuItem(value: 'a', child: Text('A')),
            DropdownMenuItem(value: 'b', child: Text('B')),
          ],
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    expect(value.value, 'a');
  });

  testWidgets('SpinBox steps the value within its bounds', (tester) async {
    final value = ValueNotifier<int>(5);

    await tester.pumpWidget(
      _host(
        SpinBox<int>(
          title: 'Retries',
          subtitle: '',
          valueListenable: value,
          min: 0,
          max: 6,
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(value.value, 6);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(value.value, 6);

    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    expect(value.value, 5);
  });

  testWidgets('PasswordTextField toggles the obscured state', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_host(PasswordTextField(controller: controller)));

    expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_off));
    await tester.pump();
    expect(find.byIcon(Icons.visibility), findsOneWidget);
  });

  testWidgets('ShimmerWidget builds with the supplied controller', (
    tester,
  ) async {
    final controller = AnimationController(
      vsync: const _TestVSync(),
      duration: const Duration(milliseconds: 500),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _host(ShimmerWidget(height: 40, controller: controller)),
    );

    expect(find.byType(ShimmerWidget), findsOneWidget);
  });

  testWidgets('EmptyState shows its message, detail, and action', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        EmptyState(
          icon: Icons.inbox,
          message: 'Nothing here',
          detail: 'Add a file to get started',
          action: TextButton(onPressed: () {}, child: const Text('Add')),
        ),
      ),
    );

    expect(find.byIcon(Icons.inbox), findsOneWidget);
    expect(find.text('Nothing here'), findsOneWidget);
    expect(find.text('Add a file to get started'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
  });

  testWidgets('ScrollableEmptyState keeps its child in a scroll view', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SizedBox(
          height: 200,
          child: ScrollableEmptyState(
            child: SizedBox(height: 400, child: const Text('Centered')),
          ),
        ),
      ),
    );

    expect(find.text('Centered'), findsOneWidget);
  });

  testWidgets('Sheet renders its header and body', (tester) async {
    await tester.pumpWidget(
      _host(const Sheet(header: Text('Header'), body: Text('Body'))),
    );

    expect(find.text('Header'), findsOneWidget);
    expect(find.text('Body'), findsOneWidget);
    expect(find.byType(GesturePill), findsOneWidget);
  });

  testWidgets('SheetActionItem forwards taps', (tester) async {
    var tapped = 0;

    await tester.pumpWidget(
      _host(
        SheetActionItem(
          icon: Icons.share,
          label: 'Share',
          onTap: () => tapped++,
        ),
      ),
    );

    await tester.tap(find.text('Share'));
    expect(tapped, 1);
  });

  testWidgets('AlphabetIndexScroller renders one entry per letter', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _host(
        SizedBox(
          height: 240,
          child: AlphabetIndexScroller<String>(
            scrollController: controller,
            items: const ['Alpha', 'Beta', 'Charlie'],
            labelSelector: (item) => item,
            itemExtent: 48,
          ),
        ),
      ),
    );

    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
  });

  testWidgets('ColorPickerDialog returns the selected color', (tester) async {
    Color? picked;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                picked = await showDialog<Color>(
                  context: context,
                  builder: (_) =>
                      const ColorPickerDialog(initial: Colors.redAccent),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Pick a color'), findsOneWidget);

    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(picked, Colors.redAccent);
  });

  testWidgets('LanguagePickerDialog returns the chosen code', (tester) async {
    String? picked;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                picked = await LanguagePickerDialog.show(
                  context,
                  languages: const [
                    LanguageOption(
                      code: 'eng',
                      label: 'English',
                      nativeName: 'English',
                    ),
                  ],
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Select Language'), findsOneWidget);

    await tester.tap(find.byType(ListTile));
    await tester.pumpAndSettle();
    expect(picked, 'eng');
  });

  testWidgets('MediaUploader picks a file and uploads it', (tester) async {
    final io = _PickingIOService(
      const PickFileResult(name: 'song.mp3', path: '/music/song.mp3'),
    );
    UploadedMediaFile? uploaded;
    var uploads = 0;

    await tester.pumpWidget(
      _host(
        MediaUploader(
          io: io,
          limit: 1,
          onUpload: (file) async {
            uploads++;
            uploaded = file;
            return const UploadMediaResult(success: true);
          },
        ),
      ),
    );

    expect(find.text('Choose File'), findsOneWidget);

    await tester.tap(find.text('Choose File'));
    await tester.pumpAndSettle();

    expect(uploads, 1);
    expect(uploaded?.name, 'song.mp3');
  });
}
