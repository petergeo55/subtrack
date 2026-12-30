import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/l10n_ext.dart';
import '../../core/utils/money.dart';
import '../../data/catalog/service_catalog.dart';
import '../../domain/models/subscription.dart';
import '../../providers.dart';

/// 40–96px circular service identity. Precedence: user image > user emoji >
/// brand-inspired colored monogram (DESIGN.md: no trademarked logo assets
/// bundled — user-provided images are the user's own content).
class ServiceAvatar extends StatelessWidget {
  const ServiceAvatar({
    super.key,
    required this.name,
    this.colorValue,
    this.iconKey,
    this.emoji,
    this.imagePath,
    this.size = 48,
  });

  final String name;
  final int? colorValue;
  final String? iconKey;
  final String? emoji;
  final String? imagePath;
  final double size;

  @override
  Widget build(BuildContext context) {
    final entry = ServiceCatalog.byKey(iconKey);
    final color = Color(
      colorValue ?? entry?.colorValue ?? ServiceCatalog.colorForName(name),
    );

    Widget inner;
    if (imagePath != null) {
      inner = ClipOval(
        child: Image.file(
          File(imagePath!),
          cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
          width: size,
          height: size,
          fit: BoxFit.cover,
          // Fall back to the monogram if the file turns unreadable.
          errorBuilder: (_, _, _) => _monogram(entry, color),
        ),
      );
    } else if (emoji != null && emoji!.isNotEmpty) {
      inner = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.18),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(emoji!, style: TextStyle(fontSize: size * 0.5)),
      );
    } else {
      inner = _monogram(entry, color);
    }

    // The name is always written beside the avatar.
    return ExcludeSemantics(child: inner);
  }

  Widget _monogram(CatalogEntry? entry, Color color) {
    final letter =
        entry?.initial ??
        (name.trim().isEmpty
            ? '•'
            : name.trim().characters.first.toUpperCase());
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.42,
          fontFamily: 'Inter',
        ),
      ),
    );
  }
}

/// "≈ E£ 780" under a price when the subscription is billed in a different
/// currency than the display one AND the user entered a manual rate for it.
/// Never shows a 1:1 approximation.
class ConvertedHint extends ConsumerWidget {
  const ConvertedHint({super.key, required this.sub});

  final Subscription sub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final display = ref.watch(
      settingsProvider.select((s) => s.displayCurrency),
    );
    final fx = ref.watch(fxConverterProvider);
    if (sub.currencyCode == display || !fx.hasRate(sub.currencyCode)) {
      return const SizedBox.shrink();
    }
    final converted = fx.toDisplayMinor(sub.priceMinor, sub.currencyCode).minor;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text(
        '≈ ${Money.format(converted, display)}',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Pill status tag (Active / Paused / Archived / cycle badges).
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.background,
    this.foreground,
    this.leadingDot = false,
  });

  final String label;
  final Color? background;
  final Color? foreground;
  final bool leadingDot;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = background ?? scheme.surfaceContainerHigh;
    final fg = foreground ?? scheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingDot) ...[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Last child of a Row, after an Expanded. Takes only the width it needs and
/// wraps at 40% of the screen. A Flexible here would split the row in half.
class RowEnd extends StatelessWidget {
  const RowEnd({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: MediaQuery.sizeOf(context).width * 0.4,
    ),
    child: child,
  );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 32, 0, 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Polished empty state with icon, title, body and optional action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 44, color: scheme.primary),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[const SizedBox(height: 24), action!],
          ],
        ),
      ),
    );
  }
}

/// Lightweight skeleton loader (pulsing rounded blocks) — no extra packages.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.height = 16, this.width, this.radius = 12});

  final double height;
  final double? width;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.35,
    upperBound: 0.75,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    return FadeTransition(
      opacity: _c,
      child: Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// Card-shaped skeleton for list loading states.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Skeleton(height: 48, width: 48, radius: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Skeleton(height: 16, width: 120),
                  SizedBox(height: 8),
                  Skeleton(height: 12, width: 80),
                ],
              ),
            ),
            const Skeleton(height: 20, width: 64),
          ],
        ),
      ),
    );
  }
}

/// Urgency color for "N days left" chips: <=3 red, <=7 amber, else neutral.
Color urgencyColor(BuildContext context, int daysLeft) {
  final colors = context.appColors;
  if (daysLeft <= 3) return colors.urgent;
  if (daysLeft <= 7) return colors.warning;
  return Theme.of(context).colorScheme.onSurfaceVariant;
}

class NotificationWarning extends ConsumerWidget {
  const NotificationWarning({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(notificationsEnabledProvider).value != false) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return ListTile(
      leading: Icon(
        Icons.notifications_off_outlined,
        color: Theme.of(context).colorScheme.error,
      ),
      title: Text(l10n.notifPermissionOff),
      trailing: TextButton(
        onPressed: () async {
          try {
            await ref.read(notificationServiceProvider).enableNotifications();
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.genericError)));
            }
          }
          if (context.mounted) ref.invalidate(notificationsEnabledProvider);
        },
        child: Text(l10n.notifPermissionCta),
      ),
    );
  }
}

Future<bool> confirmDialog(
  BuildContext context,
  String title,
  String body, {
  String? destructiveAction,
}) async {
  final l10n = context.l10n;
  final scheme = Theme.of(context).colorScheme;
  return await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: destructiveAction == null
                  ? null
                  : FilledButton.styleFrom(
                      backgroundColor: scheme.error,
                      foregroundColor: scheme.onError,
                    ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(destructiveAction ?? l10n.confirm),
            ),
          ],
        ),
      ) ??
      false;
}
