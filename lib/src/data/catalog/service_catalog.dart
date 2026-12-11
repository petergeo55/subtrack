import '../../domain/models/subscription.dart';

/// A bundled, offline catalog of popular services for quick-add prefill.
///
/// Deliberately ships **no trademarked logo images** — each entry renders as
/// a colored circle with the service's initial (monogram), using a color
/// inspired by (not copied from) the brand. This avoids IP issues flagged in
/// Play review while staying recognizable.
class CatalogEntry {
  const CatalogEntry({
    required this.key,
    required this.name,
    required this.colorValue,
    required this.category,
    this.monogram,
  });

  final String key;
  final String name;

  /// ARGB.
  final int colorValue;
  final SubCategory category;

  /// Defaults to first letter of [name].
  final String? monogram;

  String get initial => monogram ?? name.characters.first.toUpperCase();
}

extension on String {
  Iterable<String> get characters => split('');
}

class ServiceCatalog {
  const ServiceCatalog._();

  static const entries = <CatalogEntry>[
    CatalogEntry(
      key: 'netflix',
      name: 'Netflix',
      colorValue: 0xFFE50914,
      category: SubCategory.entertainment,
    ),
    CatalogEntry(
      key: 'spotify',
      name: 'Spotify',
      colorValue: 0xFF1DB954,
      category: SubCategory.music,
    ),
    CatalogEntry(
      key: 'youtube_premium',
      name: 'YouTube Premium',
      colorValue: 0xFFFF0000,
      category: SubCategory.entertainment,
    ),
    CatalogEntry(
      key: 'disney_plus',
      name: 'Disney+',
      colorValue: 0xFF0E47BA,
      category: SubCategory.entertainment,
    ),
    CatalogEntry(
      key: 'shahid',
      name: 'Shahid VIP',
      colorValue: 0xFF00C8AA,
      category: SubCategory.entertainment,
    ),
    CatalogEntry(
      key: 'anghami',
      name: 'Anghami',
      colorValue: 0xFF8D00F2,
      category: SubCategory.music,
    ),
    CatalogEntry(
      key: 'apple_music',
      name: 'Apple Music',
      colorValue: 0xFFFA243C,
      category: SubCategory.music,
    ),
    CatalogEntry(
      key: 'icloud',
      name: 'iCloud+',
      colorValue: 0xFF3693F3,
      category: SubCategory.cloud,
    ),
    CatalogEntry(
      key: 'google_one',
      name: 'Google One',
      colorValue: 0xFF4285F4,
      category: SubCategory.cloud,
    ),
    CatalogEntry(
      key: 'dropbox',
      name: 'Dropbox',
      colorValue: 0xFF0061FF,
      category: SubCategory.cloud,
    ),
    CatalogEntry(
      key: 'onedrive',
      name: 'OneDrive',
      colorValue: 0xFF0078D4,
      category: SubCategory.cloud,
    ),
    CatalogEntry(
      key: 'amazon_prime',
      name: 'Amazon Prime',
      colorValue: 0xFFFF9900,
      category: SubCategory.entertainment,
    ),
    CatalogEntry(
      key: 'osn',
      name: 'OSN+',
      colorValue: 0xFF7B2BFF,
      category: SubCategory.entertainment,
    ),
    CatalogEntry(
      key: 'watch_it',
      name: 'Watch iT',
      colorValue: 0xFF00A5E5,
      category: SubCategory.entertainment,
    ),
    CatalogEntry(
      key: 'hbo_max',
      name: 'HBO Max',
      colorValue: 0xFF7E22CE,
      category: SubCategory.entertainment,
    ),
    CatalogEntry(
      key: 'figma',
      name: 'Figma',
      colorValue: 0xFFA259FF,
      category: SubCategory.software,
    ),
    CatalogEntry(
      key: 'adobe_cc',
      name: 'Adobe Creative Cloud',
      colorValue: 0xFFDA1F26,
      category: SubCategory.software,
    ),
    CatalogEntry(
      key: 'microsoft_365',
      name: 'Microsoft 365',
      colorValue: 0xFFD83B01,
      category: SubCategory.software,
    ),
    CatalogEntry(
      key: 'chatgpt',
      name: 'ChatGPT Plus',
      colorValue: 0xFF10A37F,
      category: SubCategory.software,
    ),
    CatalogEntry(
      key: 'claude',
      name: 'Claude Pro',
      colorValue: 0xFFCC785C,
      category: SubCategory.software,
    ),
    CatalogEntry(
      key: 'github',
      name: 'GitHub Copilot',
      colorValue: 0xFF24292F,
      category: SubCategory.software,
    ),
    CatalogEntry(
      key: 'notion',
      name: 'Notion',
      colorValue: 0xFF37352F,
      category: SubCategory.software,
    ),
    CatalogEntry(
      key: 'canva',
      name: 'Canva',
      colorValue: 0xFF00C4CC,
      category: SubCategory.software,
    ),
    CatalogEntry(
      key: 'playstation_plus',
      name: 'PlayStation Plus',
      colorValue: 0xFF0070D1,
      category: SubCategory.entertainment,
    ),
    CatalogEntry(
      key: 'xbox_gamepass',
      name: 'Xbox Game Pass',
      colorValue: 0xFF107C10,
      category: SubCategory.entertainment,
    ),
    CatalogEntry(
      key: 'duolingo',
      name: 'Duolingo Super',
      colorValue: 0xFF58CC02,
      category: SubCategory.other,
    ),
    CatalogEntry(
      key: 'gym',
      name: 'Gym Membership',
      colorValue: 0xFFF59E0B,
      category: SubCategory.health,
      monogram: 'G',
    ),
    CatalogEntry(
      key: 'internet',
      name: 'Internet / ISP',
      colorValue: 0xFF0EA5E9,
      category: SubCategory.utilities,
      monogram: 'I',
    ),
    CatalogEntry(
      key: 'mobile',
      name: 'Mobile Plan',
      colorValue: 0xFF22C55E,
      category: SubCategory.utilities,
      monogram: 'M',
    ),
    CatalogEntry(
      key: 'electricity',
      name: 'Electricity',
      colorValue: 0xFFEAB308,
      category: SubCategory.utilities,
      monogram: 'E',
    ),
  ];

  static CatalogEntry? byKey(String? key) {
    if (key == null) return null;
    for (final e in entries) {
      if (e.key == key) return e;
    }
    return null;
  }

  /// Case-insensitive prefix/substring search for the add-form autocomplete.
  static List<CatalogEntry> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return entries;
    return [
      ...entries.where((e) => e.name.toLowerCase().startsWith(q)),
      ...entries.where(
        (e) =>
            !e.name.toLowerCase().startsWith(q) &&
            e.name.toLowerCase().contains(q),
      ),
    ];
  }

  /// Deterministic fallback color for services not in the catalog.
  static int colorForName(String name) {
    const palette = [
      0xFFEF4444,
      0xFFF59E0B,
      0xFF22C55E,
      0xFF3B82F6,
      0xFF8B5CF6,
      0xFFEC4899,
      0xFF14B8A6,
      0xFF6366F1,
    ];
    var h = 0;
    for (final c in name.toLowerCase().codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    return palette[h % palette.length];
  }
}
