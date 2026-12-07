import 'package:flutter/material.dart';

import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  final String namaPengguna = 'Admin Kuliner';
  final String emailPengguna = 'admin@kuliner.id';

  @override
  Widget build(BuildContext context) {
    const hijau = Color(0xFF087F5B);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F5),

      appBar: AppBar(
        title: const Text('Profil Pengguna'),
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 15),

          // FOTO PROFIL
          const Center(
            child: CircleAvatar(
              radius: 55,
              backgroundColor: Color(0xFFDDF2E7),
              child: Icon(Icons.person, size: 65, color: hijau),
            ),
          ),

          const SizedBox(height: 15),

          // NAMA PENGGUNA
          Text(
            namaPengguna,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 5),

          Text(
            emailPengguna,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),

          const SizedBox(height: 30),

          // INFORMASI PROFIL
          const Text(
            'Informasi Pengguna',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          Card(
            color: Colors.white,
            elevation: 1,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline, color: hijau),
                  title: const Text('Nama Pengguna'),
                  subtitle: Text(namaPengguna),
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.email_outlined, color: hijau),
                  title: const Text('Alamat Email'),
                  subtitle: Text(emailPengguna),
                ),

                const Divider(height: 1),

                const ListTile(
                  leading: Icon(Icons.verified_user_outlined, color: hijau),
                  title: Text('Status Akun'),
                  subtitle: Text('Administrator'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // INFORMASI APLIKASI
          const Text(
            'Tentang Aplikasi',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          Card(
            color: Colors.white,
            elevation: 1,
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.restaurant_menu, color: hijau),
                  title: Text('Nama Aplikasi'),
                  subtitle: Text('Kuliner Nusantara'),
                ),

                const Divider(height: 1),

                const ListTile(
                  leading: Icon(Icons.info_outline, color: hijau),
                  title: Text('Versi Aplikasi'),
                  subtitle: Text('1.0.0'),
                ),

                const Divider(height: 1),

                const ListTile(
                  leading: Icon(Icons.school_outlined, color: hijau),
                  title: Text('Mata Kuliah'),
                  subtitle: Text('Pemrograman Mobile'),
                ),

                const Divider(height: 1),

                const ListTile(
                  leading: Icon(Icons.person_outline, color: hijau),
                  title: Text('Pengembang'),
                  subtitle: Text('Farid Akbar'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // TOMBOL LOGOUT
          ElevatedButton.icon(
            onPressed: () async {
              final konfirmasi = await showDialog<bool>(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: const Text('Keluar Aplikasi'),
                    content: const Text(
                      'Apakah Anda yakin ingin keluar dari aplikasi?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context, false);
                        },
                        child: const Text('Batal'),
                      ),

                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.pop(context, true);
                        },
                        child: const Text('Keluar'),
                      ),
                    ],
                  );
                },
              );

              if (konfirmasi == true && context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },

            icon: const Icon(Icons.logout),
            label: const Text('Keluar dari Aplikasi'),

            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Center(
            child: Text(
              'Kuliner Nusantara v1.0.0',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
