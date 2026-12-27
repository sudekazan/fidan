import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/sheet.dart';
import '../../l10n/l10n.dart';
import 'account_controller.dart';

/// "Son yedekleme: 22 Ara 14:05" ya da "Henüz yedeklenmedi".
String lastBackupText(BuildContext context, DateTime? at) {
  final l10n = context.l10n;
  if (at == null) return l10n.neverBackedUp;
  final locale = Localizations.localeOf(context).toLanguageTag();
  return l10n.lastBackup(DateFormat.MMMd(locale).add_Hm().format(at));
}

/// Apple ile giriş butonu (Apple'ın görünüm kuralı: siyah/beyaz, logo).
class AppleSignInButton extends ConsumerWidget {
  const AppleSignInButton({super.key, this.onSignedIn});

  final VoidCallback? onSignedIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final busy = ref.watch(accountProvider.select((s) => s.busy));
    final dark = Theme.of(context).brightness == Brightness.dark;
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: dark ? Colors.white : Colors.black,
        foregroundColor: dark ? Colors.black : Colors.white,
      ),
      onPressed: busy
          ? null
          : () async {
              final r = await ref.read(accountProvider.notifier).signIn();
              if (!context.mounted) return;
              if (r == SignInResult.failed) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(l10n.signInFailed)));
              } else if (r == SignInResult.signedIn) {
                onSignedIn?.call();
              }
            },
      icon: busy
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.apple, size: 22),
      label: Text(l10n.signInWithApple),
    );
  }
}

/// Profilin üstündeki hesap kartı.
class AccountCard extends ConsumerWidget {
  const AccountCard({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final a = ref.watch(accountProvider);
    if (!a.signedIn) {
      return FidanCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.accountBackupTitle, style: AppTypography.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.accountBackupBody,
              style: AppTypography.body.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: AppSpacing.l),
            const AppleSignInButton(),
          ],
        ),
      );
    }
    return FidanCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        minTileHeight: 64,
        leading: CircleAvatar(
          backgroundColor: c.primaryContainer,
          child: Icon(Icons.cloud_done_outlined, color: c.primary),
        ),
        title: Text(
          a.name ?? l10n.signedInWithApple,
          style: AppTypography.body.copyWith(
            color: c.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          a.busy ? l10n.backingUp : lastBackupText(context, a.lastBackupAt),
          style: AppTypography.small.copyWith(color: c.textSecondary),
        ),
        trailing: Icon(Icons.chevron_right_rounded, color: c.textSecondary),
        onTap: onOpen,
      ),
    );
  }
}

/// 3. tamamlanan seanstan sonra bir kez: "Çiftliğin kaybolmasın, yedekle."
Future<void> showSignInSuggestion(BuildContext context) {
  return showFidanSheet<void>(context, (context) {
    final l10n = context.l10n;
    final c = context.colors;
    return SheetBody(
      title: l10n.signInSuggestTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.accountBackupBody,
            style: AppTypography.body.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppleSignInButton(onSignedIn: () => Navigator.pop(context)),
          const SizedBox(height: AppSpacing.s),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.notNow),
          ),
        ],
      ),
    );
  });
}
