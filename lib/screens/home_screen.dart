import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> daftarKuliner = [];
  bool sedangMemuat = true;

  final Color hijau = const Color(0xFF087F5B);
  final TextEditingController pencarianController = TextEditingController();

  String kataKunci = '';

  @override
  void initState() {
    super.initState();
    _loadKuliner();
  }

  @override
  void dispose() {
    pencarianController.dispose();
    super.dispose();
  }

  int? _parseHarga(String value) {
    final angka = value.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(angka);
  }

  String _formatHarga(dynamic harga) {
    final angka = int.tryParse(harga.toString()) ?? 0;
    final hasil = angka.toString();
    final buffer = StringBuffer();

    for (int i = 0; i < hasil.length; i++) {
      buffer.write(hasil[i]);

      final sisa = hasil.length - i - 1;
      if (sisa > 0 && sisa % 3 == 0) {
        buffer.write('.');
      }
    }

    return 'Rp ${buffer.toString()}';
  }

  List<Map<String, dynamic>> get kulinerTerfilter {
    if (kataKunci.trim().isEmpty) {
      return daftarKuliner;
    }

    return daftarKuliner.where((kuliner) {
      final nama = kuliner['nama'].toString().toLowerCase();
      final kategori = kuliner['kategori'].toString().toLowerCase();
      final cari = kataKunci.toLowerCase();

      return nama.contains(cari) || kategori.contains(cari);
    }).toList();
  }

  Future<void> _loadKuliner() async {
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
          .showSnackBar(SnackBar(content: Text('Gagal mengambil data: $e')));
    }
  }

  Future<void> _formKuliner({Map<String, dynamic>? kuliner}) async {
    final bool sedangEdit = kuliner != null;

    final namaController = TextEditingController(
      text: sedangEdit ? kuliner['nama'].toString() : '',
    );

    final kategoriController = TextEditingController(
      text: sedangEdit ? kuliner['kategori'].toString() : '',
    );

    final hargaController = TextEditingController(
      text: sedangEdit ? kuliner['harga'].toString() : '',
    );

    final deskripsiController = TextEditingController(
      text: sedangEdit ? kuliner['deskripsi'].toString() : '',
    );

    final formKey = GlobalKey<FormState>();

    final berhasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(sedangEdit ? 'Edit Kuliner' : 'Tambah Kuliner'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: namaController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Kuliner',
                      prefixIcon: Icon(Icons.restaurant),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama harus diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: kategoriController,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      prefixIcon: Icon(Icons.category),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Kategori harus diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: hargaController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga (Rp)',
                      prefixIcon: Icon(Icons.payments),
                      hintText: 'Contoh: 10000',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final harga = _parseHarga(value ?? '');

                      if (harga == null || harga <= 0) {
                        return 'Masukkan harga yang valid';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: deskripsiController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi',
                      prefixIcon: Icon(Icons.description),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Deskripsi harus diisi';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: hijau,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final data = {
                  'nama': namaController.text.trim(),
                  'kategori': kategoriController.text.trim(),
                  'harga': _parseHarga(hargaController.text.trim())!,
                  'deskripsi': deskripsiController.text.trim(),
                };

                try {
                  if (sedangEdit) {
                    await DBHelper.updateKuliner(kuliner['id'] as int, data);
                  } else {
                    await DBHelper.tambahKuliner(data);
                  }

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext, true);
                  }
                } catch (e) {
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(content: Text('Gagal menyimpan: $e')),
                    );
                  }
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    namaController.dispose();
    kategoriController.dispose();
    hargaController.dispose();
    deskripsiController.dispose();

    if (berhasil == true) {
      await _loadKuliner();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            sedangEdit
                ? 'Kuliner berhasil diperbarui'
                : 'Kuliner berhasil ditambahkan',
          ),
        ),
      );
    }
  }

  Future<void> _hapusKuliner(int id, String nama) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Kuliner'),
          content: Text('Yakin ingin menghapus $nama?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (konfirmasi == true) {
      try {
        await DBHelper.hapusKuliner(id);
        await _loadKuliner();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kuliner berhasil dihapus')),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
      }
    }
  }

  void _bukaDetail(Map<String, dynamic> kuliner) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return DetailScreen(kuliner: kuliner);
        },
      ),
    );
  }

  Widget _kartuRingkasan({
    required IconData icon,
    required String judul,
    required String jumlah,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: hijau, size: 27),
            const SizedBox(height: 10),
            Text(
              jumlah,
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            Text(
              judul,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartuKuliner(Map<String, dynamic> kuliner) {
    return Card(
      color: Colors.white,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => _bukaDetail(kuliner),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 65,
                height: 65,
                decoration: BoxDecoration(
                  color: const Color(0xFFE1F3EA),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(Icons.restaurant, color: hijau, size: 34),
              ),
              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kuliner['nama'].toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      kuliner['kategori'].toString(),
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _formatHarga(kuliner['harga']),
                      style: TextStyle(
                        color: hijau,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuButton<String>(
                onSelected: (pilihan) {
                  if (pilihan == 'detail') {
                    _bukaDetail(kuliner);
                  } else if (pilihan == 'edit') {
                    _formKuliner(kuliner: kuliner);
                  } else if (pilihan == 'hapus') {
                    _hapusKuliner(
                      kuliner['id'] as int,
                      kuliner['nama'].toString(),
                    );
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'detail',
                    child: Row(
                      children: [
                        Icon(Icons.visibility, color: Colors.green),
                        SizedBox(width: 8),
                        Text('Detail'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'hapus',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Hapus'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final jumlahKategori = daftarKuliner
        .map((item) => item['kategori'].toString())
        .toSet()
        .length;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F5),

      appBar: AppBar(
        title: const Text(
          'Kuliner Nusantara',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadKuliner,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),

      body: sedangMemuat
          ? Center(child: CircularProgressIndicator(color: hijau))
          : RefreshIndicator(
              onRefresh: _loadKuliner,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF087F5B), Color(0xFF20A477)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selamat Datang!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Jelajahi kekayaan kuliner khas Riau '
                          'dalam satu aplikasi.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                        SizedBox(height: 12),
                        Icon(
                          Icons.restaurant_menu,
                          color: Colors.white,
                          size: 40,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Ringkasan Data',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      _kartuRingkasan(
                        icon: Icons.restaurant,
                        judul: 'Total Kuliner',
                        jumlah: daftarKuliner.length.toString(),
                      ),
                      const SizedBox(width: 12),
                      _kartuRingkasan(
                        icon: Icons.category,
                        judul: 'Kategori',
                        jumlah: jumlahKategori.toString(),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Cari Kuliner',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: pencarianController,
                    onChanged: (value) {
                      setState(() {
                        kataKunci = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari nama atau kategori kuliner...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: kataKunci.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                pencarianController.clear();
                                setState(() {
                                  kataKunci = '';
                                });
                              },
                              icon: const Icon(Icons.close),
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Daftar Kuliner',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${kulinerTerfilter.length} data',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  if (kulinerTerfilter.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.search_off,
                            size: 55,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            daftarKuliner.isEmpty
                                ? 'Belum ada data kuliner'
                                : 'Kuliner tidak ditemukan',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  else
                    ...kulinerTerfilter.map(_kartuKuliner),

                  const SizedBox(height: 75),
                ],
              ),
            ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _formKuliner(),
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kuliner'),
      ),
    );
  }
}
