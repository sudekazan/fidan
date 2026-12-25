import 'dart:io';

import 'package:drift/native.dart';
import 'package:fidan/core/live_activity/live_activity.dart';
import 'package:fidan/core/notifications/notifications.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/features/farm/farm_outlook.dart';
import 'package:fidan/features/timer/focus_controller.dart';
import 'package:fidan/features/timer/focus_timer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_notifications.dart';

class FakeLive implements LiveActivityChannel {
  final calls = <String>[];
  LiveContent? last;
  Duration? dismissAfter;

  @override
  Future<void> start(LiveContent c) async {
    calls.add('start');
    last = c;
  }

  @override
  Future<void> update(LiveContent c) async {
    calls.add('update');
    last = c;
  }

  @override
  Future<void> end({
    LiveContent? last,
    Duration dismissAfter = Duration.zero,
  }) async {
    calls.add('end');
    this.last = last;
    this.dismissAfter = dismissAfter;
  }
}

void main() {
  late DateTime now;
  late AppDatabase db;
  late FakeLive live;

  setUp(() {
    now = DateTime(2026, 12, 21, 10);
    db = AppDatabase(NativeDatabase.memory());
    live = FakeLive();
  });
  tearDown(() => db.close());

  Future<ProviderContainer> make() async {
    SharedPreferences.setMockInitialValues({'localeCode': 'en'});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        focusNotificationsProvider.overrideWithValue(FakeNotifications()),
        liveActivityChannelProvider.overrideWithValue(live),
      ],
    );
    addTearDown(c.dispose);
    // Uygulamadaki gibi sürekli dinlenir; yoksa çiftlik akışı duraklar.
    c.listen(liveActivitySyncProvider, (_, _) {});
    return c;
  }

  /// Çiftlik veritabanından okununca kart da güncellenir.
  Future<void> flush() =>
      Future<void>.delayed(const Duration(milliseconds: 60));

  test('odak başlar: bitiş zamanı, aşama ve metinler', () async {
    final c = await make();
    final ctrl = c.read(focusControllerProvider.notifier);
    await flush();
    await ctrl.start();
    await flush();
    expect(live.calls, ['start']);
    final l = live.last!;
    expect(l.kind, 'focus');
    expect(l.end, now.add(const Duration(minutes: 25)));
    expect(l.title, 'Focusing');
    expect(l.detail, 'Focusing · Focus 1 of 4');
    expect(l.image, 'farm_wheat');
    expect(l.subtitle, 'Ready at the end: Wheat · Fidan');
  });

  test(
    'arama: duraklayınca donmuş süre; bitince 5 dk "Harvest time!"',
    () async {
      final c = await make();
      final ctrl = c.read(focusControllerProvider.notifier);
      await ctrl.start();
      now = now.add(const Duration(minutes: 10));
      await ctrl.onCallStarted();
      await flush();
      expect(live.calls.last, 'update');
      expect(live.last!.paused, isTrue);
      expect(live.last!.frozenClock, '15:00');
      await ctrl.onCallEnded(inForeground: true);
      now = now.add(const Duration(minutes: 15));
      await ctrl.tick();
      await flush();
      expect(live.calls.last, 'end');
      expect(live.last!.title, 'Harvest time!');
      expect(live.last!.detail, 'Wheat');
      expect(live.last!.image, 'farm_wheat');
      expect(live.dismissAfter, const Duration(minutes: 5));
    },
  );

  test('vazgeçince kart hemen kapanır', () async {
    final c = await make();
    final ctrl = c.read(focusControllerProvider.notifier);
    await flush();
    await ctrl.start();
    await ctrl.wither(WitherReason.gaveUp);
    await flush();
    expect(live.calls, ['start', 'end']);
    expect(live.last, isNull);
    expect(live.dismissAfter, Duration.zero);
  });

  test('her ürünün kart görseli eklentide var', () {
    for (final p in [null, ...FarmProduct.values]) {
      final name = liveFarmImage(p);
      final file = File(
        'ios/FidanLiveActivity/Assets.xcassets/$name.imageset/$name.png',
      );
      expect(file.existsSync(), isTrue, reason: name);
    }
  });
}
