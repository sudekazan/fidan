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
            FidanCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    a.name ?? l10n.appleAccount,
                    style: AppTypography.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    a.busy
                        ? l10n.backingUp
                        : lastBackupText(context, a.lastBackupAt),
                    style: AppTypography.body.copyWith(color: c.textSecondary),
                  ),
                  if (a.failed && !a.busy) ...[
                    const SizedBox(height: AppSpacing.s),
                    Text(
                      l10n.backupFailed,
                      style: AppTypography.small.copyWith(color: c.error),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.l),
                  FilledButton(
                    onPressed: a.busy
                        ? null
                        : () async {
                            final ok = await ctrl.backup();
                            if (!context.mounted) return;
                            snack(ok ? l10n.backupDone : l10n.backupFailed);
                          },
                    child: Text(a.busy ? l10n.backingUp : l10n.backupNow),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FidanCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    minTileHeight: AppSpacing.minTouch,
                    title: Text(l10n.signOut),
                    subtitle: Text(
                      l10n.signOutHint,
                      style: AppTypography.small.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                    onTap: a.busy
                        ? null
                        : () async {
                            await ctrl.signOut();
                            if (context.mounted) context.go(AppRoutes.profile);
                          },
                  ),
                  Divider(height: 1, color: c.line),
                  ListTile(
                    minTileHeight: AppSpacing.minTouch,
                    title: Text(
                      l10n.deleteAccount,
                      style: TextStyle(color: c.error),
                    ),
                    onTap: a.busy ? null : () => _delete(context, ref),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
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
