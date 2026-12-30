import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../core/l10n_ext.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/money.dart';
import '../../domain/logic/renewal_calc.dart';
import '../../domain/models/subscription.dart';
import '../../providers.dart';
import '../widgets/common.dart';
import 'add_edit_screen.dart';
import 'details_screen.dart';

enum _SortBy { name, price, renewal }

final _searchProvider = StateProvider<String>((_) => '');
final _filterProvider = StateProvider<SubStatus?>((_) => SubStatus.active);
final _sortProvider = StateProvider<_SortBy>((_) => _SortBy.renewal);

class SubscriptionsScreen extends ConsumerWidget {
  const SubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final subsAsync = ref.watch(subscriptionsProvider);
    final query = ref.watch(_searchProvider);
    final filter = ref.watch(_filterProvider);
    final sort = ref.watch(_sortProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSubscriptions)),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add-subscription-fab',
        onPressed: () => AddEditScreen.push(context),
        tooltip: l10n.addSubscription,
        child: const Icon(Icons.add, size: 28),
      ),
      body: subsAsync.when(
        loading: () => ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            SkeletonCard(),
            SizedBox(height: 12),
            SkeletonCard(),
          ],
        ),
        error: (e, _) => EmptyState(
          icon: Icons.error_outline,
          title: l10n.genericError,
          body: l10n.loadFailed,
        ),
        data: (all) {
          var list = all
              .where((s) => filter == null || s.status == filter)
              .toList();
          if (query.trim().isNotEmpty) {
            final q = query.trim().toLowerCase();
            list = list.where((s) => s.name.toLowerCase().contains(q)).toList();
          }
          final now = ref.watch(todayProvider);
          switch (sort) {
            case _SortBy.name:
              list.sort(
                (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
              );
            case _SortBy.price:
              final fx = ref.watch(fxConverterProvider);
              double price(Subscription s) =>
                  fx.toDisplayMinor(s.priceMinor, s.currencyCode).minor;
              list.sort((a, b) => price(b).compareTo(price(a)));
            case _SortBy.renewal:
              list.sort(
                (a, b) =>
                    RenewalCalculator.nextRenewal(
                      a.firstBillingDate,
                      a.cycle,
                      after: now,
                    ).compareTo(
                      RenewalCalculator.nextRenewal(
                        b.firstBillingDate,
                        b.cycle,
                        after: now,
                      ),
                    ),
              );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    Expanded(child: _SearchField()),
                    const SizedBox(width: 12),
                    _FilterButton(),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(switch (filter) {
                        SubStatus.active => l10n.activeSubscriptions,
                        SubStatus.paused => l10n.filterPaused,
                        SubStatus.archived => l10n.filterArchived,
                        null => l10n.filterAll,
                      }, style: Theme.of(context).textTheme.headlineMedium),
                    ),
                    const SizedBox(width: 8),
                    RowEnd(
                      child: Text(
                        l10n.subscriptionCount(list.length),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: all.isEmpty
                    ? EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: l10n.emptyListTitle,
                        body: l10n.emptyListSubtitle,
                        action: FilledButton.icon(
                          onPressed: () => AddEditScreen.push(context),
                          icon: const Icon(Icons.add),
                          label: Text(l10n.addSubscriptionCta),
                        ),
                      )
                    : list.isEmpty
                    ? EmptyState(
                        icon: Icons.search_off,
                        title: l10n.searchNoResults,
                        body: '',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, i) =>
                            _SubscriptionCard(sub: list[i], now: now),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SearchField extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextField(
      onChanged: (v) => ref.read(_searchProvider.notifier).state = v,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: context.l10n.searchHint,
        prefixIcon: const Icon(Icons.search),
        isDense: true,
      ),
    );
  }
}

class _FilterButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(_filterProvider);
    final sort = ref.watch(_sortProvider);

    return SizedBox(
      width: 48,
      height: 48,
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        child: PopupMenuButton<void>(
          tooltip: l10n.filterAndSort,
          icon: const Icon(Icons.tune),
          itemBuilder: (context) => [
            CheckedPopupMenuItem(
              checked: filter == null,
              onTap: () => ref.read(_filterProvider.notifier).state = null,
              child: Text(l10n.filterAll),
            ),
            CheckedPopupMenuItem(
              checked: filter == SubStatus.active,
              onTap: () =>
                  ref.read(_filterProvider.notifier).state = SubStatus.active,
              child: Text(l10n.filterActive),
            ),
            CheckedPopupMenuItem(
              checked: filter == SubStatus.paused,
              onTap: () =>
                  ref.read(_filterProvider.notifier).state = SubStatus.paused,
              child: Text(l10n.filterPaused),
            ),
            CheckedPopupMenuItem(
              checked: filter == SubStatus.archived,
              onTap: () =>
                  ref.read(_filterProvider.notifier).state = SubStatus.archived,
              child: Text(l10n.filterArchived),
            ),
            const PopupMenuDivider(),
            CheckedPopupMenuItem(
              checked: sort == _SortBy.renewal,
              onTap: () =>
                  ref.read(_sortProvider.notifier).state = _SortBy.renewal,
              child: Text(l10n.sortByRenewal),
            ),
            CheckedPopupMenuItem(
              checked: sort == _SortBy.name,
              onTap: () =>
                  ref.read(_sortProvider.notifier).state = _SortBy.name,
              child: Text(l10n.sortByName),
            ),
            CheckedPopupMenuItem(
              checked: sort == _SortBy.price,
              onTap: () =>
                  ref.read(_sortProvider.notifier).state = _SortBy.price,
              child: Text(l10n.sortByPrice),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionCard extends ConsumerWidget {
  const _SubscriptionCard({required this.sub, required this.now});

  final Subscription sub;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final next = RenewalCalculator.nextRenewal(
      sub.firstBillingDate,
      sub.cycle,
      after: now,
    );
    final dimmed = sub.status != SubStatus.active;
    final heroTag = 'avatar-list-${sub.id}';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => DetailsScreen.push(context, sub.id, heroTag: heroTag),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Opacity(
                opacity: dimmed ? 0.6 : 1,
                child: Hero(
                  tag: heroTag,
                  child: ServiceAvatar(
                    name: sub.name,
                    colorValue: sub.colorValue,
                    iconKey: sub.iconKey,
                    emoji: sub.emoji,
                    imagePath: sub.imagePath,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sub.name,
                      textDirection: nameDirection(sub.name),
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dimmed
                          ? sub.status.label(l10n)
                          : l10n.nextOn(formatShortDate(context, next)),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              RowEnd(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        Money.format(sub.priceMinor, sub.currencyCode),
                        style: Theme.of(
                          context,
                        ).textTheme.titleLarge?.merge(Money.tabular),
                      ),
                    ),
                    ConvertedHint(sub: sub),
                    const SizedBox(height: 4),
                    if (sub.status == SubStatus.active && sub.inTrial(now))
                      StatusChip(
                        label: l10n.trialBadge,
                        background: context.appColors.warningContainer,
                        foreground: context.appColors.onWarningContainer,
                      )
                    else
                      StatusChip(label: sub.cycle.label(l10n)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
