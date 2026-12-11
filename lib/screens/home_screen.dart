import 'package:material_ui/material_ui.dart';

import '../data/sound_repository.dart';
import '../models/sound.dart';
import '../services/player_service.dart';
import '../services/share_service.dart';
import '../widgets/sound_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.player,
    required this.shareService,
  });

  final SoundRepository repository;
  final PlayerService player;
  final ShareService shareService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _allCategories = 'Tümü';

  late Future<List<Sound>> _soundsFuture;
  String _query = '';
  String _category = _allCategories;

  @override
  void initState() {
    super.initState();
    _soundsFuture = widget.repository.fetchSounds();
  }

  Future<void> _reload() async {
    setState(() => _soundsFuture = widget.repository.fetchSounds());
    await _soundsFuture;
  }

  Future<void> _share(Sound sound, Rect? origin) async {
    try {
      await widget.shareService.shareSound(sound, origin: origin);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ses paylaşılamadı: $e')));
    }
  }

  Future<void> _play(Sound sound) async {
    try {
      await widget.player.toggle(sound);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ses çalınamadı: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Viral Sesler')),
      body: FutureBuilder<List<Sound>>(
        future: _soundsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _Message(
              icon: Icons.wifi_off_rounded,
              text: 'Sesler yüklenemedi.',
              actionLabel: 'Tekrar dene',
              onAction: _reload,
            );
          }
          return _buildContent(snapshot.data ?? const []);
        },
      ),
    );
  }

  Widget _buildContent(List<Sound> sounds) {
    final categories = [
      _allCategories,
      ...{for (final s in sounds) s.category},
    ];
    final visible = sounds
        .where((s) => _category == _allCategories || s.category == _category)
        .where((s) => s.matches(_query))
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Ses ara',
              prefixIcon: Icon(Icons.search_rounded),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              for (final c in categories)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: c == _category,
                    onSelected: (_) => setState(() => _category = c),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _reload,
            child: visible.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 120),
                      _Message(
                        icon: Icons.search_off_rounded,
                        text: 'Ses bulunamadı.',
                      ),
                    ],
                  )
                : ValueListenableBuilder<String?>(
                    valueListenable: widget.player.playingId,
                    builder: (context, playingId, _) => ListView.builder(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: visible.length,
                      itemBuilder: (context, i) {
                        final sound = visible[i];
                        return SoundTile(
                          sound: sound,
                          isPlaying: sound.id == playingId,
                          onPlay: () => _play(sound),
                          onShare: (origin) => _share(sound, origin),
                        );
                      },
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
          if (actionLabel != null) ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
