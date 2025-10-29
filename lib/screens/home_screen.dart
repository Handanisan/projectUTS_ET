// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/prefs_service.dart';
import 'detail_screen.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';
import '../widgets/student_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PrefsService _prefs = PrefsService();
  List<Student> students = [];
  Student? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadSampleData();
    _loadUser();
  }

  void _loadUser() async {
    final u = await _prefs.getUser();
    setState(() => _currentUser = u);
  }

  void _loadSampleData() {
    students = [
      Student(nrp: '5025211001', name: 'Ahmad Rizki Pratama', program: 'Teknik Informatika', bio: 'Mahasiswa semester 6 ...', photoUrl: 'https://i.pravatar.cc/150?u=1'),
      Student(nrp: '5025211002', name: 'Sari Indah Permata', program: 'Teknik Informatika', bio: 'Mahasiswi kreatif ...', photoUrl: 'https://i.pravatar.cc/150?u=2'),
      Student(nrp: '5025211003', name: 'Budi Santoso', program: 'Sistem Informasi', bio: 'Aktif di organisasi ...', photoUrl: 'https://i.pravatar.cc/150?u=3'),
      // tambahkan sesuai kebutuhan
    ];
  }

  void _logout() async {
    await _prefs.logout();
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Mahasiswa'),
      ),
    drawer: Drawer(
  child: SafeArea(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UserAccountsDrawerHeader(
          accountName: Text(_currentUser?.name ?? 'Guest'),
          accountEmail: Text(_currentUser?.nrp ?? ''),
          currentAccountPicture: CircleAvatar(
            backgroundImage: NetworkImage(_currentUser?.photoUrl ?? 'https://i.pravatar.cc/150'),
          ),
          decoration: const BoxDecoration(color: Colors.blueAccent),
        ),
        ListTile(
          leading: const Icon(Icons.home),
          title: const Text('Home'),
          onTap: () => Navigator.pop(context),
        ),
        ListTile(
          leading: const Icon(Icons.edit),
          title: const Text('Edit Profile'),
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EditProfileScreen()),
            );
          },
        ),
        const Spacer(),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Logout', style: TextStyle(color: Colors.red)),
          onTap: _logout,
        ),
      ],
    ),
  ),
),

      body: LayoutBuilder(
        builder: (context, constraints) {
          return RefreshIndicator(
            onRefresh: () async {
              // placeholder refresh (tidak terhubung server)
              await Future.delayed(const Duration(milliseconds: 400));
            },
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: students.length,
              itemBuilder: (context, idx) {
                final s = students[idx];
                return StudentTile(
                  student: s,
                  onView: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(student: s))),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
