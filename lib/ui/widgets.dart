import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../api/client.dart';
import '../core/format.dart';
import '../theme/tokens.dart';

/// Page background: soft static glows of the brand colours behind the content.
class GlowBackground extends StatelessWidget {
  const GlowBackground({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    // A BoxDecoration paints its gradient INSTEAD of its color, so the base
    // colour needs its own layer, or the window shows through (white on web).
    return ColoredBox(
      color: p.bg,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(.9, -1.1),
            radius: 1.3,
            colors: [p.bgGlow, p.bg.withValues(alpha: 0)],
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-1.2, -.2),
              radius: 1.1,
              colors: [
                p.macos.withValues(alpha: p.isDark ? .07 : .05),
                p.bg.withValues(alpha: 0),
              ],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.glow,
  });
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? glow;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final r = BorderRadius.circular(22);
    return Container(
      decoration: BoxDecoration(
        borderRadius: r,
        color: p.panel,
        border: Border.all(color: glow?.withValues(alpha: .55) ?? p.line),
        boxShadow: [
          if (glow != null)
            BoxShadow(
              color: glow!.withValues(alpha: p.isDark ? .22 : .16),
              blurRadius: 32,
              spreadRadius: -6,
            ),
          if (!p.isDark)
            BoxShadow(
              color: const Color(0xFF1B2450).withValues(alpha: .06),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: LinearGradient(
              colors: [context.pal.heroA, context.pal.heroB],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: context.pal.muted, fontSize: 11.5),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// "▲ 12 %" chip. Higher is better unless [inverse] (crashes, uninstalls).
class DeltaChip extends StatelessWidget {
  const DeltaChip(this.delta, {super.key, this.inverse = false});
  final double? delta;
  final bool inverse;
  @override
  Widget build(BuildContext context) {
    final d = delta;
    if (d == null) return const SizedBox.shrink();
    final p = context.pal;
    final good = d == 0 ? null : (d > 0) != inverse;
    final c = good == null ? p.muted : (good ? p.up : p.down);
    final arrow = d > 0 ? '▲' : (d < 0 ? '▼' : '•');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$arrow ${context.pct(d.abs())}',
        style: TextStyle(
          color: p.isDark ? c : Color.lerp(c, Colors.black, .15),
          fontWeight: FontWeight.w800,
          fontSize: 12,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// Segmented bar with the platform share of a number, plus a legend.
class PlatformSplit extends StatelessWidget {
  const PlatformSplit({super.key, required this.values, this.legend = true});
  final Map<String, int> values;
  final bool legend;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final items = values.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = items.fold<int>(0, (s, e) => s + e.value);
    if (total == 0) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 8,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, e) in items.indexed) ...[
                  if (i > 0)
                    SizedBox(width: 2, child: ColoredBox(color: p.panel)),
                  Expanded(
                    flex: (e.value * 1000 ~/ total).clamp(1, 1000),
                    child: ColoredBox(color: p.forPlatform(e.key)),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (legend) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              for (final e in items)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: p.forPlatform(e.key),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${context.platformName(e.key)} ',
                      style: TextStyle(color: p.muted, fontSize: 12.5),
                    ),
                    Text(
                      context.n(e.value),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class GradientText extends StatelessWidget {
  const GradientText(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;
  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.srcIn,
    shaderCallback: (r) =>
        LinearGradient(colors: [context.pal.heroA, context.pal.heroB])
            .createShader(r),
    child: Text(text, style: style),
  );
}

class AppIcon extends StatelessWidget {
  const AppIcon({super.key, this.url, required this.name, this.size = 44});
  final String? url;
  final String name;
  final double size;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * .24),
        gradient: LinearGradient(
          colors: [p.heroA, p.heroB],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: size * .42,
        ),
      ),
    );
    if (url == null) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * .24),
      child: Image.network(
        url!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}

class Stars extends StatelessWidget {
  const Stars(this.value, {super.key, this.size = 14});
  final double value;
  final double size;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 1; i <= 5; i++)
        Icon(
          value >= i - .25
              ? Icons.star_rounded
              : (value >= i - .75
                    ? Icons.star_half_rounded
                    : Icons.star_outline_rounded),
          size: size,
          color: Brand.amber,
        ),
    ],
  );
}

class PlatformDot extends StatelessWidget {
  const PlatformDot(this.platform, {super.key});
  final String platform;
  @override
  Widget build(BuildContext context) {
    final c = context.pal.forPlatform(platform);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        context.platformName(platform),
        style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w800),
      ),
    );
  }
}

/// Static placeholder while loading (no shimmer: the design stays still).
class LoadingPanel extends StatelessWidget {
  const LoadingPanel({super.key, this.height = 120});
  final double height;
  @override
  Widget build(BuildContext context) => Panel(
    child: SizedBox(
      height: height,
      child: Center(
        child: SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: context.pal.muted,
          ),
        ),
      ),
    ),
  );
}

String errorText(BuildContext context, Object e) {
  final l = context.l;
  if (e is! ApiError) return l.errNetwork(e.toString());
  return switch (e.kind) {
    ApiErrorKind.unauthorized => l.errUnauthorized,
    ApiErrorKind.notOxiLytics => l.errNotOxiLytics,
    ApiErrorKind.setupMode => l.errSetupMode,
    ApiErrorKind.network => l.errNetwork(e.detail),
    ApiErrorKind.server => l.errServer(e.code),
  };
}

class ErrorPanel extends StatelessWidget {
  const ErrorPanel({super.key, required this.error, this.onRetry});
  final Object error;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Panel(
    glow: context.pal.down,
    child: Row(
      children: [
        Icon(Icons.error_outline_rounded, color: context.pal.down),
        const SizedBox(width: 12),
        Expanded(child: Text(errorText(context, error))),
        if (onRetry != null)
          TextButton(onPressed: onRetry, child: Text(context.l.retry)),
      ],
    ),
  );
}

/// AsyncValue → widget, with the shared loading and error panels.
Widget asyncPanel<T>(
  BuildContext context,
  AsyncValue<T> v,
  Widget Function(T) data, {
  double height = 120,
  VoidCallback? retry,
}) => switch (v) {
  AsyncData(:final value) => data(value),
  AsyncError(:final error) => ErrorPanel(error: error, onRetry: retry),
  _ => LoadingPanel(height: height),
};
