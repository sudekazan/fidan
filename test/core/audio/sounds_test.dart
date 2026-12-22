import 'package:fidan/core/audio/sound_director.dart';
import 'package:fidan/core/audio/sounds.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/features/timer/focus_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final lib = SoundLibrary.fromAssets([
    'assets/sounds/ambient/rain.m4a',
    'assets/sounds/ambient/cafe.mp3',
    'assets/sounds/ambient/.gitkeep',
    'assets/sounds/done/gong.caf',
    'assets/sounds/forest/birds.m4a',
    'assets/fonts/Nunito.ttf',
  ]);

  test('yalnızca dosyası olan sesler görünür', () {
    expect(lib.ambientSounds, [AmbientSound.rain, AmbientSound.cafe]);
    expect(lib.completionSounds, [2]);
    expect(lib.forestBirds, 'assets/sounds/forest/birds.m4a');
    expect(SoundLibrary.empty.ambientSounds, isEmpty);
  });

  LoopChoice? loop({
    FocusPhase phase = FocusPhase.focusing,
    String? ambient,
    bool isPro = false,
    bool forestTab = false,
    bool foreground = true,
    bool forestSounds = true,
  }) => desiredLoop(
    phase: phase,
    settings: AppSettings(ambientSound: ambient, forestSounds: forestSounds),
    isPro: isPro,
    library: lib,
    onForestTab: forestTab,
    foreground: foreground,
  );

  test('odakta seçili ses çalar; Pro sesi yalnızca Pro', () {
    expect(loop(ambient: 'rain')?.path, 'assets/sounds/ambient/rain.m4a');
    expect(loop(ambient: 'cafe'), isNull);
    expect(loop(ambient: 'cafe', isPro: true)?.path, contains('cafe'));
    expect(loop(ambient: 'waves', isPro: true), isNull);
    expect(loop(ambient: 'rain', foreground: false), isNull);
  });

  test('orman sesleri odak dışında, orman sekmesinde ve açıksa', () {
    final birds = loop(phase: FocusPhase.idle, forestTab: true);
    expect(birds?.volume, forestSoundsVolume);
    expect(loop(phase: FocusPhase.idle), isNull);
    expect(
      loop(phase: FocusPhase.idle, forestTab: true, forestSounds: false),
      isNull,
    );
    // Odak seansında orman sesi çalmaz.
    expect(loop(forestTab: true), isNull);
  });
}
