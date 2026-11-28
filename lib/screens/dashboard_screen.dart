import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api/models.dart';
import '../core/data.dart';
import '../core/format.dart';
import '../core/state.dart';
import '../theme/tokens.dart';
import '../ui/charts.dart';
import '../ui/shell.dart';
import '../ui/widgets.dart';
import 'products_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ref.watch(queryProvider);
    final summary = ref.watch(summaryProvider(q));
    final series = ref.watch(seriesProvider(q));
    final products = ref.watch(productsProvider(q));
    final countries = ref.watch(countriesProvider(q));
    final sync = ref.watch(syncStatusProvider);
    final w = MediaQuery.sizeOf(context).width;
    final twoCol = w >= 1000;

    Future<void> refresh() async {
      ref.invalidate(summaryProvider);
      ref.invalidate(seriesProvider);
      ref.invalidate(productsProvider);
      ref.invalidate(countriesProvider);
      ref.invalidate(syncStatusProvider);
      await ref.read(summaryProvider(q).future).catchError((_) => summary.value!);
    }

    final failing = sync.value?.failing ?? const [];

    return TabPage(
      title: context.l.navDashboard,
      subtitle: const ServerSwitcher(),
      onRefresh: refresh,
      children: [
        const FilterBar(),
        const SizedBox(height: 16),
        for (final f in failing) ...[
          _SyncBanner(store: f.store, onTap: () => context.go('/sync')),
          const SizedBox(height: 12),
        ],
        asyncPanel(context, summary, (s) => _Headline(s: s, days: q.days, platform: q.platform), height: 260, retry: refresh),
        const SizedBox(height: 16),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SectionTitle(context.l.chartDownloads),
            switch (series) {
              AsyncData(:final value) when value.isEmpty => _Empty(),
              AsyncData(:final value) => StackedBars(series: value, bucket: q.bucket, height: w < 600 ? 200 : 260),
              AsyncError(:final error) => Text(errorText(context, error)),
              _ => const SizedBox(height: 220, child: Center(child: CircularProgressIndicator(strokeWidth: 2.4))),
            },
          ]),
        ),
        const SizedBox(height: 16),
        Flex(
          direction: twoCol ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _maybeExpand(twoCol, 3, asyncPanel(context, products, (p) => _TopProducts(rows: p.take(6).toList(), platform: q.platform), height: 300)),
            SizedBox(width: twoCol ? 16 : 0, height: twoCol ? 0 : 16),
            _maybeExpand(twoCol, 2, asyncPanel(context, countries, (c) => _TopCountries(c: c), height: 300)),
          ],
        ),
      ],
    );
  }

  static Widget _maybeExpand(bool on, int flex, Widget w) => on ? Expanded(flex: flex, child: w) : w;
}

