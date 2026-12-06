import 'package:flutter/material.dart';
import '../data/preferensi.dart';
import '../data/stok_repository.dart';
import 'pindai_page.dart';

/// Membuka [PindaiPage], menambah +1 stok tiap kode terdaftar di gudang aktif,
/// lalu menampilkan ringkasan hasil pemindaian. Mengembalikan `true` jika ada stok berubah.
Future<bool> jalankanPemindaianStok(BuildContext context) async {
  final hasil = await Navigator.push<List<String>>(
    context,
    MaterialPageRoute(builder: (_) => const PindaiPage()),
  );

  if (hasil == null || hasil.isEmpty || !context.mounted) return false;

  final pref = Preferensi();
  final repo = StokRepository.instance;
  await repo.pastikanContohB1024(preferensi: pref);
  final gudangAktif = await pref.ambilGudangTerakhir();
  final ringkasan = await repo.prosesHasilPindai(
    hasil,
    kodeGudang: gudangAktif,
  );

  if (!context.mounted) return ringkasan.berhasil.isNotEmpty;

  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Ringkasan Pemindaian ($gudangAktif)'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Berhasil ditambah (+1 unit): ${ringkasan.berhasil.length}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            if (ringkasan.berhasil.isEmpty)
              const Text('- Tidak ada kode terdaftar yang terpindai',
                  style: TextStyle(color: Colors.grey))
            else
              ...ringkasan.berhasil.map(
                (s) => Text(
                  '• ${s.kodeBarang} (${s.namaBarang}) → ${s.jumlah} unit',
                ),
              ),
            const SizedBox(height: 12),
            Text(
              'Kode tidak dikenal: ${ringkasan.tidakDikenal.length}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: ringkasan.tidakDikenal.isNotEmpty
                    ? Theme.of(ctx).colorScheme.error
                    : null,
              ),
            ),
            const SizedBox(height: 6),
            if (ringkasan.tidakDikenal.isEmpty)
              const Text('- Tidak ada', style: TextStyle(color: Colors.grey))
            else ...[
              ...ringkasan.tidakDikenal.map((k) => Text('• $k (tidak terdaftar)')),
              const SizedBox(height: 6),
              const Text(
                'Barang tidak dikenal tidak dibuat otomatis. Tambahkan lewat menu Stok Gudang bila perlu.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Tutup'),
        ),
      ],
    ),
  );

  return ringkasan.berhasil.isNotEmpty;
}
