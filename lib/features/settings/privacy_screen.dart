import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const privacyAsset = 'docs/KEBIJAKAN_PRIVASI.md';

/// Menampilkan kebijakan privasi dari file yang sama dengan di repository.
class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  late final Future<String> _text = rootBundle.loadString(privacyAsset);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Kebijakan Privasi')),
      body: FutureBuilder(
        future: _text,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox.shrink();
          // Cukup untuk judul (#, ##) dan paragraf; butir "- " jadi "• ".
          final blocks = snapshot.data!
              .replaceAll('\r\n', '\n')
              .split('\n')
              .where((l) => l.trim().isNotEmpty);
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              for (final line in blocks)
                Padding(
                  padding: EdgeInsets.only(
                    top: line.startsWith('#') ? 12 : 0,
                    bottom: 6,
                  ),
                  child: line.startsWith('## ')
                      ? Text(line.substring(3), style: theme.titleMedium)
                      : line.startsWith('# ')
                      ? Text(line.substring(2), style: theme.titleLarge)
                      : Text(
                          line.startsWith('- ')
                              ? '• ${line.substring(2)}'
                              : line,
                        ),
                ),
            ],
          );
        },
      ),
    );
  }
}
