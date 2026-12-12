import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/app_store.dart';
import '../../data/logic/chatbot.dart';
import '../shared/widgets.dart';
import '../shell/coming_soon.dart';

class _Msg {
  const _Msg.user(this.text) : user = true, links = const [], urgent = false;
  const _Msg.bot(this.text, {this.links = const [], this.urgent = false})
    : user = false;
  final bool user;
  final String text;
  final List<BotLink> links;
  final bool urgent;
}

const _tabRoutes = {'/home', '/layanan', '/edukasi', '/belanja'};

/// ChatBot offline: menjawab dari materi di aplikasi, tanpa internet. Percakapan
/// hanya disimpan di memori selama layar terbuka.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _messages = <_Msg>[];

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String raw) {
    final q = raw.trim();
    if (q.isEmpty) return;
    final children = ref.read(appStoreProvider).children;
    final age = children.isEmpty ? null : children.first.ageMonths();
    final r = answerQuestion(q, ageMonths: age);
    setState(() {
      _messages
        ..add(_Msg.user(q))
        ..add(_Msg.bot(r.text, links: r.links, urgent: r.urgent));
      _input.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _open(String route) =>
      _tabRoutes.contains(route) ? context.go(route) : context.push(route);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: .12),
              child: Icon(
                Icons.smart_toy_outlined,
                size: 20,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            const Text('ChatBot'),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              children: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text('Hari ini', style: theme.textTheme.bodySmall),
                  ),
                ),
                _Bubble(
                  user: false,
                  child: const Text(
                    'Halo Bunda, Saya Asisten Gemas! Saya menjawab dari materi '
                    'di aplikasi, tanpa internet. Silakan pilih atau ketik '
                    'pertanyaan.',
                  ),
                ),
                const SizedBox(height: 8),
                _QuickCards(
                  onAr: () => showComingSoon(context, 'AR Pengukuran'),
                  onPosyandu: () => context.push('/posyandu'),
                  onMenu: () => _send('Ide menu MPASI'),
                ),
                const SizedBox(height: 12),
                for (final m in _messages) _MessageView(m, onLink: _open),
                if (_messages.isEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 0,
                    children: [
                      for (final q in suggestedQuestions)
                        ActionChip(label: Text(q), onPressed: () => _send(q)),
                    ],
                  ),
                ],
                const SampleNotice(
                  'Jawaban otomatis dari materi aplikasi, bukan diagnosis, '
                  'dan belum ditinjau tenaga kesehatan. Untuk keluhan, '
                  'tanyakan ke tenaga kesehatan.',
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: TextField(
                controller: _input,
                textInputAction: TextInputAction.send,
                onSubmitted: _send,
                decoration: InputDecoration(
                  hintText: 'Ketikkan pesan',
                  filled: true,
                  fillColor: theme.brightness == Brightness.dark
                      ? Colors.white10
                      : const Color(0xFFEDEDED),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    tooltip: 'Kirim',
                    icon: Icon(Icons.send, color: theme.colorScheme.primary),
                    onPressed: () => _send(_input.text),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.user, required this.child});
  final bool user;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .8,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: user
                ? primary
                : (dark ? Colors.white12 : const Color(0xFFEDEDED)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: user ? Colors.white : null),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView(this.m, {required this.onLink});
  final _Msg m;
  final void Function(String route) onLink;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: m.user
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          _Bubble(
            user: m.user,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (m.urgent)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.warning_amber, size: 18, color: Colors.red),
                        SizedBox(width: 4),
                        Text(
                          'Perhatian',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                Text(m.text),
              ],
            ),
          ),
          if (m.links.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final l in m.links)
                    ActionChip(
                      avatar: const Icon(Icons.open_in_new, size: 16),
                      label: Text(l.label),
                      onPressed: () => onLink(l.route),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _QuickCards extends StatelessWidget {
  const _QuickCards({
    required this.onAr,
    required this.onPosyandu,
    required this.onMenu,
  });
  final VoidCallback onAr, onPosyandu, onMenu;

  @override
  Widget build(BuildContext context) {
    Widget card(IconData icon, String label, VoidCallback onTap) => Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            decoration: BoxDecoration(
              color: const Color(0x1A2396FE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Row(
      children: [
        card(Icons.straighten, 'AR Pengukuran', onAr),
        const SizedBox(width: 8),
        card(Icons.place_outlined, 'Posyandu Terdekat', onPosyandu),
        const SizedBox(width: 8),
        card(Icons.restaurant_menu, 'Ide Menu MPASI', onMenu),
      ],
    );
  }
}
