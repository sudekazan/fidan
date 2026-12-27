import 'package:fidan/core/router.dart';
import 'package:fidan/core/theme/app_theme.dart';
import 'package:fidan/features/account/account_controller.dart';
import 'package:fidan/features/account/account_screen.dart';
import 'package:fidan/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAccount extends AccountController {
  _FakeAccount(this.initial);

  final AccountState initial;
  var backups = 0;
  var signedOut = false;

  @override
  AccountState build() => initial;

  @override
  Future<bool> backup() async {
    backups++;
    state = state.copyWith(failed: false);
    return true;
  }

  @override
  Future<void> signOut() async => signedOut = true;
}

void main() {
  Future<_FakeAccount> open(WidgetTester tester, AccountState state) async {
    final fake = _FakeAccount(state);
    final router = GoRouter(
      initialLocation: '/hesap',
      routes: [
        GoRoute(path: '/hesap', builder: (_, _) => const AccountScreen()),
        GoRoute(
          path: AppRoutes.profile,
          builder: (_, _) => const Text('profil'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [accountProvider.overrideWith(() => fake)],
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return fake;
  }

  testWidgets('ad yoksa Apple ile giriş yapıldığı yazar', (tester) async {
    await open(tester, const AccountState(signedIn: true));
    expect(find.text('Apple ile giriş yapıldı'), findsOneWidget);
    expect(
      find.text('Seansların ve çiftliğin kendiliğinden yedeklenir.'),
      findsOneWidget,
    );
  });

  testWidgets('yedeklenemezse Tekrar dene çıkar ve hata kalkar', (
    tester,
  ) async {
    final fake = await open(
      tester,
      const AccountState(signedIn: true, name: 'Sude', failed: true),
    );
    expect(find.text('Sude'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(fake.backups, 1);
    expect(find.byIcon(Icons.error_outline_rounded), findsNothing);
    expect(find.text('Şimdi yedekle'), findsOneWidget);
  });

  testWidgets('çıkış onay ister; vazgeçilirse oturum kalır', (tester) async {
    final fake = await open(tester, const AccountState(signedIn: true));
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    expect(find.text('Çıkış yapılsın mı?'), findsOneWidget);
    await tester.tap(find.text('İptal'));
    await tester.pumpAndSettle();
    expect(fake.signedOut, isFalse);

    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Çıkış yap'));
    await tester.pumpAndSettle();
    expect(fake.signedOut, isTrue);
    expect(find.text('profil'), findsOneWidget);
  });
}
