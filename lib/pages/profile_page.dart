import 'package:flutter/material.dart';

import 'admin_page.dart';
import 'kelola_data_page.dart';
import '../services/auth_service.dart';
import '../theme/colors.dart';
import '../utils/dialogs.dart';

class ProfilePage extends StatelessWidget {
  final String userName;
  final String email;
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;
  final void Function(String, String) onProfileChanged;
  final VoidCallback onLogout;
  final ValueChanged<int> onTab;

  const ProfilePage({
    super.key,
    required this.userName,
    required this.email,
    required this.darkMode,
    required this.onDarkModeChanged,
    required this.onProfileChanged,
    required this.onLogout,
    required this.onTab,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF087B4B), Color(0xFF005C38)],
            ),
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(30),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(22, 30, 22, 25),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 58,
                      backgroundColor: gold,
                      child: Text(
                        userName.isEmpty ? 'P' : userName[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 48,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        backgroundColor: gold,
                        child: IconButton(
                          onPressed: () => editProfile(context),
                          icon: const Icon(
                            Icons.edit,
                            size: 18,
                            color: ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  userName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(email, style: const TextStyle(color: Color(0xFFD8F1E3))),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: infoBox(
                        context,
                        Icons.verified_user,
                        'Status',
                        (AuthService.instance.user?.isAdmin ?? false)
                            ? 'Admin'
                            : 'Pengguna',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: infoBox(
                        context,
                        Icons.location_city,
                        'Wilayah',
                        'Jawa Barat',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (AuthService.instance.user?.isAdmin ?? false)
          settingsCard(
            context,
            'Pengelolaan',
            [
              settingTile(
                Icons.admin_panel_settings_outlined,
                'Panel Admin',
                'Kelola berita dan pengguna',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const AdminPage()),
                ),
              ),
            ],
          ),
        settingsCard(
          context,
          'Tugas Kelompok',
          [
            settingTile(
              Icons.table_chart_outlined,
              'Kelola Data Produk',
              'Form data, ikon CRUD, dan tabel data produk pasar',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => KelolaDataPage(onGoTab: onTab),
                ),
              ),
            ),
          ],
        ),
        settingsCard(
          context,
          'Pengaturan',
          [
            settingTile(
              Icons.dark_mode,
              'Mode Gelap',
              'Aktifkan tema gelap',
              trailing: Switch(
                value: darkMode,
                activeColor: goldDark,
                onChanged: onDarkModeChanged,
              ),
            ),
            settingTile(
              Icons.notifications_active_outlined,
              'Notifikasi',
              'Kelola pemberitahuan berita',
              onTap: () => showInfo(
                context,
                'Notifikasi',
                'Pengaturan notifikasi akan tersedia pada pengembangan berikutnya.',
              ),
            ),
            settingTile(
              Icons.language,
              'Bahasa',
              'Indonesia',
              onTap: () => showInfo(
                context,
                'Bahasa',
                'Bahasa aplikasi saat ini adalah Indonesia.',
              ),
            ),
          ],
        ),
        settingsCard(
          context,
          'Tentang',
          [
            settingTile(
              Icons.help_outline,
              'Bantuan & Dukungan',
              'FAQ dan kontak pengelola',
              onTap: () => showInfo(
                context,
                'Bantuan & Dukungan',
                'Hubungi pengelola aplikasi untuk mendapatkan bantuan.',
              ),
            ),
            settingTile(
              Icons.verified_user_outlined,
              'Kebijakan Privasi',
              'Pelajari perlindungan data Anda',
              onTap: () => showInfo(
                context,
                'Kebijakan Privasi',
                'Data akun (nama, email, dan peran) disimpan di Firebase dan hanya dipakai untuk mengelola akun Anda di aplikasi ini.',
              ),
            ),
            settingTile(
              Icons.description_outlined,
              'Syarat & Ketentuan',
              'Ketentuan penggunaan aplikasi',
              onTap: () => showInfo(
                context,
                'Syarat & Ketentuan',
                'Gunakan informasi sebagai referensi dan verifikasi kepada sumber resmi.',
              ),
            ),
            settingTile(
              Icons.info_outline,
              'Tentang PasarJabar',
              'Versi 1.0.0',
              onTap: () => showInfo(
                context,
                'PasarJabar',
                'Aplikasi berita dan direktori pasar tradisional di Jawa Barat.',
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 5, 22, 28),
          child: OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
            label: const Text('Keluar dari Akun'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              padding: const EdgeInsets.all(14),
            ),
          ),
        ),
      ],
    );
  }

  Widget infoBox(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.appBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: context.appAccent, size: 25),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(color: muted, fontSize: 12),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget settingsCard(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      decoration: BoxDecoration(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget settingTile(
    IconData icon,
    String title,
    String subtitle, {
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: gold.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Builder(
          builder: (context) => Icon(icon, color: context.appAccent),
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: muted, fontSize: 12),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  void editProfile(BuildContext context) {
    final nameController = TextEditingController(text: userName);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nama'),
            ),
            const SizedBox(height: 8),
            Text(email, style: const TextStyle(color: muted, fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final name = nameController.text.trim();
              if (name.isNotEmpty) {
                onProfileChanged(name, email);
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
