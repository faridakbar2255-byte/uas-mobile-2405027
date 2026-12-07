import 'package:flutter/material.dart';

class DetailScreen extends StatelessWidget {
  final Map<String, dynamic> kuliner;

  const DetailScreen({super.key, required this.kuliner});

  @override
  Widget build(BuildContext context) {
    const hijau = Color(0xFF087F5B);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F5),

      appBar: AppBar(
        title: const Text('Detail Kuliner'),
        backgroundColor: hijau,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // GAMBAR ILUSTRASI
            Container(
              width: double.infinity,
              height: 220,
              decoration: BoxDecoration(
                color: const Color(0xFFDDF2E7),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.restaurant_menu, size: 100, color: hijau),
            ),

            const SizedBox(height: 22),

            // NAMA KULINER
            Text(
              kuliner['nama'].toString(),
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            // KATEGORI
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFDDF2E7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                kuliner['kategori'].toString(),
                style: const TextStyle(
                  color: hijau,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // HARGA
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(
                  Icons.payments_outlined,
                  color: hijau,
                  size: 30,
                ),
                title: const Text('Harga Kuliner'),
                subtitle: Text(
                  'Rp ${kuliner['harga']}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: hijau,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // DESKRIPSI
            const Text(
              'Deskripsi Kuliner',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  kuliner['deskripsi'].toString(),
                  style: const TextStyle(fontSize: 15, height: 1.6),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // TOMBOL KEMBALI
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back),
                label: const Text('Kembali'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: hijau,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
