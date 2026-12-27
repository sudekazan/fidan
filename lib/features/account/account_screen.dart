import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router.dart';
import '../../core/layout.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/cards.dart';
import '../../l10n/l10n.dart';
import '../profile/reset_data.dart';
import 'account_controller.dart';
import 'account_widgets.dart';

/// Hesap ve yedekleme (belge 10): ad, son yedekleme, Şimdi yedekle,
/// Çıkış yap, Hesabı sil.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final a = ref.watch(accountProvider);
    final ctrl = ref.read(accountProvider.notifier);

    void snack(String text) =>
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(text)));

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(title: Text(l10n.account)),
      body: ListView(
        padding: context.pagePadding(
          top: AppSpacing.screen,
          bottom: AppSpacing.screen,
        ),
        children: [
          if (!a.signedIn)
            AccountCard(onOpen: () {})
          else ...[
            _BackupCard(
              account: a,
              onBackup: () async {
                final ok = await ctrl.backup();
                if (context.mounted && ok) snack(l10n.backupDone);
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            FidanCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                minTileHeight: 64,
                minVerticalPadding: AppSpacing.m,
                leading: Icon(Icons.logout_rounded, color: c.primary),
                title: Text(
                  l10n.signOut,
                  style: AppTypography.body.copyWith(color: c.text),
                ),
                subtitle: Text(
                  l10n.signOutHint,
                  style: AppTypography.small.copyWith(color: c.textSecondary),
                ),
                onTap: a.busy ? null : () => _signOut(context, ref),
              ),
            ),
            const SizedBox(height: AppSpacing.cardGap),
            FidanCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                minTileHeight: 64,
                leading: Icon(Icons.delete_outline_rounded, color: c.error),
                title: Text(
                  l10n.deleteAccount,
                  style: AppTypography.body.copyWith(color: c.error),
                ),
                onTap: a.busy ? null : () => _delete(context, ref),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.signOutTitle),
        content: Text(l10n.signOutBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
    if (sure != true) return;
    await ref.read(accountProvider.notifier).signOut();
    if (context.mounted) context.go(AppRoutes.profile);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final deleteLocal = await showDialog<bool>(
      context: context,
      builder: (context) => const _DeleteAccountDialog(),
    );
    if (deleteLocal == null) return;
    final ok = await ref.read(accountProvider.notifier).deleteAccount();
    if (ok && deleteLocal) await resetLocalData(ref, l10n);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? l10n.accountDeleted : l10n.accountDeleteFailed),
      ),
    );
    if (ok) context.go(AppRoutes.profile);
  }
}

/// Hesap ve yedekleme durumu. Yedekleme kendiliğinden yapıldığı için düğme
/// sakin durur; yedeklenemezse öne çıkar.
class _BackupCard extends StatelessWidget {
  const _BackupCard({required this.account, required this.onBackup});

  final AccountState account;
  final VoidCallback onBackup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final a = account;
    final failed = a.failed && !a.busy;
    return FidanCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: c.primaryContainer,
                child: Icon(
                  failed ? Icons.cloud_off_outlined : Icons.cloud_done_outlined,
                  color: c.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.name ?? l10n.signedInWithApple,
                      style: AppTypography.titleMedium,
                    ),
                    Text(
                      a.busy
                          ? l10n.backingUp
                          : lastBackupText(context, a.lastBackupAt),
                      style: AppTypography.small.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          if (failed)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline_rounded, size: 20, color: c.error),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Text(
                    l10n.backupFailed,
                    style: AppTypography.body.copyWith(color: c.error),
                  ),
                ),
              ],
            )
          else
            Text(
              l10n.autoBackupHint,
              style: AppTypography.body.copyWith(color: c.textSecondary),
            ),
          const SizedBox(height: AppSpacing.l),
          FilledButton(
            style: failed
                ? null
                : FilledButton.styleFrom(
                    backgroundColor: c.primaryContainer,
                    foregroundColor: c.primary,
                    minimumSize: const Size.fromHeight(AppSpacing.minTouch),
                  ),
            onPressed: a.busy ? null : onBackup,
            child: Text(
              a.busy
                  ? l10n.backingUp
                  : failed
                  ? l10n.backupRetry
                  : l10n.backupNow,
            ),
          ),
        ],
      ),
    );
  }
}

/// Onay: sonuç "cihazdaki veriler de silinsin mi"; vazgeçilirse null.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  bool _local = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return AlertDialog(
      title: Text(l10n.deleteAccountTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.deleteAccountBody),
          const SizedBox(height: AppSpacing.m),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _local,
            onChanged: (v) => setState(() => _local = v ?? false),
            title: Text(l10n.deleteAccountLocal),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: c.error),
          onPressed: () => Navigator.pop(context, _local),
          child: Text(l10n.deleteAccount),
        ),
      ],
    );
  }
}
