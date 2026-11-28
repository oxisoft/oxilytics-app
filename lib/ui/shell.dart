import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/data.dart';
import '../core/format.dart';
import '../core/state.dart';
import '../theme/tokens.dart';
import 'widgets.dart';

/// Bottom navigation on phones, a side rail with the brand on tablets and desktop.
class Shell extends ConsumerWidget {
  const Shell({super.key, required this.nav});
  final StatefulNavigationShell nav;

  static const wide = 840.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final items = [
      (Icons.space_dashboard_outlined, Icons.space_dashboard_rounded, l.navDashboard),
      (Icons.apps_outlined, Icons.apps_rounded, l.navProducts),
      (Icons.reviews_outlined, Icons.reviews_rounded, l.navReviews),
      (Icons.sync_outlined, Icons.sync_rounded, l.navSync),
      (Icons.tune_outlined, Icons.tune_rounded, l.navSettings),
    ];
    final offline = ref.watch(offlineProvider);
    final body = Column(children: [
      if (offline != null) _OfflineBar(at: offline),
      Expanded(child: nav),
    ]);
    void go(int i) => nav.goBranch(i, initialLocation: i == nav.currentIndex);

    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < wide) {
        return Scaffold(
          body: GlowBackground(child: body),
          bottomNavigationBar: NavigationBar(
            selectedIndex: nav.currentIndex,
            onDestinationSelected: go,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [for (final it in items) NavigationDestination(icon: Icon(it.$1), selectedIcon: Icon(it.$2), label: it.$3)],
          ),
        );
      }
      return Scaffold(
        body: GlowBackground(
          child: Row(children: [
            SafeArea(
              child: NavigationRail(
                extended: c.maxWidth >= 1180,
                minExtendedWidth: 220,
                selectedIndex: nav.currentIndex,
                onDestinationSelected: go,
                leading: Padding(padding: const EdgeInsets.fromLTRB(8, 18, 8, 26), child: _Brand(extended: c.maxWidth >= 1180)),
                destinations: [for (final it in items) NavigationRailDestination(icon: Icon(it.$1), selectedIcon: Icon(it.$2), label: Text(it.$3))],
              ),
            ),
            VerticalDivider(width: 1, color: context.pal.line),
            Expanded(child: body),
          ]),
        ),
      );
    });
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.extended});
  final bool extended;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        const AppMark(size: 36),
        if (extended) ...[
          const SizedBox(width: 12),
          Text('OxiLytics', style: Theme.of(context).textTheme.titleLarge),
        ],
      ]);
}

/// The OxiLytics mark: rising line on a blue tile (same as the web favicon).
class AppMark extends StatelessWidget {
  const AppMark({super.key, this.size = 40});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * .26),
          gradient: const LinearGradient(colors: [Color(0xFF6366F1), Brand.blue], begin: Alignment.topLeft, end: Alignment.bottomRight),
          boxShadow: [BoxShadow(color: Brand.blue.withValues(alpha: .45), blurRadius: size * .5, spreadRadius: -size * .1)],
        ),
        child: CustomPaint(painter: _MarkPainter()),
      );
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * .08
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final k = s.width / 32;
    c.drawPath(
        Path()
          ..moveTo(8 * k, 22 * k)
          ..lineTo(13 * k, 14 * k)
          ..lineTo(17 * k, 19 * k)
          ..lineTo(20 * k, 15 * k)
          ..lineTo(24 * k, 22 * k),
        p);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _OfflineBar extends StatelessWidget {
  const _OfflineBar({required this.at});
  final DateTime at;
  @override
  Widget build(BuildContext context) => Material(
        color: context.pal.android.withValues(alpha: .16),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(children: [
              Icon(Icons.cloud_off_rounded, size: 18, color: context.pal.android),
              const SizedBox(width: 10),
              Expanded(child: Text('${context.l.offline} · ${context.l.asOf(context.dateTime(at))}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
            ]),
          ),
        ),
      );
}

/// Page scaffold for a tab: big title, optional actions, scrollable body with pull to refresh.
class TabPage extends StatelessWidget {
  const TabPage({super.key, required this.title, required this.children, this.onRefresh, this.actions = const [], this.subtitle});
  final String title;
  final Widget? subtitle;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final pad = w < 600 ? 16.0 : 28.0;
    final list = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverSafeArea(
          bottom: false,
          sliver: SliverPadding(
            padding: EdgeInsets.fromLTRB(pad, 18, pad, 6),
            sliver: SliverToBoxAdapter(
              child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: Theme.of(context).textTheme.headlineMedium),
                    if (subtitle != null) Padding(padding: const EdgeInsets.only(top: 2), child: subtitle!),
                  ]),
                ),
                ...actions,
              ]),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(pad, 12, pad, 32),
          sliver: SliverList.list(children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
              ),
            ),
          ]),
        ),
      ],
    );
    return onRefresh == null ? list : RefreshIndicator(onRefresh: onRefresh!, child: list);
  }
}

/// Server name in the page subtitle; tap to switch when there are several.
class ServerSwitcher extends ConsumerWidget {
  const ServerSwitcher({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final st = ref.watch(serversProvider);
    final s = st.active;
    if (s == null) return const SizedBox.shrink();
    final label = Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 7, height: 7, decoration: BoxDecoration(color: context.pal.up, shape: BoxShape.circle, boxShadow: [BoxShadow(color: context.pal.up.withValues(alpha: .6), blurRadius: 6)])),
      const SizedBox(width: 7),
      Text(s.name, style: TextStyle(color: context.pal.muted, fontWeight: FontWeight.w600)),
      if (st.servers.length > 1) Icon(Icons.expand_more_rounded, size: 18, color: context.pal.muted),
    ]);
    if (st.servers.length < 2) return label;
    return PopupMenuButton<String>(
      tooltip: '',
      onSelected: (id) => ref.read(serversProvider.notifier).select(id),
      itemBuilder: (_) => [for (final x in st.servers) CheckedPopupMenuItem(value: x.id, checked: x.id == s.id, child: Text(x.name))],
      child: label,
    );
  }
}
