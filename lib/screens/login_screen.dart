// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/prefs_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _nrpCtl = TextEditingController();
  final _passCtl = TextEditingController();
  final _prefs = PrefsService();
  bool _loading = false;

  late final AnimationController _logoAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void initState() {
    super.initState();
    _logoAnim.forward();
  }

  @override
  void dispose() {
    _nrpCtl.dispose();
    _passCtl.dispose();
    _logoAnim.dispose();
    super.dispose();
  }

  Future<void> _onLogin() async {
    final nrp = _nrpCtl.text.trim();
    final pass = _passCtl.text;

    if (nrp.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('NRP dan password harus diisi')));
      return;
    }

    setState(() => _loading = true);

    // simulasi validasi singkat (karena tugas tidak memerlukan server)
    await Future.delayed(const Duration(milliseconds: 700));

    final user = Student(
      nrp: nrp,
      name: 'Nama $nrp',
      program: 'Informatika',
      bio: 'Ini biografi singkat untuk $nrp.',
      photoUrl: 'https://via.placeholder.com/150',
    );

    await _prefs.saveUser(user);

    if (!mounted) return;
    // pindah ke home dan remove login dari backstack
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final primary = const Color(0xFF1565C0);
    final accent = const Color(0xFF00BFA5);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FC),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(22.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ScaleTransition(
                      scale: CurvedAnimation(parent: _logoAnim, curve: Curves.easeOutBack),
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Center(
                          child: Text('HELLO', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Masuk ke Aplikasi UBAYA', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    const Text('Masukkan NRP dan password Anda', style: TextStyle(fontSize: 13, color: Colors.black54)),
                    const SizedBox(height: 18),

                    // NRP
                    TextField(
                      controller: _nrpCtl,
                      decoration: InputDecoration(
                        labelText: 'NRP',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        prefixIcon: const Icon(Icons.badge_outlined),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),

                    // Password
                    TextField(
                      controller: _passCtl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        prefixIcon: const Icon(Icons.lock_outline),
                      ),
                    ),
                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _onLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 3,
                        ),
                        child: _loading
                            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2))
                            : const Text('Login', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                    ),

                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(onPressed: () {}, child: const Text('Lupa password?', style: TextStyle(color: Colors.black54))),
                        Text('v1.0', style: TextStyle(color: Colors.black38)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
