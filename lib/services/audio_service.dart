import 'package:audioplayers/audioplayers.dart';

class AudioService {
  final AudioPlayer _player = AudioPlayer();

  // 🔥 Convert ANY MIDI note into octave 4 range (60–71)
  int normalizeToOctave4(int midi) {
    while (midi < 60) midi += 12;
    while (midi > 71) midi -= 12;
    return midi;
  }

  String? _midiToAsset(int midi) {
    midi = normalizeToOctave4(midi);

    const map = {
      60: 'C4',
      61: 'Cs4',
      62: 'D4',
      63: 'Ds4',
      64: 'E4',
      65: 'F4',
      66: 'Fs4',
      67: 'G4',
      68: 'Gs4',
      69: 'A4',
      70: 'As4',
      71: 'B4',
    };

    final name = map[midi];
    if (name == null) return null;
    return 'notes/$name.mp3';
  }

  Future<void> playMidi(int midi) async {
    final asset = _midiToAsset(midi);
    if (asset == null) return;

    // Try to stop then play again so key feels responsive.
    // On web this can throw an AbortError if a play() promise is interrupted;
    // catch and ignore that to avoid crashing the UI.
    try {
      await _player.stop();
    } catch (e) {
      // ignore stop errors
    }

    try {
      await _player.play(AssetSource(asset));
    } catch (e) {
      final s = e.toString();
      if (s.contains('AbortError')) {
        // swallow AbortError coming from browser audio interruption
        return;
      }
      // rethrow other errors so they can be handled upstream
      rethrow;
    }
  }

  Future<void> playSequence(List<int> midis,
      {int delayMs = 450}) async {
    for (final midi in midis) {
      await playMidi(midi);
      await Future.delayed(Duration(milliseconds: delayMs));
    }
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
