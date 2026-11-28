import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/state.dart';
import '../ui/shell.dart';
import '../theme/tokens.dart';
import '../ui/widgets.dart';
import 'connect_screen.dart';

const appVersion = '0.1.0';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final st = ref.watch(serversProvider);
    final prefs = ref.watch(appPrefsProvider);
    final pn = ref.read(appPrefsProvider.notifier);
    final active = st.active;
    return TabPage(
      title: l.settingsTitle,
      children: [
        SectionTitle(l.settingsServers),
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          child: Column(children: [
            for (final s in st.servers)
              ListTile(
                leading: Icon(Icons.dns_rounded, color: s.id == active?.id ? context.pal.heroA : context.pal.muted),
                title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text([s.host, if (s.version.isNotEmpty) l.serverVersion(s.version)].join(' · ')),
                onTap: () => ref.read(serversProvider.notifier).select(s.id),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (s.id == active?.id) PlatformTag(text: l.settingsActive),
                  IconButton(
                    tooltip: l.settingsRemove,
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (c) => AlertDialog(
                          content: Text(l.settingsRemoveConfirm(s.name)),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
                            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.settingsRemove)),
                          ],
                        ),
                      );
                      if (ok == true) await ref.read(serversProvider.notifier).remove(s.id);
                    },
                  ),
                ]),
              ),
            ListTile(
              leading: Icon(Icons.add_circle_outline_rounded, color: context.pal.heroA),
              title: Text(l.settingsAddServer, style: TextStyle(color: context.pal.heroA, fontWeight: FontWeight.w700)),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ConnectScreen(asPage: true))),
            ),
          ]),
        ),
        const SizedBox(height: 22),
        SectionTitle(l.settingsAppearance),
        Panel(
          child: SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: ThemeMode.system, icon: const Icon(Icons.brightness_auto_rounded), label: Text(l.themeSystem)),
              ButtonSegment(value: ThemeMode.light, icon: const Icon(Icons.light_mode_rounded), label: Text(l.themeLight)),
              ButtonSegment(value: ThemeMode.dark, icon: const Icon(Icons.dark_mode_rounded), label: Text(l.themeDark)),
            ],
            selected: {prefs.theme},
            onSelectionChanged: (v) => pn.setTheme(v.first),
          ),
        ),
        const SizedBox(height: 22),
        SectionTitle(l.settingsLanguage),
        Panel(
          child: SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: '', label: Text(l.languageSystem)),
              const ButtonSegment(value: 'en', label: Text('English')),
              const ButtonSegment(value: 'ru', label: Text('Русский')),
            ],
            selected: {prefs.locale?.languageCode ?? ''},
            onSelectionChanged: (v) => pn.setLocale(v.first.isEmpty ? null : Locale(v.first)),
          ),
        ),
        const SizedBox(height: 22),
        SectionTitle(l.settingsAbout),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const AppMark(size: 44),
              const SizedBox(width: 14),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.appTitle, style: Theme.of(context).textTheme.titleLarge),
                Text(l.appVersion(appVersion), style: TextStyle(color: context.pal.muted)),
              ]),
            ]),
            const SizedBox(height: 14),
            Text(l.aboutText, style: TextStyle(color: context.pal.muted, height: 1.45)),
            const SizedBox(height: 12),
            SelectableText('github.com/oxisoft/oxilytics-app  ·  oxilytics.com', style: TextStyle(color: context.pal.heroA, fontWeight: FontWeight.w600)),
          ]),
        ),
      ],
    );
  }
}

class PlatformTag extends StatelessWidget {
  const PlatformTag({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: context.pal.up.withValues(alpha: .14), borderRadius: BorderRadius.circular(8)),
        child: Text(text, style: TextStyle(color: context.pal.isDark ? context.pal.up : context.pal.up, fontWeight: FontWeight.w800, fontSize: 11.5)),
      );
}