/// Period chips + platform menu, shared by Dashboard, Products and Reviews.
class FilterBar extends ConsumerWidget {
  const FilterBar({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ref.watch(queryProvider);
    final n = ref.read(queryProvider.notifier);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        for (final d in const [7, 30, 90, 365]) ...[
          ChoiceChip(label: Text(context.periodName(d)), selected: q.days == d, onSelected: (_) => n.setDays(d)),
          const SizedBox(width: 8),
        ],
        const SizedBox(width: 4),
        PopupMenuButton<String>(
          tooltip: '',
          onSelected: (v) => n.setPlatform(v.isEmpty ? null : v),
          itemBuilder: (_) => [
            CheckedPopupMenuItem(value: '', checked: q.platform == null, child: Text(context.l.platformAll)),
            for (final p in const ['ios', 'macos', 'android'])
              CheckedPopupMenuItem(value: p, checked: q.platform == p, child: Text(context.platformName(p))),
          ],
          child: Chip(
            avatar: Icon(Icons.devices_rounded, size: 18, color: q.platform == null ? context.pal.muted : context.pal.forPlatform(q.platform!)),
            label: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(q.platform == null ? context.l.platformAll : context.platformName(q.platform!)),
              const Icon(Icons.expand_more_rounded, size: 18),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.s, required this.days, this.platform});
  final Summary s;
  final int days;
  final String? platform;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = context.pal;
    final w = MediaQuery.sizeOf(context).width;
    final split = {for (final e in s.byPlatform.entries) e.key: e.value.downloads};
    final delta = change(s.totals.downloads, s.prev.downloads);
    final hasAndroid = platform == null || platform == 'android';

    final hero = Panel(
      glow: p.heroA,
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionTitle(l.kpiDownloads),
        Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 14, runSpacing: 6, children: [
          GradientText(context.n(s.totals.downloads),
              style: TextStyle(fontSize: w < 600 ? 52 : 64, fontWeight: FontWeight.w900, height: 1, letterSpacing: -2, fontFeatures: const [FontFeature.tabularFigures()])),
          DeltaChip(delta),
        ]),
        const SizedBox(height: 6),
        Text(delta == null ? l.noPrevious : l.vsPrevious(days), style: TextStyle(color: p.muted, fontSize: 13)),
        const SizedBox(height: 18),
        PlatformSplit(values: split),
      ]),
    );

    final kpis = <Widget>[
      // Single-store metrics never on the portfolio view (Alex, asked twice): redownloads
      // exist only in App Store reports, uninstalls in practice only in Google Play ones.
      if (platform == 'ios' || platform == 'macos')
        _Kpi(label: l.kpiRedownloads, value: context.n(s.totals.redownloads), delta: change(s.totals.redownloads, s.prev.redownloads), icon: Icons.replay_rounded, color: p.ios),
      if (platform == 'android')
        _Kpi(label: l.kpiUninstalls, value: context.n(s.totals.uninstalls), delta: change(s.totals.uninstalls, s.prev.uninstalls), inverse: true, icon: Icons.remove_circle_outline_rounded, color: p.android),
      _Kpi(label: l.kpiCrashes, value: context.n(s.totals.crashes), delta: change(s.totals.crashes, s.prev.crashes), inverse: true, icon: Icons.bug_report_outlined, color: p.down, note: hasAndroid && s.totals.anrs > 0 ? 'ANR ${context.n(s.totals.anrs)}' : null),
      _RatingKpi(r: s.reviews),
    ];

    // 2 x 2 tiles; IntrinsicHeight keeps each pair the same height.
    Widget pair(List<Widget> two) => IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: two[0]),
            const SizedBox(width: 12),
            Expanded(child: two.length > 1 ? two[1] : const SizedBox.shrink()),
          ]),
        );
    final grid = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < kpis.length; i += 2) ...[
        if (i > 0) const SizedBox(height: 12),
        pair(kpis.sublist(i, (i + 2).clamp(0, kpis.length))),
      ],
    ]);

    if (w >= 1000) {
      // Wide: the tile rows share the hero's height, so one row (portfolio view: crashes +
      // rating) fills the space instead of leaving a gap under it.
      final wideGrid = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < kpis.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 12),
          Expanded(child: pair(kpis.sublist(i, (i + 2).clamp(0, kpis.length)))),
        ],
      ]);
      return IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(flex: 5, child: hero),
          const SizedBox(width: 16),
          Expanded(flex: 6, child: wideGrid),
        ]),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [hero, const SizedBox(height: 12), grid]);
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.label, required this.value, required this.icon, required this.color, this.delta, this.inverse = false, this.note});
  final String label, value;
  final IconData icon;
  final Color color;
  final double? delta;
  final bool inverse;
  final String? note;
  @override
  Widget build(BuildContext context) => Panel(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: color.withValues(alpha: .14), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 18, color: color),
            ),
            const Spacer(),
            DeltaChip(delta, inverse: inverse),
          ]),
          const SizedBox(height: 14),
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -.8, height: 1, fontFeatures: [FontFeature.tabularFigures()])),
          const SizedBox(height: 6),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.pal.muted, fontSize: 13, fontWeight: FontWeight.w600)),
          if (note != null) Text(note!, style: TextStyle(color: context.pal.muted.withValues(alpha: .8), fontSize: 11)),
        ]),
      );
}

