import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../api/models.dart';
import '../core/data.dart';
import '../core/format.dart';
import '../ui/shell.dart';
import '../theme/tokens.dart';
import '../ui/widgets.dart';

class SyncScreen extends ConsumerWidget {
  const SyncScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final st = ref.watch(syncStatusProvider);
    final runs = ref.watch(syncRunsProvider);
    final w = MediaQuery.sizeOf(context).width;
    return TabPage(
      title: context.l.syncTitle,
      subtitle: const ServerSwitcher(),
      onRefresh: () async {
        ref.invalidate(syncStatusProvider);
        ref.invalidate(syncRunsProvider);
      },
      children: [
        asyncPanel(context, st, (s) {
          final cards = [for (final x in s.stores.where((x) => x.configured)) _StoreCard(s: x)];
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (w >= 760)
              IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final (i, c) in cards.indexed) ...[if (i > 0) const SizedBox(width: 14), Expanded(child: c)]]))
            else
              for (final c in cards) Padding(padding: const EdgeInsets.only(bottom: 12), child: c),
            const SizedBox(height: 14),
            if (s.nextScheduled != null)
              Panel(
                child: Row(children: [
                  Icon(Icons.schedule_rounded, color: context.pal.heroA),
                  const SizedBox(width: 12),
                  Expanded(child: Text(context.l.syncNext, style: const TextStyle(fontWeight: FontWeight.w600))),
                  const SizedBox(width: 12),
                  Text(context.dateTime(s.nextScheduled!), style: const TextStyle(fontWeight: FontWeight.w800)),
                ]),
              ),
          ]);
        }, height: 160),
        const SizedBox(height: 22),
        SectionTitle(context.l.syncHistory),
        asyncPanel(context, runs, (list) => Panel(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
              child: Column(children: [
                for (final (i, r) in list.indexed) ...[if (i > 0) const Divider(indent: 14, endIndent: 14), _RunRow(r: r)],
              ]),
            )),
        const SizedBox(height: 16),
        Text(context.l.syncReadOnlyNote, textAlign: TextAlign.center, style: TextStyle(color: context.pal.muted, fontSize: 12.5)),
      ],
    );
  }
}

(Color, IconData, String) _status(BuildContext context, String s) {
  final p = context.pal;
  final l = context.l;
  return switch (s) {
    'succeeded' => (p.up, Icons.check_circle_rounded, l.syncSucceeded),
    'failed' => (p.down, Icons.error_rounded, l.syncFailed),
    'running' || 'queued' => (p.heroA, Icons.autorenew_rounded, l.syncRunning),
    _ => (p.android, Icons.warning_rounded, l.syncPartial),
  };
}

class _StoreCard extends StatelessWidget {
  const _StoreCard({required this.s});
  final StoreSync s;
  @override
  Widget build(BuildContext context) {
    final run = s.running ?? s.last;
    final (c, icon, label) = run == null ? (context.pal.muted, Icons.remove_circle_outline, context.l.syncNever) : _status(context, run.status);
    return Panel(
      glow: run?.failed == true ? context.pal.down : null,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(s.store == 'googleplay' ? Icons.android_rounded : Icons.apple_rounded, color: s.store == 'googleplay' ? context.pal.android : context.pal.ios),
          const SizedBox(width: 10),
          Expanded(child: Text(context.storeName(s.store), style: Theme.of(context).textTheme.titleMedium)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(color: c.withValues(alpha: .14), borderRadius: BorderRadius.circular(9)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 15, color: c), const SizedBox(width: 5), Text(label, style: TextStyle(color: c, fontWeight: FontWeight.w800, fontSize: 12))]),
          ),
        ]),
        if (run != null) ...[
          const SizedBox(height: 16),
          Text(context.l.syncLast, style: TextStyle(color: context.pal.muted, fontSize: 12)),
          Text(run.finishedAt != null ? context.dateTime(run.finishedAt!) : (run.startedAt != null ? context.dateTime(run.startedAt!) : '–'),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 8),
          Text('${context.l.syncApps(run.appsDone, run.appsTotal)} · ${context.l.syncRows(run.rows)}', style: TextStyle(color: context.pal.muted, fontSize: 13)),
          if (run.error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(run.error!, style: TextStyle(color: context.pal.down, fontSize: 12.5))),
        ],
      ]),
    );
  }
}

class _RunRow extends StatelessWidget {
  const _RunRow({required this.r});
  final SyncRun r;
  @override
  Widget build(BuildContext context) {
    final (c, icon, _) = _status(context, r.status);
    final dur = r.startedAt != null && r.finishedAt != null ? r.finishedAt!.difference(r.startedAt!) : null;
    return ListTile(
      leading: Icon(icon, color: c),
      title: Text('${context.storeName(r.store)} · ${r.startedAt == null ? '' : context.dateTime(r.startedAt!)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      subtitle: Text(r.error ?? '${context.l.syncApps(r.appsDone, r.appsTotal)} · ${context.l.syncRows(r.rows)}', maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: dur == null ? null : Text(dur.inMinutes > 0 ? '${dur.inMinutes}m ${dur.inSeconds % 60}s' : '${dur.inSeconds}s', style: TextStyle(color: context.pal.muted, fontSize: 12)),
    );
  }
}
