import 'package:material_ui/material_ui.dart';

import 'data/sound_repository.dart';
import 'screens/home_screen.dart';
import 'services/player_service.dart';
import 'services/share_service.dart';

void main() {
  runApp(
    ViralSeslerApp(
      repository: AssetSoundRepository(),
      player: PlayerService(),
      shareService: ShareService(),
    ),
  );
}

class ViralSeslerApp extends StatelessWidget {
  const ViralSeslerApp({
    super.key,
    required this.repository,
    required this.player,
    required this.shareService,
  });

  final SoundRepository repository;
  final PlayerService player;
  final ShareService shareService;

  @override
  Widget build(BuildContext context) {
    // WhatsApp yeşiline yakın bir ana renk.
    const seed = Color(0xFF25D366);
    return MaterialApp(
      title: 'Viral Sesler',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: seed, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: seed,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: HomeScreen(
        repository: repository,
        player: player,
        shareService: shareService,
      ),
    );
  }
}
