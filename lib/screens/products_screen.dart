import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../api/models.dart';
import '../core/data.dart';
import '../core/format.dart';
import '../core/state.dart';
import '../ui/charts.dart';
import '../ui/shell.dart';
import '../theme/tokens.dart';
import '../ui/widgets.dart';
import 'dashboard_screen.dart';
import 'reviews_screen.dart';

class ProductsScreen extends ConsumerWidget {
  const ProductsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ref.watch(queryProvider);
    final rows = ref.watch(productsProvider(q));
    final w = MediaQuery.sizeOf(context).width;
    final cols = w >= 1300 ? 3 : (w >= 760 ? 2 : 1);
    return TabPage(
      title: context.l.productsTitle,
      subtitle: const ServerSwitcher(),
      onRefresh: () async => ref.invalidate(productsProvider),
      children: [
        const FilterBar(),
        const SizedBox(height: 16),
        asyncPanel(context, rows, (list) {
          if (list.isEmpty) return Panel(child: Text(context.l.productsEmpty));
          return LayoutBuilder(builder: (context, c) {
            final tw = (c.maxWidth - 14 * (cols - 1)) / cols;
            return Wrap(spacing: 14, runSpacing: 14, children: [
              for (final r in list) SizedBox(width: tw, child: _ProductCard(row: r, platform: q.platform)),
            ]);
          });
        }, height: 300),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.row, this.platform});
  final ProductRow row;
  final String? platform;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final t = platform == null ? row.totals : (row.byPlatform[platform] ?? const Totals());
    final rating = row.rating;
    return Panel(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetail(row: row))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          AppIcon(url: row.icon, name: row.name, size: 52),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(row.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Wrap(spacing: 5, runSpacing: 4, children: [for (final x in row.platforms) PlatformDot(x)]),
            ]),
          ),
        ]),
        const SizedBox(height: 18),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.n(t.downloads), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: -1, height: 1, fontFeatures: [FontFeature.tabularFigures()])),
              const SizedBox(height: 4),
              Text(context.l.kpiDownloads, style: TextStyle(color: p.muted, fontSize: 12.5)),
            ]),
          ),
          if (platform == null) DeltaChip(change(row.totals.downloads, row.prev.downloads)),
        ]),
        const SizedBox(height: 14),
        PlatformSplit(values: {for (final e in row.byPlatform.entries) e.key: e.value.downloads}, legend: false),
        const SizedBox(height: 14),
        Row(children: [
          if (rating != null) ...[Stars(rating, size: 13), const SizedBox(width: 6), Text(context.rating(rating), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5))],
          const Spacer(),
          Icon(Icons.bug_report_outlined, size: 15, color: p.muted),
          const SizedBox(width: 4),
          Text(context.n(t.crashes), style: TextStyle(color: p.muted, fontSize: 12.5, fontWeight: FontWeight.w600)),
        ]),
      ]),
    );
  }
}

class ProductDetail extends ConsumerWidget {
  const ProductDetail({super.key, required this.row});
  final ProductRow row;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final base = ref.watch(queryProvider);
    final q = base.copyWith(productId: row.id);
    final summary = ref.watch(summaryProvider(q));
    final series = ref.watch(seriesProvider(q));
    final countries = ref.watch(countriesProvider(q));
    final reviews = ref.watch(reviewsProvider((q: q, ratings: const [])));
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(),
      body: GlowBackground(
        child: TabPage(
          title: row.name,
          subtitle: Wrap(spacing: 5, children: [for (final x in row.platforms) PlatformDot(x)]),
          actions: [AppIcon(url: row.icon, name: row.name, size: 56)],
          onRefresh: () async {
            ref.invalidate(summaryProvider(q));
            ref.invalidate(seriesProvider(q));
          },
          children: [
            const SizedBox(height: 40),
            const FilterBar(),
            const SizedBox(height: 16),
            asyncPanel(context, summary, (s) => _ProductHeadline(s: s, days: q.days), height: 200),
            const SizedBox(height: 16),
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SectionTitle(context.l.chartDownloads),
                switch (series) {
                  AsyncData(:final value) => StackedBars(series: value, bucket: q.bucket),
                  AsyncError(:final error) => Text(errorText(context, error)),
                  _ => const SizedBox(height: 220),
                },
              ]),
            ),
            const SizedBox(height: 16),
            asyncPanel(context, countries, (c) => Panel(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    SectionTitle(context.l.topCountries),
                    for (final r in c.rows)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(children: [
                          Text(flag(r.country), style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: 10),
                          Expanded(child: Text(countryName(context, r.country))),
                          Text(context.n(r.value), style: const TextStyle(fontWeight: FontWeight.w800)),
                        ]),
                      ),
                  ]),
                )),
            const SizedBox(height: 16),
            SectionTitle(context.l.reviewsTitle),
            asyncPanel(context, reviews, (list) => list.isEmpty
                ? Panel(child: Text(context.l.reviewsEmpty))
                : Column(children: [for (final r in list.take(10)) Padding(padding: const EdgeInsets.only(bottom: 12), child: ReviewCard(r: r))])),
          ],
        ),
      ),
    );
  }
}

class _ProductHeadline extends StatelessWidget {
  const _ProductHeadline({required this.s, required this.days});
  final Summary s;
  final int days;
  @override
  Widget build(BuildContext context) {
    final d = change(s.totals.downloads, s.prev.downloads);
    return Panel(
      glow: context.pal.heroA,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionTitle(context.l.kpiDownloads),
        Row(children: [
          GradientText(context.n(s.totals.downloads), style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, height: 1, letterSpacing: -1.5)),
          const SizedBox(width: 12),
          DeltaChip(d),
        ]),
        const SizedBox(height: 6),
        Text(d == null ? context.l.noPrevious : context.l.vsPrevious(days), style: TextStyle(color: context.pal.muted, fontSize: 13)),
        const SizedBox(height: 16),
        PlatformSplit(values: {for (final e in s.byPlatform.entries) e.key: e.value.downloads}),
        const SizedBox(height: 14),
        Wrap(spacing: 18, runSpacing: 8, children: [
          _mini(context, context.l.kpiUninstalls, s.totals.uninstalls),
          _mini(context, context.l.kpiCrashes, s.totals.crashes),
          if (s.reviews.avg != null) _mini(context, context.l.kpiRating, null, text: '${context.rating(s.reviews.avg!)} ★'),
        ]),
      ]),
    );
  }

  Widget _mini(BuildContext context, String label, int? v, {String? text}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(text ?? context.n(v!), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        Text(label, style: TextStyle(color: context.pal.muted, fontSize: 12)),
      ]);
}
