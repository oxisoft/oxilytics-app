import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../api/models.dart';
import '../core/data.dart';
import '../core/format.dart';
import '../core/state.dart';
import '../theme/tokens.dart';
import '../ui/shell.dart';
import '../ui/widgets.dart';
import 'dashboard_screen.dart';

class RatingFilter extends Notifier<int?> {
  @override
  int? build() => null;
  void set(int? v) => state = v;
}

final ratingFilterProvider = NotifierProvider<RatingFilter, int?>(RatingFilter.new);

class ReviewsScreen extends ConsumerWidget {
  const ReviewsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ref.watch(queryProvider);
    final rating = ref.watch(ratingFilterProvider);
    final list = ref.watch(reviewsProvider((q: q, ratings: rating == null ? const [] : [rating])));
    final summary = ref.watch(summaryProvider(q));
    final w = MediaQuery.sizeOf(context).width;
    return TabPage(
      title: context.l.reviewsTitle,
      subtitle: const ServerSwitcher(),
      onRefresh: () async => ref.invalidate(reviewsProvider),
      children: [
        const FilterBar(),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            ChoiceChip(label: Text(context.l.filterAllRatings), selected: rating == null, onSelected: (_) => ref.read(ratingFilterProvider.notifier).set(null)),
            for (var s = 5; s >= 1; s--) ...[
              const SizedBox(width: 8),
              ChoiceChip(
                label: Row(mainAxisSize: MainAxisSize.min, children: [Text('$s'), const SizedBox(width: 3), const Icon(Icons.star_rounded, size: 16, color: Brand.amber)]),
                selected: rating == s,
                onSelected: (_) => ref.read(ratingFilterProvider.notifier).set(s),
              ),
            ],
          ]),
        ),
        const SizedBox(height: 16),
        if (summary.value case final s? when s.reviews.count > 0) ...[_Histogram(r: s.reviews), const SizedBox(height: 16)],
        asyncPanel(context, list, (rows) {
          if (rows.isEmpty) return Panel(child: Text(context.l.reviewsEmpty));
          final cols = w >= 1100 ? 2 : 1;
          return LayoutBuilder(builder: (context, c) {
            final tw = (c.maxWidth - 14 * (cols - 1)) / cols;
            return Wrap(spacing: 14, runSpacing: 14, children: [for (final r in rows) SizedBox(width: tw, child: ReviewCard(r: r))]);
          });
        }, height: 300),
      ],
    );
  }
}

class _Histogram extends StatelessWidget {
  const _Histogram({required this.r});
  final RatingStats r;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final max = r.histogram.values.fold<int>(1, (a, b) => b > a ? b : a);
    return Panel(
      child: Row(children: [
        Column(children: [
          Text(r.avg == null ? '–' : context.rating(r.avg!), style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w900, height: 1)),
          const SizedBox(height: 6),
          if (r.avg != null) Stars(r.avg!, size: 16),
          const SizedBox(height: 4),
          Text(context.l.reviewsCount(r.count), style: TextStyle(color: p.muted, fontSize: 12)),
        ]),
        const SizedBox(width: 24),
        Expanded(
          child: Column(children: [
            for (var s = 5; s >= 1; s--)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  SizedBox(width: 14, child: Text('$s', style: TextStyle(color: p.muted, fontSize: 12, fontWeight: FontWeight.w700))),
                  const SizedBox(width: 6),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (r.histogram[s] ?? 0) / max,
                        minHeight: 7,
                        backgroundColor: p.line.withValues(alpha: .5),
                        valueColor: const AlwaysStoppedAnimation(Brand.amber),
                      ),
                    ),
                  ),
                  SizedBox(width: 34, child: Text(context.n(r.histogram[s] ?? 0), textAlign: TextAlign.right, style: TextStyle(color: p.muted, fontSize: 12))),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}

class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.r});
  final Review r;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final text = [r.title, r.body].whereType<String>().where((s) => s.trim().isNotEmpty).toList();
    final low = r.rating <= 2;
    return Panel(
      glow: low ? p.down : null,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Stars(r.rating.toDouble(), size: 16),
          const SizedBox(width: 10),
          PlatformDot(r.platform),
          const Spacer(),
          Text(context.date(r.createdAt), style: TextStyle(color: p.muted, fontSize: 12)),
        ]),
        const SizedBox(height: 10),
        if (text.isEmpty)
          Text(context.l.reviewNoText, style: TextStyle(color: p.muted, fontStyle: FontStyle.italic))
        else ...[
          if (r.title != null && r.title!.trim().isNotEmpty) Text(r.title!, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          if (r.body != null && r.body!.trim().isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(r.body!, style: const TextStyle(height: 1.4))),
        ],
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text(r.appName, style: TextStyle(color: p.muted, fontSize: 12, fontWeight: FontWeight.w600)),
          if (r.appVersion != null) Text(context.l.reviewVersion(r.appVersion!), style: TextStyle(color: p.muted, fontSize: 12)),
          if (r.country != null) Text('${flag(r.country!)} ${r.country}', style: TextStyle(color: p.muted, fontSize: 12)),
          if (r.author != null) Text(r.author!, style: TextStyle(color: p.muted, fontSize: 12)),
        ]),
        if (r.reply != null) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: p.panelHi, borderRadius: BorderRadius.circular(12), border: Border(left: BorderSide(color: p.heroA, width: 3))),
            child: Text(r.reply!, style: TextStyle(color: p.muted, fontSize: 13)),
          ),
        ],
      ]),
    );
  }
}
