import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/colors.dart';
import '../widgets/form_fields.dart';

/// Halaman masuk & daftar (Firebase Authentication).
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool obscurePassword = true;
  bool isRegister = false;
  bool loading = false;
  String? error;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirm = confirmController.text;

    String? problem;
    if (email.isEmpty ||
        password.isEmpty ||
        (isRegister && (name.isEmpty || confirm.isEmpty))) {
      problem = 'Lengkapi semua kolom terlebih dahulu.';
    } else if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      problem = 'Masukkan alamat email yang valid.';
    } else if (isRegister && password.length < 6) {
      problem = 'Kata sandi minimal 6 karakter.';
    } else if (isRegister && password != confirm) {
      problem = 'Konfirmasi kata sandi tidak sama.';
    }
    if (problem != null) {
      setState(() => error = problem);
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    final auth = AuthService.instance;
    final result = isRegister
        ? await auth.register(name: name, email: email, password: password)
        : await auth.login(email: email, password: password);

    if (!mounted) return;
    setState(() {
      loading = false;
      error = result;
    });
  }

  Future<void> forgotPassword() async {
    final controller = TextEditingController(text: emailController.text.trim());
    final messenger = ScaffoldMessenger.of(context);

    final email = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Atur Ulang Kata Sandi'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email akun Anda'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Kirim Tautan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (email == null || email.isEmpty) return;

    final result = await AuthService.instance.resetPassword(email);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result ?? 'Tautan atur ulang kata sandi dikirim ke $email.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appSurface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(26),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: gold,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.storefront,
                        size: 44,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'PasarJabar',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: context.appText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Informasi pasar tradisional Jawa Barat',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    isRegister ? 'Buat Akun' : 'Selamat Datang!',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isRegister
                        ? 'Daftar untuk menikmati informasi pasar.'
                        : 'Masuk untuk mendapatkan berita dan informasi pasar terkini.',
                    style: const TextStyle(color: muted),
                  ),
                  const SizedBox(height: 22),
                  if (isRegister)
                    appField('Nama lengkap', nameController, Icons.person),
                  appField(
                    'Email',
                    emailController,
                    Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: TextField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      decoration: inputDecoration(
                        context,
                        'Kata sandi',
                        Icons.lock_outline,
                      ).copyWith(
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                            () => obscurePassword = !obscurePassword,
                          ),
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (isRegister)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: TextField(
                        controller: confirmController,
                        obscureText: obscurePassword,
                        decoration: inputDecoration(
                          context,
                          'Ulangi kata sandi',
                          Icons.lock_reset,
                        ),
                      ),
                    ),
                  if (!isRegister)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: loading ? null : forgotPassword,
                        child: const Text('Lupa kata sandi?'),
                      ),
                    ),
                  if (isRegister)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Akun yang dibuat di sini adalah akun Pengguna. '
                        'Akun Admin diberikan oleh pengelola aplikasi.',
                        style: TextStyle(color: muted, fontSize: 12, height: 1.35),
                      ),
                    ),
                  if (error != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0x1FE53935),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.error_outline, color: Color(0xFFE53935), size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              error!,
                              style: const TextStyle(color: Color(0xFFE53935), fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  FilledButton(
                    onPressed: loading ? null : submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: ink,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : Text(
                            isRegister ? 'Daftar Sekarang' : 'Masuk',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isRegister ? 'Sudah punya akun? ' : 'Belum punya akun? ',
                        style: const TextStyle(color: muted),
                      ),
                      TextButton(
                        onPressed: loading
                            ? null
                            : () => setState(() {
                                  isRegister = !isRegister;
                                  error = null;
                                }),
                        child: Text(
                          isRegister ? 'Masuk' : 'Daftar',
                          style: TextStyle(
                            color: context.appAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
