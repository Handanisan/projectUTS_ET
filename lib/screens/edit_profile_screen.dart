// lib/screens/edit_profile_screen.dart
import 'package:flutter/material.dart';
import '../services/prefs_service.dart';
import '../models/student.dart';
import 'home_screen.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _prefs = PrefsService();
  final _nameCtl = TextEditingController();
  final _bioCtl = TextEditingController();

  // single source of truth for available programs
  final List<String> _programs = [
    'Teknik Informatika',
    'Informatika', // include possible variants that might be already saved
    'Sistem Informasi',
    'Teknik Komputer',
  ];

  // the selected program (must always be one of _programs)
  late String _selectedProgram;

  Student? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    // default selection to first program; will be overridden when user loaded
    
    _selectedProgram = _programs.first;
    _loadUser();
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _bioCtl.dispose();
    super.dispose();
  }

  void _loadUser() async {
    final u = await _prefs.getUser();
    if (!mounted) return;
    if (u != null) {
      // if stored program exists in our list, use it; otherwise fallback to a sensible default
      final storedProgram = u.program;
      setState(() {
        _user = u;
        _nameCtl.text = u.name;
        _bioCtl.text = u.bio;
        _selectedProgram = _programs.contains(storedProgram) ? storedProgram : _programs.first;
        _loading = false;
      });
    } else {
      // no user found: set loading false and keep defaults
      setState(() {
        _loading = false;
      });
    }
  }

  void _save() async {
    if (_user == null) return;
    final updated = Student(
      nrp: _user!.nrp,
      name: _nameCtl.text.trim().isEmpty ? _user!.name : _nameCtl.text.trim(),
      program: _selectedProgram,
      bio: _bioCtl.text.trim(),
      photoUrl: _user!.photoUrl,
    );

    await _prefs.updateUser(updated);

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Berhasil'),
        content: const Text('Data berhasil diperbarui'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // tutup dialog
              // kembali ke Home dan hapus stack agar data baru tampil
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (route) => false,
              );
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Edit Informasi Profil', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _nameCtl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Build dropdown items from _programs list to ensure uniqueness
                  DropdownButtonFormField<String>(
                    value: _selectedProgram,
                    decoration: const InputDecoration(
                      labelText: 'Program/Lab',
                      border: OutlineInputBorder(),
                    ),
                    items: _programs
                        .map((p) => DropdownMenuItem<String>(
                              value: p,
                              child: Text(p),
                            ))
                        .toList(growable: false),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() => _selectedProgram = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _bioCtl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Biografi',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _save,
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                          child: const Text('Simpan Perubahan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
