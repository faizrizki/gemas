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

class PosyanduCard extends StatelessWidget {
  const PosyanduCard({super.key, required this.posyandu});
  final Posyandu posyandu;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/posyandu/${posyandu.id}'),
        child: Column(
          children: [
            if (posyandu.image case final image?)
              ContentImage(image, height: 180, radius: 0),
            ListTile(
              leading: posyandu.image == null
                  ? const Icon(Icons.local_hospital_outlined)
                  : null,
              title: Text(posyandu.name),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${formatNumber(posyandu.distanceKm)} km'),
                  _TravelTimes(posyandu),
                ],
              ),
              trailing: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
    ),
  );
}

class DoctorCard extends StatelessWidget {
  const DoctorCard({super.key, required this.doctor});
  final Doctor doctor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Card(
      child: ListTile(
        leading: switch (doctor.image) {
          final image? => ContentImage(image, width: 56, height: 72),
          null => const SizedBox(
            width: 56,
            child: CircleAvatar(child: Icon(Icons.person_outline)),
          ),
        },
        title: Text(doctor.name),
        subtitle: Text(
          '${doctor.hospital}\n${doctor.days}, ${doctor.hours}\n'
          'Penilaian ${formatNumber(doctor.rating)} dari 5',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/dokter/${doctor.id}'),
      ),
    ),
  );
}

class PosyanduListScreen extends StatelessWidget {
  const PosyanduListScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Posyandu')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SampleNotice(
          'Daftar contoh, bukan posyandu sungguhan. Tanyakan posyandu terdekat '
          'ke kader, RT/RW, atau puskesmas.',
        ),
        const SizedBox(height: 8),
        for (final p in posyanduList) PosyanduCard(posyandu: p),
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
          Text(p.name, style: theme.textTheme.titleLarge),
          Text(p.address),
          Text('Penilaian ${formatNumber(p.rating)} dari 5'),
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
