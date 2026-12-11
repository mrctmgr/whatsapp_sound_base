import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:viral_sesler/data/sound_repository.dart';
import 'package:viral_sesler/models/sound.dart';
import 'package:viral_sesler/screens/home_screen.dart';
import 'package:viral_sesler/services/player_service.dart';
import 'package:viral_sesler/services/share_service.dart';

class FakeRepository implements SoundRepository {
  @override
  Future<List<Sound>> fetchSounds() async => const [
    Sound(id: 'a', title: 'Alkış', category: 'Efekt', asset: 'a.mp3'),
    Sound(
      id: 'b',
      title: 'Dramatik An',
      category: 'Dram',
      asset: 'b.mp3',
      tags: ['gerilim'],
    ),
  ];
}

class FakePlayer implements PlayerService {
  final played = <String>[];
  @override
  final ValueNotifier<String?> playingId = ValueNotifier(null);
  @override
  Future<void> toggle(Sound sound) async {
    played.add(sound.id);
    playingId.value = playingId.value == sound.id ? null : sound.id;
  }

  @override
  Future<void> stop() async => playingId.value = null;
  @override
  Future<void> dispose() async {}
}

void main() {
  Widget app(FakePlayer player) => MaterialApp(
    home: HomeScreen(
      repository: FakeRepository(),
      player: player,
      shareService: ShareService(),
    ),
  );

  testWidgets('sesleri listeler, arar ve kategoriye göre süzer', (
    tester,
  ) async {
    await tester.pumpWidget(app(FakePlayer()));
    await tester.pumpAndSettle();
    expect(find.text('Alkış'), findsOneWidget);
    expect(find.text('Dramatik An'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'ALKIS');
    await tester.pump();
    expect(find.text('Alkış'), findsOneWidget);
    expect(find.text('Dramatik An'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Dram'));
    await tester.pump();
    expect(find.text('Alkış'), findsNothing);
    expect(find.text('Dramatik An'), findsOneWidget);
  });

  testWidgets('dinle düğmesi sesi çalar ve durdur ikonunu gösterir', (
    tester,
  ) async {
    final player = FakePlayer();
    await tester.pumpWidget(app(player));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Dinle').first);
    await tester.pump();
    expect(player.played, ['a']);
    expect(find.byTooltip('Durdur'), findsOneWidget);
  });

  test('Türkçe harf duyarsız arama ve etiket araması', () {
    const s = Sound(
      id: 'x',
      title: 'İğne Düştü',
      category: 'Komik',
      asset: 'x.mp3',
      tags: ['şaka'],
    );
    expect(s.matches('igne'), isTrue);
    expect(s.matches('SAKA'), isTrue);
    expect(s.matches('alkış'), isFalse);
    expect(s.extension, 'mp3');
  });
}
