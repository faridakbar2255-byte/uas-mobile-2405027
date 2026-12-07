import 'package:flutter/material.dart';

import '../database/db_helper.dart';

class KategoriScreen extends StatefulWidget {
  const KategoriScreen({super.key});

  @override
  State<KategoriScreen> createState() => _KategoriScreenState();
}

class _KategoriScreenState extends State<KategoriScreen> {
  final Color hijau = const Color(0xFF087F5B);

  List<Map<String, dynamic>> semuaKuliner = [];
  List<String> daftarKategori = [];
  bool sedangMemuat = true;

  @override
  void initState() {
    super.initState();
    _loadKategori();
  }

  Future<void> _loadKategori() async {
    try {
      final data = await DBHelper.getAllKuliner();

      final kategori = data
          .map((item) => item['kategori'].toString())
          .toSet()
          .toList();

      if (!mounted) return;

      setState(() {
        semuaKuliner = data;
        daftarKategori = kategori;
        sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memuat kategori: $e')));
    }
  }

  IconData _iconKategori(String kategori) {
    final nama = kategori.toLowerCase();

    if (nama.contains('berat')) {
      return Icons.dinner_dining;
    } else if (nama.contains('kue')) {
      return Icons.cake;
    } else if (nama.contains('ringan')) {
      return Icons.fastfood;
    } else if (nama.contains('minuman')) {
      return Icons.local_cafe;
    }

    return Icons.restaurant_menu;
  }

  void _tampilkanKuliner(String kategori) {
    final hasil = semuaKuliner
        .where((item) => item['kategori'].toString() == kategori)
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kategori,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (hasil.isEmpty)
                  const Text('Belum ada kuliner dalam kategori ini.')
                else
                  ...hasil.map((item) {
                    return ListTile(
                      leading: Icon(Icons.restaurant, color: hijau),
                      title: Text(item['nama'].toString()),
                      subtitle: Text('Rp ${item['harga']}'),
                      onTap: () {
                        Navigator.pop(context);

                        showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: Text(item['nama'].toString()),
                              content: Text(
                                'Kategori: ${item['kategori']}\n'
                                'Harga: Rp ${item['harga']}\n\n'
                                '${item['deskripsi']}',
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
                      },
                    );
                  }),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F5),
      appBar: AppBar(
        title: const Text('Kategori Kuliner'),
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: _loadKategori, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: sedangMemuat
          ? const Center(child: CircularProgressIndicator())
          : daftarKategori.isEmpty
          ? const Center(child: Text('Belum ada kategori kuliner'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Jelajahi Berdasarkan Kategori',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Pilih kategori untuk melihat daftar makanan khas Nusantara.',
                ),
                const SizedBox(height: 20),
                ...daftarKategori.map((kategori) {
                  final jumlah = semuaKuliner
                      .where((item) => item['kategori'].toString() == kategori)
                      .length;

                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: CircleAvatar(
                        radius: 25,
                        backgroundColor: const Color(0xFFE1F3EA),
                        child: Icon(
                          _iconKategori(kategori),
                          color: hijau,
                          size: 27,
                        ),
                      ),
                      title: Text(
                        kategori,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('$jumlah jenis kuliner'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                      onTap: () {
                        _tampilkanKuliner(kategori);
                      },
                    ),
                  );
                }),
              ],
            ),
    );
  }
}
