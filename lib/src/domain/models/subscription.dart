import 'package:flutter/foundation.dart';

import 'billing_cycle.dart';

/// Unified category set (superset of the Stitch design + prompt lists).
/// Keys are stable for storage; labels are localized in the UI layer.
enum SubCategory {
  entertainment,
  music,
  software,
  cloud,
  utilities,
  health,
  other,
}

enum SubStatus { active, paused, archived }

/// What happened at a renewal date.
enum RenewalOutcome { paid, skipped }

@immutable
class Subscription {
  const Subscription({
    required this.id,
    required this.name,
    required this.category,
    required this.priceMinor,
    required this.currencyCode,
    required this.cycle,
    required this.firstBillingDate,
    required this.status,
    this.paymentMethod = '',
    this.notes = '',
    this.colorValue,
    this.iconKey,
    this.emoji,
    this.imagePath,
    this.isTrial = false,
    this.statusChangedAt,
    this.remindDaysBefore = const [3],
    this.remindSameDay = true,
    this.remindersEnabled = true,
    required this.createdAt,
  });

  final int id;
  final String name;
  final SubCategory category;

  /// Price in minor units (cents/piasters) to avoid floating-point money bugs.
  final int priceMinor;

  /// ISO 4217 code, e.g. `USD`, `EGP`.
  final String currencyCode;

  final BillingCycle cycle;
  final DateTime firstBillingDate;
  final SubStatus status;
  final String paymentMethod;
  final String notes;

  /// ARGB value of the user-chosen indicator color; null → derive from name.
  final int? colorValue;

  /// Key into the bundled service catalog (custom icons are Premium).
  final String? iconKey;

  /// User-picked emoji identity (Premium). Overrides monogram/catalog.
  final String? emoji;

  /// Absolute path of a user-picked image copied into the app documents dir
  /// (Premium). Highest identity precedence: image > emoji > monogram.
  final String? imagePath;

  /// Free trial: [firstBillingDate] is the trial end / first charge date.
  /// Costs nothing in totals until then; reminders warn before the charge.
  final bool isTrial;

  /// When the subscription was paused/archived (null while active) — powers
  /// the savings counter.
  final DateTime? statusChangedAt;

  /// Whether the trial period is still running at [now].
  bool inTrial(DateTime now) => isTrial && firstBillingDate.isAfter(now);

  /// Days before renewal to remind (subset of {1,3,7}).
  final List<int> remindDaysBefore;
  final bool remindSameDay;
  final bool remindersEnabled;
  final DateTime createdAt;

  double get price => priceMinor / 100;

  Subscription copyWith({
    int? id,
    String? name,
    SubCategory? category,
    int? priceMinor,
    String? currencyCode,
    BillingCycle? cycle,
    DateTime? firstBillingDate,
    SubStatus? status,
    String? paymentMethod,
    String? notes,
    int? colorValue,
    bool clearColor = false,
    String? iconKey,
    String? emoji,
    bool clearEmoji = false,
    String? imagePath,
    bool clearImage = false,
    bool? isTrial,
    DateTime? statusChangedAt,
    bool clearStatusChangedAt = false,
    List<int>? remindDaysBefore,
    bool? remindSameDay,
    bool? remindersEnabled,
    DateTime? createdAt,
  }) {
    return Subscription(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      priceMinor: priceMinor ?? this.priceMinor,
      currencyCode: currencyCode ?? this.currencyCode,
      cycle: cycle ?? this.cycle,
      firstBillingDate: firstBillingDate ?? this.firstBillingDate,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
      colorValue: clearColor ? null : (colorValue ?? this.colorValue),
      iconKey: iconKey ?? this.iconKey,
      emoji: clearEmoji ? null : (emoji ?? this.emoji),
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
      isTrial: isTrial ?? this.isTrial,
      statusChangedAt: clearStatusChangedAt
          ? null
          : (statusChangedAt ?? this.statusChangedAt),
      remindDaysBefore: remindDaysBefore ?? this.remindDaysBefore,
      remindSameDay: remindSameDay ?? this.remindSameDay,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

@immutable
class PriceChange {
  const PriceChange({
    required this.subscriptionId,
    required this.oldPriceMinor,
    required this.newPriceMinor,
    required this.changedAt,
  });

  final int subscriptionId;
  final int oldPriceMinor;
  final int newPriceMinor;
  final DateTime changedAt;
}

/// Someone who splits a subscription's cost with the user. [shareMinor] is
/// their part per billing cycle, in the subscription's currency.
@immutable
class Partner {
  const Partner({
    required this.id,
    required this.subscriptionId,
    required this.name,
    required this.shareMinor,
    required this.createdAt,
  });

  final int id;
  final int subscriptionId;
  final String name;
  final int shareMinor;
  final DateTime createdAt;
}

/// A settled share: the partner paid for the billing period whose renewal
/// falls on [periodDue] (date-only). No row = not paid yet.
@immutable
class PartnerPayment {
  const PartnerPayment({
    required this.partnerId,
    required this.periodDue,
    required this.paidAt,
  });

  final int partnerId;
  final DateTime periodDue;
  final DateTime paidAt;
}

@immutable
class RenewalRecord {
  const RenewalRecord({
    required this.subscriptionId,
    required this.dueDate,
    required this.outcome,
    required this.amountMinor,
    required this.currencyCode,
    required this.recordedAt,
  });

  final int subscriptionId;
  final DateTime dueDate;
  final RenewalOutcome outcome;
  final int amountMinor;
  final String currencyCode;
  final DateTime recordedAt;
}
