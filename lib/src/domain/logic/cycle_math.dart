import '../models/billing_cycle.dart';

/// Pure math for normalizing costs across billing cycles.
///
/// All functions take/return **minor units** (cents) as int where exactness
/// matters, and double for derived averages that are display-only.
class CycleMath {
  const CycleMath._();

  /// Average cost per month for a price billed on [cycle].
  ///
  /// Monthly/quarterly/yearly map exactly (1x, /3, /12); week- and day-based
  /// cycles use the mean Gregorian year (365.2425 days).
  static double monthlyCost(int priceMinor, BillingCycle cycle) {
    final perYear = yearlyCost(priceMinor, cycle);
    return perYear / 12;
  }

  /// Average cost per year for a price billed on [cycle].
  static double yearlyCost(int priceMinor, BillingCycle cycle) {
    return switch (cycle.type) {
      BillingCycleType.monthly => priceMinor * 12.0,
      BillingCycleType.quarterly => priceMinor * 4.0,
      BillingCycleType.yearly => priceMinor * 1.0,
      BillingCycleType.weekly ||
      BillingCycleType.custom => priceMinor * cycle.periodsPerYear,
    };
  }

  /// Rounds a minor-unit double to whole minor units (half-up, away from zero).
  static int roundMinor(double minor) =>
      minor.abs().round() * (minor < 0 ? -1 : 1);
}
