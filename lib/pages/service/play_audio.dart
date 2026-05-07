import 'package:audioplayers/audioplayers.dart';

class Sound {
  static Future<void> playSfx({
    required String path,
    required bool enableSound,
  }) async {
    if (!enableSound) return;

    final player = AudioPlayer();
    await player.play(AssetSource(path));
  }
}
