import 'package:flutter/material.dart';

import '../database/db_helper.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  final Color hijau = const Color(0xFF087F5B);

  List<Map<String, dynamic>> daftarKuliner = [];
  bool sedangMemuat = true;

  @override
  void initState() {
    super.initState();
    _loadRiwayat();
  }

  Future<void> _loadRiwayat() async {
    try {
      final data = await DBHelper.getAllKuliner();

      if (!mounted) return;

      setState(() {
        daftarKuliner = data;
        sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memuat riwayat: $e')));
    }
  }

  void _lihatDetail(Map<String, dynamic> kuliner) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(kuliner['nama'].toString()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kategori: ${kuliner['kategori']}'),
              const SizedBox(height: 10),
              Text('Harga: Rp ${kuliner['harga']}'),
              const SizedBox(height: 10),
              Text('Deskripsi: ${kuliner['deskripsi']}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F5),
      appBar: AppBar(
        title: const Text('Riwayat Kuliner'),
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadRiwayat,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: sedangMemuat
          ? const Center(child: CircularProgressIndicator())
          : daftarKuliner.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 70, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('Belum ada riwayat kuliner'),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadRiwayat,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Riwayat Data Kuliner',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text('Daftar kuliner yang tersimpan di database.'),
                  const SizedBox(height: 18),
                  Card(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: const Color(0xFFE1F3EA),
                            child: Icon(Icons.restaurant_menu, color: hijau),
                          ),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Total Data Kuliner',
                                style: TextStyle(color: Colors.grey),
                              ),
                              Text(
                                '${daftarKuliner.length} Data',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Data Terbaru',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 10),
                  ...daftarKuliner.map((kuliner) {
                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFE1F3EA),
                          child: Icon(Icons.history, color: hijau),
                        ),
                        title: Text(
                          kuliner['nama'].toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${kuliner['kategori']}\n'
                          'Rp ${kuliner['harga']}',
                        ),
                        isThreeLine: true,
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => _lihatDetail(kuliner),
                      ),
                    );
                  }),
                ],
              ),
            ),
    );
  }
}
