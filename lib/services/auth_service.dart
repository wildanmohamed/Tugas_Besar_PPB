import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Profil pengguna yang tersimpan di Firestore: users/{uid}
class AppUser {
  final String uid;
  final String name;
  final String email;

  /// 'user' atau 'admin'
  final String role;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
  });

  bool get isAdmin => role == 'admin';
}

/// Mengelola pendaftaran, login, dan peran (user/admin) lewat Firebase.
class AuthService extends ChangeNotifier {
  AuthService._();

  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  AppUser? user;

  /// true selama status login awal belum diketahui (layar pembuka).
  bool initializing = true;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;
  Timer? _guard;
  bool _registering = false;

  void init() {
    _authSub ??= _auth.authStateChanges().listen(_onAuthChanged);
  }

  void _onAuthChanged(User? fbUser) {
    _profileSub?.cancel();
    _profileSub = null;
    _guard?.cancel();

    if (fbUser == null) {
      user = null;
      initializing = false;
      notifyListeners();
      return;
    }

    // Jaga-jaga: jika Firestore tak merespons, jangan tertahan di layar pembuka.
    _guard = Timer(const Duration(seconds: 8), () {
      if (initializing) {
        user = _fallbackUser(fbUser);
        initializing = false;
        notifyListeners();
      }
    });

    _profileSub = _db.collection('users').doc(fbUser.uid).snapshots().listen(
      (snap) {
        if (!snap.exists) {
          // Akun lama / profil belum ada: buat profil default (peran 'user').
          if (!_registering) _createDefaultProfile(fbUser);
          return;
        }
        final data = snap.data() ?? {};
        user = AppUser(
          uid: fbUser.uid,
          name: (data['name'] as String?)?.trim().isNotEmpty == true
              ? data['name'] as String
              : _nameFromAuth(fbUser),
          email: (data['email'] as String?) ?? (fbUser.email ?? ''),
          role: (data['role'] as String?) ?? 'user',
        );
        initializing = false;
        notifyListeners();
      },
      onError: (Object e) {
        debugPrint('AuthService profil error: $e');
        user = _fallbackUser(fbUser);
        initializing = false;
        notifyListeners();
      },
    );
  }

  AppUser _fallbackUser(User fbUser) => AppUser(
        uid: fbUser.uid,
        name: _nameFromAuth(fbUser),
        email: fbUser.email ?? '',
        role: 'user',
      );

  String _nameFromAuth(User u) {
    final n = u.displayName;
    if (n != null && n.trim().isNotEmpty) return n.trim();
    final mail = u.email ?? '';
    return mail.contains('@') ? mail.split('@').first : 'Pengguna';
  }

  Future<void> _createDefaultProfile(User fbUser) async {
    try {
      await _db.collection('users').doc(fbUser.uid).set({
        'name': _nameFromAuth(fbUser),
        'email': fbUser.email ?? '',
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('AuthService gagal membuat profil: $e');
    }
  }

  // ------------------------------------------------------------ aksi akun
  /// Mengembalikan null bila berhasil, atau pesan error bahasa Indonesia.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _registering = true;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final u = cred.user!;
      await u.updateDisplayName(name);
      // Peran selalu 'user'. Akun admin hanya bisa diberikan oleh admin.
      await _db.collection('users').doc(u.uid).set({
        'name': name,
        'email': email,
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return null;
    } on FirebaseAuthException catch (e) {
      return _authMessage(e);
    } catch (e) {
      debugPrint('AuthService register error: $e');
      // Biasanya Firestore rules belum dipublikasikan.
      await _auth.signOut();
      return 'Akun dibuat tetapi profil gagal disimpan. Periksa Firestore Rules. ($e)';
    } finally {
      _registering = false;
    }
  }

  Future<String?> login({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return _authMessage(e);
    } catch (e) {
      return 'Terjadi kesalahan: $e';
    }
  }

  Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      return _authMessage(e);
    } catch (e) {
      return 'Terjadi kesalahan: $e';
    }
  }

  Future<void> logout() => _auth.signOut();

  Future<String?> updateName(String name) async {
    final u = _auth.currentUser;
    if (u == null) return 'Belum masuk.';
    try {
      await u.updateDisplayName(name);
      await _db.collection('users').doc(u.uid).update({'name': name});
      return null;
    } catch (e) {
      return 'Gagal menyimpan nama: $e';
    }
  }

  // ------------------------------------------------------ khusus admin
  Stream<List<AppUser>> watchUsers() {
    return _db.collection('users').snapshots().map((snap) {
      final list = snap.docs.map((d) {
        final data = d.data();
        return AppUser(
          uid: d.id,
          name: (data['name'] as String?) ?? '-',
          email: (data['email'] as String?) ?? '-',
          role: (data['role'] as String?) ?? 'user',
        );
      }).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  Future<String?> setRole(String uid, String role) async {
    try {
      await _db.collection('users').doc(uid).update({'role': role});
      return null;
    } catch (e) {
      return 'Gagal mengubah peran: $e';
    }
  }

  String _authMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'user-disabled':
        return 'Akun ini dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'operation-not-allowed':
        return 'Metode Email/Password belum diaktifkan di Firebase Console.';
      default:
        return 'Gagal (${e.code}): ${e.message ?? ''}';
    }
  }
}
