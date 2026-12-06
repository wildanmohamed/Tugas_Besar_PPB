import 'package:flutter/material.dart';

import '../theme/colors.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const String groupName = 'Kelompok Pasar';
  static const String courseName = 'Pemrograman Perangkat Bergerak';
  static const String className = 'Teknik Informatika';
  static const String lecturerName = 'Agus Suheri, ST., M.Kom.';

  static const List<Map<String, String>> members = [
    {'name': 'Wildan Mochammad Fauzan', 'nim': '5520123165'},
    {'name': 'Muhammad Rafi Abdullah', 'nim': '5520124052'},
    {'name': 'Siti Dewi Nurlaela Sari', 'nim': '5520123109'},
    {'name': 'Abdurrahman', 'nim': '5520124032'},
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF087B4B), Color(0xFF005C38)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(36),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                const Row(
                  children: [
                    Icon(Icons.arrow_back, color: Colors.white),
                    SizedBox(width: 15),
                    Text(
                      'Tentang',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 23),
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(27),
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: Colors.white,
                    size: 55,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'PasarJabar',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 29,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Text(
                  'Kenali Pasarnya, Temukan Informasinya!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFE0F5E9)),
                ),
              ],
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(18, 18, 18, 0),
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            color: context.appMint,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.verified_rounded, color: Color(0xFF07834F)),
                  const SizedBox(width: 9),
                  Text(
                    'Identitas Aplikasi',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                      color: context.appDeep,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _aboutInfoRow(Icons.apps, 'Nama Aplikasi', 'PasarJabar'),
              _aboutInfoRow(
                Icons.menu_book_rounded,
                'Judul',
                'Sistem Informasi Pasar Tradisional di Jawa Barat Berbasis Mobile',
              ),
              _aboutInfoRow(Icons.tag, 'Versi', '1.0.0'),
              _aboutInfoRow(Icons.groups_rounded, 'Pengembang', groupName),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(18, 16, 18, 0),
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            color: context.appSurface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.track_changes_rounded, color: Color(0xFF07834F)),
                  SizedBox(width: 9),
                  Text(
                    'Tujuan',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              const Text(
                'Memudahkan masyarakat mendapatkan informasi mengenai pasar tradisional di wilayah Jawa Barat melalui smartphone.',
                style: TextStyle(height: 1.55),
                textAlign: TextAlign.justify,
              ),
              const SizedBox(height: 20),
              const Row(
                children: [
                  Icon(Icons.description_rounded, color: Color(0xFF07834F)),
                  SizedBox(width: 9),
                  Text(
                    'Deskripsi',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              const Text(
                'PasarJabar adalah aplikasi yang menyediakan informasi tentang pasar tradisional di Jawa Barat, seperti lokasi, jam operasional, berita pasar, dan informasi terkait aktivitas perdagangan daerah.',
                style: TextStyle(height: 1.55),
                textAlign: TextAlign.justify,
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            color: context.appSurface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.groups_rounded, color: Color(0xFF07834F)),
                  SizedBox(width: 9),
                  Text(
                    'Informasi Kelompok',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _aboutInfoRow(Icons.groups_outlined, 'Nama Kelompok', groupName),
              _aboutInfoRow(Icons.school_outlined, 'Program Studi', className),
              _aboutInfoRow(Icons.menu_book_outlined, 'Mata Kuliah', courseName),
              _aboutInfoRow(Icons.person_outline, 'Dosen Pengampu', lecturerName),
              const Divider(height: 26),
              const Text(
                'Anggota Kelompok',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 12),
              ...members.asMap().entries.map((entry) {
                final index = entry.key;
                final member = entry.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 9),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.appSurfaceAlt,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: context.appMint,
                        foregroundColor: context.appAccent,
                        child: Text('${index + 1}'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              member['name']!,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'NPM : ${member['nim']!}',
                              style: const TextStyle(
                                color: muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _aboutInfoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF07834F), size: 19),
          const SizedBox(width: 10),
          SizedBox(
            width: 112,
            child: Text(title, style: const TextStyle(color: muted)),
          ),
          const Text(':  '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
