import 'package:flutter/material.dart';

const _width = 390.0;
const _minHeight = 640.0, _maxHeight = 844.0;
const _bezel = 10.0;

/// Ruang di atas layar, pengganti status bar HP.
const _statusBar = 32.0;

/// Di layar lebar, tampilkan aplikasi dalam bingkai seukuran HP. Di browser HP
/// aplikasi memenuhi layar seperti biasa.
class DemoFrame extends StatelessWidget {
  const DemoFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    if (mq.size.shortestSide < 600) return child;

    return ColoredBox(
      color: const Color(0xFF0F172A),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Gemas • Demo portofolio • data contoh, bukan alat medis',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontFamily: 'Poppins',
                decoration: TextDecoration.none,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              // Di layar pendek bingkainya diperpendek, bukan diperkecil,
              // agar tulisannya tetap terbaca.
              child: LayoutBuilder(
                builder: (context, box) => FittedBox(
                  child: _device(
                    mq,
                    Size(
                      _width,
                      (box.maxHeight - 2 * _bezel).clamp(
                        _minHeight,
                        _maxHeight,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _device(MediaQueryData mq, Size screen) {
    const inset = EdgeInsets.only(top: _statusBar);
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(44),
      ),
      padding: const EdgeInsets.all(_bezel),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: SizedBox.fromSize(
          size: screen,
          child: Stack(
            children: [
              MediaQuery(
                data: mq.copyWith(
                  size: screen,
                  padding: inset,
                  viewPadding: inset,
                ),
                child: child,
              ),
              const Positioned(
                top: 10,
                left: 0,
                right: 0,
                child: Center(
                  child: SizedBox(
                    width: 14,
                    height: 14,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
