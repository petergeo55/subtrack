import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/haptics.dart';
import '../../core/l10n_ext.dart';
import '../../core/theme/app_theme.dart';
import '../../providers.dart';
import '../../services/premium_service.dart';

/// Upgrade bottom sheet — shown whenever a premium gate is hit and from
/// Settings. Handles purchase, restore, pending and error states.
Future<void> showPremiumSheet(BuildContext context) {
  Haptics.tap();
  unawaited(
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(premiumServiceProvider).retryLookup(),
  );
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _PremiumSheet(),
  );
}

class _PremiumSheet extends ConsumerWidget {
  const _PremiumSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final premium = ref.watch(premiumServiceProvider);
    final scheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.workspace_premium_outlined,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.premiumTitle,
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.premiumPitch,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          _Feature(icon: Icons.all_inclusive, text: l10n.premiumFeatUnlimited),
          _Feature(
            icon: Icons.account_balance_wallet_outlined,
            text: l10n.premiumFeatBudget,
          ),
          _Feature(
            icon: Icons.insights_outlined,
            text: l10n.premiumFeatInsights,
          ),
          _Feature(
            icon: Icons.notifications_active_outlined,
            text: l10n.premiumFeatReminders,
          ),
          _Feature(icon: Icons.table_view_outlined, text: l10n.premiumFeatCsv),
          _Feature(icon: Icons.palette_outlined, text: l10n.premiumFeatIcons),
          const SizedBox(height: 24),
          if (premium.isPremium)
            Card(
              color: scheme.surfaceContainerHigh,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, color: context.appColors.success),
                    const SizedBox(width: 8),
                    Flexible(child: Text(l10n.premiumActive)),
                  ],
                ),
              ),
            )
          else ...[
            if (premium.paymentWaiting)
              Text(l10n.purchaseWaiting, textAlign: TextAlign.center)
            else if (premium.purchasePending)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: CircularProgressIndicator(
                    semanticsLabel: l10n.purchasePending,
                  ),
                ),
              )
            else
              FilledButton(
                style: FilledButton.styleFrom(
                  disabledForegroundColor: scheme.onSurfaceVariant,
                ),
                onPressed: premium.storeAvailable && premium.product != null
                    ? () {
                        Haptics.success();
                        ref.read(premiumServiceProvider).buy();
                      }
                    : null,
                child: Text(
                  premium.product != null
                      ? l10n.buyPremiumFor(premium.product!.price)
                      : l10n.storeUnavailable,
                  textAlign: TextAlign.center,
                ),
              ),
            TextButton(
              onPressed: premium.storeAvailable
                  ? () => ref.read(premiumServiceProvider).restore()
                  : null,
              child: Text(l10n.restorePurchases),
            ),
            if (premium.lastError case final message?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                  switch (message) {
                    BillingMessage.purchaseFailed => l10n.purchaseFailed,
                    BillingMessage.restoreNothing => l10n.restoreNothing,
                    BillingMessage.restoreFailed => l10n.restoreFailed,
                  },
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: scheme.error),
                  textAlign: TextAlign.center,
                ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}
