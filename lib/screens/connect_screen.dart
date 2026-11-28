import 'dart:math';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/services.dart' show Clipboard;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../api/client.dart';
import '../core/format.dart';
import '../core/pairing.dart';
import '../core/state.dart';
import '../ui/shell.dart';
import '../theme/tokens.dart';
import '../ui/widgets.dart';
import 'scan_screen.dart';

/// First screen without a server, and "Add server" later. Three ways in: scan
/// the QR code from the web UI (My profile -> API tokens -> Pair a device),
/// open or paste its oxilytics://pair link, or type the address and a token.
class ConnectScreen extends ConsumerStatefulWidget {
  const ConnectScreen({super.key, this.asPage = false, this.fromLink = false});
  final bool asPage;

  /// Opened by a pairing deep link while a server is already set up: offers a
  /// way back instead of trapping the user here.
  final bool fromLink;
  @override
  ConsumerState<ConnectScreen> createState() => _ConnectState();
}

class _ConnectState extends ConsumerState<ConnectScreen> {
  final _url = TextEditingController();
  final _token = TextEditingController();
  final _name = TextEditingController();
  bool _insecure = false, _busy = false, _hide = true;
  String? _error;

  static bool get canScan =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _takePending());
  }

  void _takePending() {
    final p = ref.read(pendingPairProvider);
    if (p == null || !mounted) return;
    _usePairing(p);
  }

  void _usePairing(Pairing p) {
    _url.text = p.server;
    _token.text = p.token;
    _insecure = p.server.startsWith('http://');
    _connect();
  }

  Future<void> _scan() async {
    final p = await Navigator.of(context).push<Pairing>(MaterialPageRoute(builder: (_) => const ScanScreen(), fullscreenDialog: true));
    if (p != null && mounted) _usePairing(p);
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final p = parsePairLink(data?.text);
    if (p == null) {
      setState(() => _error = context.l.pairPasteNothing);
      return;
    }
    _usePairing(p);
  }

  void _leave() {
    ref.read(pendingPairProvider.notifier).clear();
    if (widget.asPage) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _url.dispose();
    _token.dispose();
    _name.dispose();
    super.dispose();
  }

  static bool _isLocal(String host) =>
      host == 'localhost' ||
      host.endsWith('.local') ||
      host.startsWith('127.') ||
      host.startsWith('10.') ||
      host.startsWith('192.168.') ||
      RegExp(r'^172\.(1[6-9]|2\d|3[01])\.').hasMatch(host);

  Future<void> _connect() async {
    final l = context.l;
    var raw = _url.text.trim();
    // A pairing link pasted into the address field works too.
    final link = parsePairLink(raw);
    if (link != null) {
      raw = link.server;
      _url.text = link.server;
      _token.text = link.token;
    }
    if (raw.isNotEmpty && !raw.contains('://')) raw = 'https://$raw';
    final uri = Uri.tryParse(raw);
    if (uri == null || uri.host.isEmpty || !(uri.scheme == 'https' || uri.scheme == 'http')) {
      setState(() => _error = l.errInvalidUrl);
      return;
    }
    if (uri.scheme == 'http' && !(_insecure && _isLocal(uri.host))) {
      setState(() => _error = l.errHttpsOnly);
      return;
    }
    final base = uri.replace(path: '', query: null, fragment: null).toString().replaceAll(RegExp(r'[/?#]+$'), '');
    setState(() {
      _busy = true;
      _error = null;
    });
    final c = OxiClient(baseUrl: base, token: _token.text.trim());
    try {
      final info = await c.probe();
      if (serverTooOld(info.version)) {
        if (mounted) setState(() => _error = l.errServerTooOld(info.version, minServerVersion));
        return;
      }
      final id = '${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(1 << 20)}';
      await ref.read(serversProvider.notifier).add(Server(
            id: id,
            name: _name.text.trim().isEmpty ? uri.host : _name.text.trim(),
            url: base,
            token: _token.text.trim(),
            version: info.version,
          ));
      ref.read(pendingPairProvider.notifier).clear();
      if (mounted && widget.asPage) Navigator.of(context).pop();
    } on Object catch (e) {
      if (mounted) setState(() => _error = errorText(context, e));
    } finally {
      c.close();
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = context.pal;
    ref.listen(pendingPairProvider, (_, next) {
      if (next != null) _usePairing(next);
    });
    final form = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: AutofillGroup(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Center(child: AppMark(size: 72)),
              const SizedBox(height: 22),
              GradientText(l.appTitle, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: -1.2, height: 1)),
              const SizedBox(height: 10),
              Text(l.connectTitle, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(l.connectLead, style: TextStyle(color: p.muted, height: 1.45)),
              const SizedBox(height: 26),
              Panel(
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(colors: [Brand.blue, Brand.magenta]),
                      ),
                      child: const Icon(Icons.qr_code_2_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l.pairTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      const SizedBox(height: 2),
                      Text(l.pairLead, style: TextStyle(color: p.muted, fontSize: 13, height: 1.35)),
                    ])),
                  ]),
                  const SizedBox(height: 16),
                  if (canScan) ...[
                    FilledButton.icon(
                      onPressed: _busy ? null : _scan,
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      label: Text(l.pairScan),
                    ),
                    const SizedBox(height: 10),
                  ],
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _paste,
                    icon: const Icon(Icons.content_paste_rounded),
                    label: Text(l.pairPaste),
                  ),
                ]),
              ),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(child: Divider(color: p.line)),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(l.pairOrManual, style: TextStyle(color: p.muted, fontSize: 13))),
                Expanded(child: Divider(color: p.line)),
              ]),
              const SizedBox(height: 18),
              Panel(
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  TextField(
                    controller: _url,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    autofillHints: const [AutofillHints.url],
                    decoration: InputDecoration(labelText: l.connectUrl, hintText: l.connectUrlHint, prefixIcon: const Icon(Icons.dns_outlined)),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _token,
                    obscureText: _hide,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: l.connectToken,
                      hintText: l.connectTokenHint,
                      prefixIcon: const Icon(Icons.key_rounded),
                      suffixIcon: IconButton(icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setState(() => _hide = !_hide)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(controller: _name, decoration: InputDecoration(labelText: l.connectName, hintText: l.connectNameHint, prefixIcon: const Icon(Icons.label_outline_rounded))),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _insecure,
                    onChanged: (v) => setState(() => _insecure = v),
                    title: Text(l.connectAllowInsecure, style: TextStyle(fontSize: 13, color: p.muted)),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 6),
                    Text(_error!, style: TextStyle(color: p.down, fontWeight: FontWeight.w600)),
                  ],
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: _busy ? null : _connect,
                    child: _busy
                        ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.2)), const SizedBox(width: 10), Text(l.connectChecking)])
                        : Text(l.connectButton),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.info_outline_rounded, size: 18, color: p.muted),
                const SizedBox(width: 8),
                Expanded(child: Text(l.connectHelp, style: TextStyle(color: p.muted, fontSize: 13, height: 1.4))),
              ]),
            ]),
          ),
        ),
      ),
    );
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: widget.asPage || widget.fromLink
          ? AppBar(leading: widget.fromLink ? IconButton(tooltip: context.l.pairCancel, icon: const Icon(Icons.close_rounded), onPressed: _leave) : null)
          : null,
      extendBodyBehindAppBar: true,
      body: GlowBackground(child: SafeArea(child: form)),
    );
  }
}
