import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show Bidi;

import '../../l10n/generated/app_localizations.dart';
import '../domain/models/billing_cycle.dart';
import '../domain/models/subscription.dart';

export '../../l10n/generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

/// Keeps "+5%" or "USD ($)" in order inside Arabic text.
String ltr(String text) => '\u2066$text\u2069';

/// A name follows its own script, so "OSN+" keeps its plus sign in Arabic.
TextDirection nameDirection(String name) =>
    Bidi.startsWithRtl(name) ? TextDirection.rtl : TextDirection.ltr;

/// The screen's start side, for text that sets its own direction.
TextAlign startAlign(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? TextAlign.right
    : TextAlign.left;

extension SubCategoryL10n on SubCategory {
  String label(AppLocalizations l10n) => switch (this) {
    SubCategory.entertainment => l10n.categoryEntertainment,
    SubCategory.music => l10n.categoryMusic,
    SubCategory.software => l10n.categorySoftware,
    SubCategory.cloud => l10n.categoryCloud,
    SubCategory.utilities => l10n.categoryUtilities,
    SubCategory.health => l10n.categoryHealth,
    SubCategory.other => l10n.categoryOther,
  };

  IconData get icon => switch (this) {
    SubCategory.entertainment => Icons.movie_outlined,
    SubCategory.music => Icons.music_note_outlined,
    SubCategory.software => Icons.terminal_outlined,
    SubCategory.cloud => Icons.cloud_outlined,
    SubCategory.utilities => Icons.bolt_outlined,
    SubCategory.health => Icons.favorite_outline,
    SubCategory.other => Icons.category_outlined,
  };

  /// Accent used behind category icons (mirrors the Stitch dashboard tiles).
  /// [accent], lightened enough to read on dark cards.
  Color accentIn(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? Color.lerp(accent, Colors.white, 0.3)!
      : accent;

  Color get accent => switch (this) {
    SubCategory.entertainment => const Color(0xFFE11D48),
    SubCategory.music => const Color(0xFF22C55E),
    SubCategory.software => const Color(0xFF4F46E5),
    SubCategory.cloud => const Color(0xFF0EA5E9),
    SubCategory.utilities => const Color(0xFF0D9488),
    SubCategory.health => const Color(0xFFF59E0B),
    SubCategory.other => const Color(0xFF64748B),
  };
}

extension BillingCycleL10n on BillingCycle {
  String label(AppLocalizations l10n) => switch (type) {
    BillingCycleType.weekly => l10n.cycleWeekly,
    BillingCycleType.monthly => l10n.cycleMonthly,
    BillingCycleType.quarterly => l10n.cycleQuarterly,
    BillingCycleType.yearly => l10n.cycleYearly,
    BillingCycleType.custom => l10n.cycleEveryNDays(customDays!),
  };
}

extension SubStatusL10n on SubStatus {
  String label(AppLocalizations l10n) => switch (this) {
    SubStatus.active => l10n.statusActive,
    SubStatus.paused => l10n.statusPaused,
    SubStatus.archived => l10n.statusArchived,
  };
}
