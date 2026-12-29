import '../data/repositories/subscription_repository.dart';
import '../domain/models/billing_cycle.dart';
import '../domain/models/subscription.dart';

/// Seeds the database with realistic demo subscriptions for store
/// screenshots. Enabled only via `--dart-define=DEMO_DATA=true` — never in
/// production builds.
const demoDataEnabled = bool.fromEnvironment('DEMO_DATA');

Future<void> seedDemoData(SubscriptionRepository repo) async {
  if ((await repo.getAll()).isNotEmpty) return;

  final now = DateTime.now();
  DateTime daysAgo(int d) => now.subtract(Duration(days: d));

  final demos = <Subscription>[
    _sub(
      'Netflix',
      SubCategory.entertainment,
      1599,
      'netflix',
      daysAgo(360),
      const BillingCycle.monthly(),
      now,
    ),
    _sub(
      'Spotify',
      SubCategory.music,
      999,
      'spotify',
      daysAgo(200),
      const BillingCycle.monthly(),
      now,
    ),
    _sub(
      'Google One',
      SubCategory.cloud,
      2999,
      'google_one',
      daysAgo(300),
      const BillingCycle.yearly(),
      now,
    ),
    _sub(
      'Amazon Prime',
      SubCategory.entertainment,
      13900,
      'amazon_prime',
      daysAgo(250),
      const BillingCycle.yearly(),
      now,
    ),
    _sub(
      'Figma',
      SubCategory.software,
      1500,
      'figma',
      daysAgo(100),
      const BillingCycle.monthly(),
      now,
    ),
    _sub(
      'iCloud+',
      SubCategory.cloud,
      299,
      'icloud',
      daysAgo(400),
      const BillingCycle.monthly(),
      now,
    ),
    _sub(
      'Gym Membership',
      SubCategory.health,
      4500,
      'gym',
      daysAgo(90),
      const BillingCycle.monthly(),
      now,
    ),
  ];

  for (final d in demos) {
    await repo.add(d);
  }

  // Showcase the trial tracker: charge lands in 5 days, costs nothing yet.
  await repo.add(
    _sub(
      'Shahid VIP',
      SubCategory.entertainment,
      499,
      'shahid',
      now.add(const Duration(days: 5)),
      const BillingCycle.monthly(),
      now,
    ).copyWith(isTrial: true),
  );

  // Showcase the savings counter: cancelled ~3 months ago.
  await repo.add(
    _sub(
      'OSN+',
      SubCategory.entertainment,
      999,
      'osn',
      daysAgo(200),
      const BillingCycle.monthly(),
      now,
    ).copyWith(status: SubStatus.archived, statusChangedAt: daysAgo(95)),
  );

  // A believable price history for the details chart.
  final subs = await repo.getAll();
  final netflix = subs.firstWhere((s) => s.name == 'Netflix').id;
  await repo.replaceAll(
    subs: subs,
    changes: [
      for (final (days, from, to) in [(240, 1299, 1399), (110, 1399, 1599)])
        PriceChange(
          subscriptionId: netflix,
          oldPriceMinor: from,
          newPriceMinor: to,
          changedAt: daysAgo(days),
        ),
    ],
    renewals: const [],
  );
}

Subscription _sub(
  String name,
  SubCategory cat,
  int priceMinor,
  String iconKey,
  DateTime first,
  BillingCycle cycle,
  DateTime now,
) {
  return Subscription(
    id: 0,
    name: name,
    category: cat,
    priceMinor: priceMinor,
    currencyCode: 'USD',
    cycle: cycle,
    firstBillingDate: first,
    status: SubStatus.active,
    iconKey: iconKey,
    createdAt: now,
  );
}
