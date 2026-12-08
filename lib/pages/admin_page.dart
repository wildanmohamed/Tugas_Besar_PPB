import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/news_repository.dart';
import '../theme/colors.dart';

/// Panel Admin: kelola berita & pengguna. Hanya untuk akun berperan 'admin'.
/// (Pembatasan sebenarnya dijaga oleh Firestore Rules, bukan oleh tampilan ini.)
class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isAdmin = AuthService.instance.user?.isAdmin ?? false;
    if (!isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Panel Admin')),
        body: const Center(child: Text('Akses ditolak. Khusus admin.')),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Panel Admin'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.newspaper), text: 'Berita'),
              Tab(icon: Icon(Icons.people_alt_outlined), text: 'Pengguna'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_NewsAdminTab(), _UsersAdminTab()],
        ),
      ),
    );
  }
}

// ============================================================ KELOLA BERITA
class _NewsAdminTab extends StatelessWidget {
  const _NewsAdminTab();

  @override
  Widget build(BuildContext context) {
    final repo = NewsRepository.instance;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showNewsForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Berita'),
      ),
      body: AnimatedBuilder(
        animation: repo,
        builder: (context, _) {
          if (repo.remote.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Belum ada berita buatan admin.\n'
                  'Tekan "Tambah Berita" untuk membuat berita baru.\n'
                  '(Berita bawaan aplikasi tidak dapat diubah dari sini.)',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, height: 1.5),
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            itemCount: repo.remote.length,
            itemBuilder: (context, index) {
              final r = repo.remote[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                color: context.appSurface,
                child: ListTile(
                  title: Text(
                    r.item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${r.item.category} • ${r.item.location} • ${r.item.date}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit') _showNewsForm(context, existing: r);
                      if (v == 'delete') _confirmDelete(context, r);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Ubah')),
                      PopupMenuItem(value: 'delete', child: Text('Hapus')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, RemoteNews r) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus berita?'),
        content: Text('"${r.item.title}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await NewsRepository.instance.delete(r.docId);
      messenger.showSnackBar(const SnackBar(content: Text('Berita dihapus.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
    }
  }

  Future<void> _showNewsForm(BuildContext context, {RemoteNews? existing}) async {
    final messenger = ScaffoldMessenger.of(context);
    final title = TextEditingController(text: existing?.item.title ?? '');
    final location = TextEditingController(text: existing?.item.location ?? 'Jawa Barat');
    final summary = TextEditingController(text: existing?.item.summary ?? '');
    final image = TextEditingController(text: existing?.item.image ?? '');
    final video = TextEditingController(
      text: (existing?.item.videoId ?? '').isEmpty
          ? ''
          : 'https://youtu.be/${existing!.item.videoId}',
    );
    final formKey = GlobalKey<FormState>();
    var category = NewsRepository.categories.contains(existing?.item.category)
        ? existing!.item.category
        : NewsRepository.categories.first;
    var saving = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(existing == null ? 'Tambah Berita' : 'Ubah Berita'),
          content: SizedBox(
            width: 460,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: title,
                      decoration: const InputDecoration(labelText: 'Judul'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: category,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                      items: [
                        for (final c in NewsRepository.categories)
                          DropdownMenuItem(value: c, child: Text(c)),
                      ],
                      onChanged: (v) => setState(() => category = v ?? category),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: location,
                      decoration: const InputDecoration(labelText: 'Lokasi / daerah'),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: summary,
                      maxLines: 4,
                      decoration: const InputDecoration(labelText: 'Isi / ringkasan'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: image,
                      decoration: const InputDecoration(
                        labelText: 'URL gambar (opsional)',
                        hintText: 'https://...',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: video,
                      decoration: const InputDecoration(
                        labelText: 'Link video YouTube (opsional)',
                        hintText: 'https://www.youtube.com/watch?v=...',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setState(() => saving = true);
                      try {
                        final repo = NewsRepository.instance;
                        if (existing == null) {
                          await repo.add(
                            title: title.text.trim(),
                            category: category,
                            location: location.text.trim(),
                            summary: summary.text.trim(),
                            image: image.text.trim(),
                            video: video.text.trim(),
                            authorUid: AuthService.instance.user?.uid ?? '',
                          );
                        } else {
                          await repo.update(
                            existing.docId,
                            title: title.text.trim(),
                            category: category,
                            location: location.text.trim(),
                            summary: summary.text.trim(),
                            image: image.text.trim(),
                            video: video.text.trim(),
                          );
                        }
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                        messenger.showSnackBar(
                          const SnackBar(content: Text('Berita disimpan.')),
                        );
                      } catch (e) {
                        setState(() => saving = false);
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              'Gagal menyimpan. Pastikan akun Anda admin dan '
                              'Firestore Rules sudah dipublikasikan. ($e)',
                            ),
                          ),
                        );
                      }
                    },
              child: Text(saving ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );

    title.dispose();
    location.dispose();
    summary.dispose();
    image.dispose();
    video.dispose();
  }
}

// ========================================================== KELOLA PENGGUNA
class _UsersAdminTab extends StatelessWidget {
  const _UsersAdminTab();

  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;
    return StreamBuilder<List<AppUser>>(
      stream: auth.watchUsers(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Text(
                'Gagal memuat pengguna.\nPastikan Firestore Rules sudah '
                'dipublikasikan dan akun Anda berperan admin.\n\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final users = snapshot.data!;
        final me = auth.user?.uid;

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: users.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  '${users.length} akun terdaftar',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              );
            }
            final u = users[index - 1];
            final isMe = u.uid == me;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              color: context.appSurface,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: u.isAdmin ? gold : context.appMint,
                  child: Text(
                    u.name.isEmpty ? '?' : u.name[0].toUpperCase(),
                    style: TextStyle(
                      color: u.isAdmin ? Colors.white : context.appAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  isMe ? '${u.name} (Anda)' : u.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('${u.email}\nPeran: ${u.isAdmin ? 'Admin' : 'Pengguna'}'),
                isThreeLine: true,
                trailing: isMe
                    ? null
                    : PopupMenuButton<String>(
                        onSelected: (role) async {
                          final messenger = ScaffoldMessenger.of(context);
                          final err = await auth.setRole(u.uid, role);
                          messenger.showSnackBar(
                            SnackBar(content: Text(err ?? 'Peran ${u.name} diperbarui.')),
                          );
                        },
                        itemBuilder: (_) => [
                          if (!u.isAdmin)
                            const PopupMenuItem(
                              value: 'admin',
                              child: Text('Jadikan Admin'),
                            ),
                          if (u.isAdmin)
                            const PopupMenuItem(
                              value: 'user',
                              child: Text('Jadikan Pengguna'),
                            ),
                        ],
                      ),
              ),
            );
          },
        );
      },
    );
  }
}
