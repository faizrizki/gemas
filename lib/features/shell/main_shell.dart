import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../shared/widgets.dart';

const _tabs = [
  ('Beranda', 'nav_beranda'),
  ('Layanan', 'nav_layanan'),
  ('Edukasi', 'nav_edukasi'),
  ('Belanja', 'nav_belanja'),
];

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final active = Theme.of(context).colorScheme.primary;
    final inactive = dark ? Colors.white60 : const Color(0xFF8A8A8A);
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: dark ? AppColors.darkSurface : Colors.white,
          boxShadow: const [
            BoxShadow(
              color: Color(0x140164E5),
              blurRadius: 8,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                for (final (i, (label, icon)) in _tabs.indexed)
                  Expanded(
                    child: Semantics(
                      selected: i == shell.currentIndex,
                      button: true,
                      child: InkWell(
                        onTap: () => shell.goBranch(
                          i,
                          initialLocation: i == shell.currentIndex,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppIcon(
                                icon,
                                color: i == shell.currentIndex
                                    ? active
                                    : inactive,
                              ),
                              const SizedBox(height: 4),
                              // Label navigasi tidak ikut membesar tanpa batas.
                              MediaQuery.withClampedTextScaling(
                                maxScaleFactor: 1.3,
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: i == shell.currentIndex
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                    color: i == shell.currentIndex
                                        ? active
                                        : inactive,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
