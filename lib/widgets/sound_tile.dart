import 'package:material_ui/material_ui.dart';

import '../models/sound.dart';

/// Listede tek bir ses satırı: çal/durdur, başlık, WhatsApp'a gönder.
class SoundTile extends StatelessWidget {
  const SoundTile({
    super.key,
    required this.sound,
    required this.isPlaying,
    required this.onPlay,
    required this.onShare,
  });

  final Sound sound;
  final bool isPlaying;
  final VoidCallback onPlay;
  final void Function(Rect? origin) onShare;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: IconButton.filledTonal(
          tooltip: isPlaying ? 'Durdur' : 'Dinle',
          icon: Icon(isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded),
          onPressed: onPlay,
        ),
        title: Text(sound.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(sound.category),
        trailing: Builder(
          // Builder, iPad'de paylaşım menüsünün konumunu bulmak için.
          builder: (buttonContext) => IconButton(
            tooltip: 'WhatsApp\'a gönder',
            icon: Icon(Icons.send_rounded, color: colors.primary),
            onPressed: () {
              final box = buttonContext.findRenderObject() as RenderBox?;
              final origin = box == null
                  ? null
                  : box.localToGlobal(Offset.zero) & box.size;
              onShare(origin);
            },
          ),
        ),
        onTap: onPlay,
      ),
    );
  }
}
