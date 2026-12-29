import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/haptics.dart';
import '../core/l10n_ext.dart';
import 'dashboard/dashboard_screen.dart';
import 'insights/insights_screen.dart';
import 'settings/settings_screen.dart';
import 'subscriptions/subscriptions_screen.dart';

/// Bottom navigation shell: Dashboard · Insights · Subscriptions · Settings.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;
  final _visited = {0};

  void _select(int index) {
    if (index == _index) return;
    setState(() {
      _visited.add(index);
      _index = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final screens = [
      const DashboardScreen(),
      InsightsScreen(onReviewSubscriptions: () => _select(2)),
      const SubscriptionsScreen(),
      const SettingsScreen(),
    ];

    // Large text must not break a tab name in two.
    final widest =
        [
              l10n.navDashboard,
              l10n.navInsights,
              l10n.navSubscriptions,
              l10n.navSettings,
            ]
            .map((label) {
              return TextPainter.computeMaxIntrinsicWidth(
                text: TextSpan(
                  text: label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(letterSpacing: 0),
                ),
                textDirection: Directionality.of(context),
              );
            })
            .reduce(math.max);
    final labelScale = (MediaQuery.sizeOf(context).width / 4 - 4) / widest;

    return Scaffold(
      // Keep scroll and filter state after first use, without running
      // chart and loading animations behind the selected tab.
      body: IndexedStack(
        index: _index,
        children: [
          for (var i = 0; i < screens.length; i++)
            TickerMode(
              enabled: i == _index,
              child: _visited.contains(i)
                  ? screens[i]
                  : const SizedBox.shrink(),
            ),
        ],
      ),
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: labelScale,
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) {
            Haptics.tap();
            _select(i);
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.grid_view_outlined),
              selectedIcon: const Icon(Icons.grid_view),
              label: l10n.navDashboard,
            ),
            NavigationDestination(
              icon: const Icon(Icons.insights_outlined),
              selectedIcon: const Icon(Icons.insights),
              label: l10n.navInsights,
            ),
            NavigationDestination(
              icon: const Icon(Icons.receipt_long_outlined),
              selectedIcon: const Icon(Icons.receipt_long),
              label: l10n.navSubscriptions,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings),
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
