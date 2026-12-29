import 'package:audio_session/audio_session.dart';
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

/// Odak sırasında çalan arka plan sesleri (belge, karar 9).
/// Yağmur ve orman ücretsiz, diğer 6 ses Pro.
enum AmbientSound {
  rain('rain'),
  forest('forest'),
  cafe('cafe', pro: true),
  waves('waves', pro: true),
  fireplace('fireplace', pro: true),
  wind('wind', pro: true),
  brownNoise('brown_noise', pro: true),
  nightInsects('night_insects', pro: true);

  const AmbientSound(this.id, {this.pro = false});
  final String id;
  final bool pro;

  static AmbientSound? byId(String? id) =>
      values.where((s) => s.id == id).firstOrNull;
}

/// Bitiş sesleri; ayardaki sıra numarası (0–2) bu listedeki yerdir.
const completionSoundIds = ['chimes', 'bird', 'gong'];

/// Çiftlik sekmesindeki kuş sesi.
const forestBirdsId = 'birds';

/// Uygulamaya eklenmiş ses dosyaları. Dosyası olmayan ses gösterilmez.
class SoundLibrary {
  const SoundLibrary(this._paths);

  /// "klasör/kimlik" → varlık yolu.
  final Map<String, String> _paths;

  static const empty = SoundLibrary({});

  static final _pattern = RegExp(
    r'^assets/sounds/(ambient|done|forest)/([a-z_]+)\.(m4a|mp3|wav|caf)$',
  );

  factory SoundLibrary.fromAssets(Iterable<String> assets) => SoundLibrary({
    for (final a in assets)
      if (_pattern.firstMatch(a) case final m?) '${m[1]}/${m[2]}': a,
  });

  String? ambient(AmbientSound s) => _paths['ambient/${s.id}'];
  String? completion(int index) =>
      index < 0 || index >= completionSoundIds.length
      ? null
      : _paths['done/${completionSoundIds[index]}'];
  String? get forestBirds => _paths['forest/$forestBirdsId'];

  List<AmbientSound> get ambientSounds => [
    for (final s in AmbientSound.values)
      if (ambient(s) != null) s,
  ];

  /// Hangi bitiş sesleri var (sıra numaraları).
  List<int> get completionSounds => [
    for (var i = 0; i < completionSoundIds.length; i++)
      if (completion(i) != null) i,
  ];
}

final soundLibraryProvider = FutureProvider<SoundLibrary>((ref) async {
  try {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    return SoundLibrary.fromAssets(manifest.listAssets());
  } catch (_) {
    return SoundLibrary.empty;
  }
});

/// Ses çalma (testte sahtesiyle değiştirilir).
abstract class SoundPlayer {
  /// Döngü sesi başlatır; aynısı çalıyorsa dokunmaz.
  Future<void> loop(String path, {double volume = 1});
  Future<void> stopLoop();

  /// Kısa ses bir kez.
  Future<void> once(String path);
}

/// just_audio ile. Ses oturumu "ambient": sessiz modda ses çıkmaz, müzik
/// kesilmez, sesler müzikle birlikte çalar (belge: sessiz modda ses yok).
class JustAudioSoundPlayer implements SoundPlayer {
  AudioPlayer? _loop;
  AudioPlayer? _once;
  String? _loopPath;
  Future<void>? _session;

  Future<void> _configure() => _session ??= () async {
    final session = await AudioSession.instance;
    await session.configure(
      const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.ambient,
        avAudioSessionCategoryOptions:
            AVAudioSessionCategoryOptions.mixWithOthers,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.sonification,
          usage: AndroidAudioUsage.media,
        ),
        androidAudioFocusGainType:
            AndroidAudioFocusGainType.gainTransientMayDuck,
      ),
    );
  }();

  @override
  Future<void> loop(String path, {double volume = 1}) async {
    if (_loopPath == path) {
      await _loop?.setVolume(volume);
      return;
    }
    try {
      await _configure();
      final p = _loop ??= AudioPlayer();
      _loopPath = path;
      await p.setAsset(path);
      await p.setLoopMode(LoopMode.one);
      await p.setVolume(volume);
      // play() döngü bitene kadar beklediği için beklenmez.
      p.play().ignore();
    } catch (_) {
      _loopPath = null;
    }
  }

  @override
  Future<void> stopLoop() async {
    _loopPath = null;
    try {
      await _loop?.stop();
    } catch (_) {
      // Bilerek yutulur: ses isteğe bağlı, durmaması seansı etkilemesin.
    }
  }

  @override
  Future<void> once(String path) async {
    try {
      await _configure();
      final p = _once ??= AudioPlayer();
      await p.setAsset(path);
      p.play().ignore();
    } catch (_) {
      // Bilerek yutulur: çalmayan bitiş sesi seansın sonucunu engellemesin.
    }
  }
}

final soundPlayerProvider = Provider<SoundPlayer>(
  (ref) => JustAudioSoundPlayer(),
);