class _RatingKpi extends StatelessWidget {
  const _RatingKpi({required this.r});
  final RatingStats r;
  @override
  Widget build(BuildContext context) => Panel(
        padding: const EdgeInsets.all(16),
        onTap: () => context.go('/reviews'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: Brand.amber.withValues(alpha: .16), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.star_rounded, size: 18, color: Brand.amber),
            ),
            const Spacer(),
            if (r.avg != null) Stars(r.avg!, size: 13),
          ]),
          const SizedBox(height: 14),
          Text(r.avg == null ? '–' : context.rating(r.avg!), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -.8, height: 1)),
          const SizedBox(height: 6),
          Text(context.l.reviewsCount(r.count), style: TextStyle(color: context.pal.muted, fontSize: 13, fontWeight: FontWeight.w600)),
        ]),
      );
}

class _TopProducts extends StatelessWidget {
  const _TopProducts({required this.rows, this.platform});
  final List<ProductRow> rows;
  final String? platform;
  @override
  Widget build(BuildContext context) => Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle(context.l.topProducts, trailing: TextButton(onPressed: () => context.go('/products'), child: Text(context.l.seeAll))),
          if (rows.isEmpty) _Empty(),
          for (final (i, r) in rows.indexed) ProductLine(row: r, rank: i + 1, platform: platform),
        ]),
      );
}

class ProductLine extends StatelessWidget {
  const ProductLine({super.key, required this.row, this.rank, this.platform});
  final ProductRow row;
  final int? rank;
  final String? platform;
  @override
  Widget build(BuildContext context) {
    final t = platform == null ? row.totals : (row.byPlatform[platform] ?? const Totals());
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetail(row: row))),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(children: [
          if (rank != null)
            SizedBox(width: 22, child: Text('$rank', style: TextStyle(color: context.pal.muted, fontWeight: FontWeight.w800, fontSize: 13))),
          AppIcon(url: row.icon, name: row.name, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(row.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Wrap(spacing: 5, children: [for (final p in row.platforms) PlatformDot(p)]),
            ]),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(context.n(t.downloads), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, fontFeatures: [FontFeature.tabularFigures()])),
            if (platform == null) DeltaChip(change(row.totals.downloads, row.prev.downloads)),
          ]),
        ]),
      ),
    );
  }
}

class _TopCountries extends StatelessWidget {
  const _TopCountries({required this.c});
  final Countries c;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final max = c.rows.isEmpty ? 1 : c.rows.first.value.clamp(1, 1 << 31);
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SectionTitle(context.l.topCountries),
        if (c.rows.isEmpty) _Empty(),
        for (final r in c.rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Text(flag(r.country), style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Expanded(child: Text(countryName(context, r.country), style: const TextStyle(fontWeight: FontWeight.w600))),
                Text(context.n(r.value), style: const TextStyle(fontWeight: FontWeight.w800, fontFeatures: [FontFeature.tabularFigures()])),
                SizedBox(width: 52, child: Text(c.total == 0 ? '' : context.pct(r.value / c.total), textAlign: TextAlign.right, style: TextStyle(color: p.muted, fontSize: 12))),
              ]),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: r.value / max,
                  minHeight: 5,
                  backgroundColor: p.line.withValues(alpha: .5),
                  valueColor: AlwaysStoppedAnimation(Color.lerp(p.heroA, p.heroB, 1 - r.value / max)!),
                ),
              ),
            ]),
          ),
      ]),
    );
  }
}

class _SyncBanner extends StatelessWidget {
  const _SyncBanner({required this.store, required this.onTap});
  final String store;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Panel(
        glow: context.pal.down,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        onTap: onTap,
        child: Row(children: [
          Icon(Icons.sync_problem_rounded, color: context.pal.down),
          const SizedBox(width: 12),
          Expanded(child: Text(context.l.syncFailedBanner(context.storeName(store)), style: const TextStyle(fontWeight: FontWeight.w700))),
          const Icon(Icons.chevron_right_rounded),
        ]),
      );
}

class _Empty extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Center(child: Text(context.l.noData, style: TextStyle(color: context.pal.muted))),
      );
}
