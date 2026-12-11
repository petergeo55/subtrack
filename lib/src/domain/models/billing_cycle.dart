import 'package:flutter/foundation.dart';

/// How often a subscription renews.
///
/// [custom] uses [customDays] as the period length in days.
enum BillingCycleType { weekly, monthly, quarterly, yearly, custom }

@immutable
class BillingCycle {
  const BillingCycle(this.type, {this.customDays})
    : assert(
        type != BillingCycleType.custom ||
            (customDays != null && customDays > 0),
        'custom cycles need a positive customDays',
      );

  const BillingCycle.weekly() : this(BillingCycleType.weekly);
  const BillingCycle.monthly() : this(BillingCycleType.monthly);
  const BillingCycle.quarterly() : this(BillingCycleType.quarterly);
  const BillingCycle.yearly() : this(BillingCycleType.yearly);
  const BillingCycle.custom(int days)
    : this(BillingCycleType.custom, customDays: days);

  final BillingCycleType type;
  final int? customDays;

  /// Average number of days in one period, used only for cost normalization
  /// (date arithmetic uses calendar-aware math in RenewalCalculator).
  double get averageDays => switch (type) {
    BillingCycleType.weekly => 7,
    BillingCycleType.monthly => 365.2425 / 12,
    BillingCycleType.quarterly => 365.2425 / 4,
    BillingCycleType.yearly => 365.2425,
    BillingCycleType.custom => customDays!.toDouble(),
  };

  /// Number of billing periods in one average year.
  double get periodsPerYear => 365.2425 / averageDays;

  /// Stable serialized form, e.g. `monthly` or `custom:45`.
  String encode() =>
      type == BillingCycleType.custom ? 'custom:$customDays' : type.name;

  static BillingCycle decode(String raw) {
    if (raw.startsWith('custom:')) {
      final days = int.tryParse(raw.substring(7));
      if (days == null || days <= 0) {
        throw FormatException('Invalid custom cycle: $raw');
      }
      return BillingCycle.custom(days);
    }
    final type = BillingCycleType.values.asNameMap()[raw];
    if (type == null || type == BillingCycleType.custom) {
      throw FormatException('Invalid billing cycle: $raw');
    }
    return BillingCycle(type);
  }

  @override
  bool operator ==(Object other) =>
      other is BillingCycle &&
      other.type == type &&
      other.customDays == customDays;

  @override
  int get hashCode => Object.hash(type, customDays);

  @override
  String toString() => encode();
}
