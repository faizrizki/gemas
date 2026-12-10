import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/content.dart';
import '../education/content_screens.dart';
import '../shared/widgets.dart';

/// Waktu tempuh mobil, motor, dan jalan kaki.
class _TravelTimes extends StatelessWidget {
  const _TravelTimes(this.posyandu);
  final Posyandu posyandu;

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String mode, int minutes) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, semanticLabel: mode),
        const SizedBox(width: 4),
        Text('$minutes mnt'),
      ],
    );
    return Wrap(
      spacing: 12,
      children: [
        item(Icons.directions_car_outlined, 'Mobil', posyandu.carMin),
        item(Icons.two_wheeler, 'Motor', posyandu.bikeMin),
        item(Icons.directions_walk, 'Jalan kaki', posyandu.walkMin),
      ],
    );
  }
}

/// Foto posyandu dengan jarak dan nama di atasnya (tab Layanan).
class FeaturedPosyandu extends StatelessWidget {
  const FeaturedPosyandu({super.key, required this.posyandu});
  final Posyandu posyandu;

  @override
  Widget build(BuildContext context) {
    void open() => context.push('/posyandu/${posyandu.id}');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: open,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 190,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (posyandu.image case final image?)
                    ContentImage(image, radius: 0),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.center,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black54],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    top: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${formatNumber(posyandu.distanceKm)} Km',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    right: 8,
                    bottom: 16,
                    child: Text(
                      posyandu.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _TravelTimes(posyandu)),
            SmallButton('Lihat', onPressed: open),
          ],
        ),
      ],
    );
  }
}

class PosyanduCard extends StatelessWidget {
  const PosyanduCard({super.key, required this.posyandu});
  final Posyandu posyandu;

  @override
  Widget build(BuildContext context) {
    void open() => context.push('/posyandu/${posyandu.id}');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: open,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (posyandu.image case final image?) ...[
                  ContentImage(image, height: 190, radius: 0),
                  const SizedBox(height: 8),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            posyandu.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${posyandu.bikeMin} Menit • '
                            '${formatNumber(posyandu.distanceKm)} km',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    SmallButton('Lihat', outlined: true, onPressed: open),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DoctorCard extends StatelessWidget {
  const DoctorCard({super.key, required this.doctor});
  final Doctor doctor;

  @override
  Widget build(BuildContext context) {
    void open() => context.push('/dokter/${doctor.id}');
    final small = Theme.of(context).textTheme.bodySmall;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: open,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            switch (doctor.image) {
              final image? => ContentImage(
                image,
                width: 100,
                height: 136,
                radius: 8,
              ),
              null => Container(
                width: 100,
                height: 136,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.person_outline, size: 40),
              ),
            },
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(doctor.hospital, style: small),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_month_outlined,
                        size: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${doctor.hours} | ${doctor.days}',
                          style: small,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Stars(doctor.rating),
                  const SizedBox(height: 4),
                  SmallButton('Lihat', onPressed: open),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PosyanduListScreen extends StatelessWidget {
  const PosyanduListScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Posyandu')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final p in posyanduList) PosyanduCard(posyandu: p),
        const SampleNotice(
          'Daftar contoh, bukan posyandu sungguhan. Tanyakan posyandu terdekat '
          'ke kader, RT/RW, atau puskesmas.',
        ),
      ],
    ),
  );
}

class PosyanduDetailScreen extends StatelessWidget {
  const PosyanduDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final p = posyanduList.where((e) => e.id == id).firstOrNull;
    if (p == null) return const NotFoundScreen();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Posyandu')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (p.image case final image?) ...[
            ContentImage(image, height: 200, label: 'Foto ${p.name}'),
            const SizedBox(height: 16),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  p.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Stars(p.rating),
            ],
          ),
          Text(p.address),
          const SizedBox(height: 8),
          _TravelTimes(p),
          const SizedBox(height: 8),
          Text('Buka: ${p.openDays}'),
          Text('Jam operasional: ${p.hours}'),
          const SizedBox(height: 16),
          Text('Agenda Rutin', style: theme.textTheme.titleMedium),
          for (final a in p.agenda)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('• $a'),
            ),
          const SampleNotice(
            'Data contoh, foto hanya ilustrasi. Peta belum tersedia.',
          ),
        ],
      ),
    );
  }
}

class DoctorDetailScreen extends StatelessWidget {
  const DoctorDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final d = doctorList.where((e) => e.id == id).firstOrNull;
    if (d == null) return const NotFoundScreen();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Dokter')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (d.image case final image?)
            ContentImage(image, height: 200)
          else
            const CircleAvatar(
              radius: 40,
              child: Icon(Icons.person_outline, size: 40),
            ),
          const SizedBox(height: 12),
          Text(
            d.name,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          Text(d.specialty, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text('Jadwal Praktek', style: theme.textTheme.titleMedium),
          Text(d.hospital),
          Text('Praktik: ${d.days}'),
          Text('Jam operasional: ${d.hours}'),
          Text('Pengalaman bekerja: ${d.experienceYears} tahun'),
          Text('Penilaian ${formatNumber(d.rating)} dari 5'),
          const SizedBox(height: 16),
          Text('Profil Dokter', style: theme.textTheme.titleMedium),
          Text(d.profile),
          const SampleNotice(
            'Profil contoh, bukan dokter sungguhan; foto hanya ilustrasi. '
            'Peta belum tersedia.',
          ),
        ],
      ),
    );
  }
}
