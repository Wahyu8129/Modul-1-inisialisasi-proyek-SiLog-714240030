import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../data/layanan_lokasi.dart';
import '../data/pengiriman_repository.dart';
import '../model/pengiriman.dart';

class DetailPengirimanPage extends StatefulWidget {
  final Pengiriman pengiriman;
  final ValueChanged<Pengiriman>? onPerbarui;
  final LayananLokasi? layananLokasi;
  final ImagePicker? imagePicker;

  const DetailPengirimanPage({
    super.key,
    required this.pengiriman,
    this.onPerbarui,
    this.layananLokasi,
    this.imagePicker,
  });

  @override
  State<DetailPengirimanPage> createState() => _DetailPengirimanPageState();
}

class _DetailPengirimanPageState extends State<DetailPengirimanPage> {
  late final LayananLokasi _lokasi = widget.layananLokasi ?? LayananLokasi();
  late final ImagePicker _picker = widget.imagePicker ?? ImagePicker();

  bool _sedangBacaLokasi = false;
  bool _sedangAmbilFoto = false;

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          const Text(': '),
          Expanded(child: Text(nilai)),
        ],
      ),
    );
  }

  String _formatWaktu(DateTime waktu) {
    return '${waktu.day.toString().padLeft(2, '0')}/'
        '${waktu.month.toString().padLeft(2, '0')}/${waktu.year} '
        '${waktu.hour.toString().padLeft(2, '0')}:'
        '${waktu.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _simpanPerubahan() async {
    widget.onPerbarui?.call(widget.pengiriman);
    try {
      await PengirimanRepository.instance.simpan(widget.pengiriman);
    } catch (_) {
      // Abaikan bila plugin path_provider belum tersedia di lingkungan pengujian widget
    }
  }

  Future<void> _ubahStatusNonTerima(String statusBaru) async {
    setState(() {
      widget.pengiriman.ubahStatus(statusBaru);
    });
    await _simpanPerubahan();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Status pengiriman diubah ke "$statusBaru"'),
      ),
    );
  }

  // Tugas Praktikum 2: Catat koordinat lokasi saat status diubah menjadi Diterima
  Future<void> _terimaDenganLokasi() async {
    setState(() => _sedangBacaLokasi = true);
    try {
      final posisi = await _lokasi.posisiSekarang();
      if (!mounted) return;

      setState(() {
        widget.pengiriman.latTerima = posisi.latitude;
        widget.pengiriman.lonTerima = posisi.longitude;
        widget.pengiriman.ketelitianTerima = posisi.accuracy;
        widget.pengiriman.waktuTerima = DateTime.now();
        widget.pengiriman.ubahStatus('Diterima');
        _sedangBacaLokasi = false;
      });
      await _simpanPerubahan();
      if (!mounted) return;

      final ketelitianRendah = posisi.accuracy > 100;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ketelitianRendah
                ? 'Status Diterima & koordinat tersimpan (ketelitian ${posisi.accuracy.toStringAsFixed(0)} m, > 100 m).'
                : 'Status Diterima & koordinat serah terima berhasil dicatat (${posisi.accuracy.toStringAsFixed(0)} m).',
          ),
          backgroundColor:
              ketelitianRendah ? Colors.orange.shade800 : Colors.green.shade700,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangBacaLokasi = false);

      final pilihan = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Gagal Membaca Lokasi'),
          content: Text(
            'Tidak dapat memperoleh koordinat serah terima:\n$e\n\nPilih tindakan lanjutan:',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'batal'),
              child: const Text('Batal'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx, 'tanpa_koordinat'),
              child: const Text('Simpan tanpa koordinat'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'coba_lagi'),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );

      if (!mounted) return;
      if (pilihan == 'coba_lagi') {
        await _terimaDenganLokasi();
      } else if (pilihan == 'tanpa_koordinat') {
        setState(() {
          widget.pengiriman.waktuTerima = DateTime.now();
          widget.pengiriman.ubahStatus('Diterima');
        });
        await _simpanPerubahan();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Status diubah ke Diterima tanpa koordinat lokasi.'),
          ),
        );
      }
    }
  }

  // Tugas Praktikum 3: Ambil foto bukti serah terima dengan image_picker
  Future<void> _ambilFotoBukti() async {
    setState(() => _sedangAmbilFoto = true);
    try {
      final XFile? foto = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1280,
        imageQuality: 70,
      );
      if (foto == null) {
        if (mounted) setState(() => _sedangAmbilFoto = false);
        return;
      }
      final bytes = await foto.readAsBytes();
      if (!mounted) return;

      setState(() {
        widget.pengiriman.fotoBuktiBytes = bytes;
        _sedangAmbilFoto = false;
      });
      await _simpanPerubahan();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Foto bukti serah terima berhasil disimpan.'),
          backgroundColor: Colors.green.shade700,
        ),
      );
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() => _sedangAmbilFoto = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Akses kamera ditolak atau tidak tersedia: ${e.message ?? e.code}',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangAmbilFoto = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil foto bukti: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  // Tugas 3 Modul 07: Konfirmasi Hapus Data dengan AlertDialog
  Future<void> _konfirmasiHapus(BuildContext context) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text(
          'Apakah Anda yakin ingin menghapus data pengiriman ${widget.pengiriman.resi}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (setuju == true && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pengiriman;
    final tgl = p.tanggalKirim;
    final indeksSekarang = Pengiriman.urutanStatus.indexOf(p.status);
    final opsiStatusBerikutnya = indeksSekarang < 0
        ? Pengiriman.urutanStatus
        : Pengiriman.urutanStatus.sublist(indeksSekarang + 1);
    final fotoBytes = p.fotoBuktiBytes;

    return Scaffold(
      appBar: AppBar(
        title: Text(p.resi),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            tooltip: 'Hapus Pengiriman',
            onPressed: () => _konfirmasiHapus(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informasi Pengiriman',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Divider(height: 24),
            _baris('Nomor Resi', p.resi),
            _baris('Status', p.status),
            _baris('Gudang Asal', p.asal.nama),
            _baris('Kota Tujuan', p.kotaTujuan),
            _baris(
              'Tanggal Kirim',
              '${tgl.day}/${tgl.month}/${tgl.year}',
            ),
            if (opsiStatusBerikutnya.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Pembaruan Status',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: opsiStatusBerikutnya.map((statusBaru) {
                  final adalahTerima = statusBaru == 'Diterima';
                  return adalahTerima
                      ? FilledButton.icon(
                          onPressed:
                              _sedangBacaLokasi ? null : _terimaDenganLokasi,
                          icon: _sedangBacaLokasi
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.where_to_vote),
                          label: Text(
                            _sedangBacaLokasi
                                ? 'Membaca Lokasi...'
                                : 'Tandai Diterima',
                          ),
                        )
                      : OutlinedButton(
                          onPressed: _sedangBacaLokasi
                              ? null
                              : () => _ubahStatusNonTerima(statusBaru),
                          child: Text(statusBaru),
                        );
                }).toList(),
              ),
            ],
            if (p.waktuTerima != null || p.latTerima != null) ...[
              const SizedBox(height: 16),
              Text(
                'Data Serah Terima',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Divider(height: 24),
              if (p.waktuTerima != null)
                _baris('Waktu Diterima', _formatWaktu(p.waktuTerima!)),
              if (p.latTerima != null && p.lonTerima != null)
                _baris(
                  'Koordinat',
                  '${p.latTerima!.toStringAsFixed(6)}, ${p.lonTerima!.toStringAsFixed(6)}',
                )
              else
                _baris('Koordinat', 'Disimpan tanpa koordinat'),
              if (p.ketelitianTerima != null)
                _baris(
                  'Ketelitian',
                  '${p.ketelitianTerima!.toStringAsFixed(0)} meter',
                ),
            ],
            const SizedBox(height: 16),
            Text(
              'Rincian Barang',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Divider(height: 24),
            _baris('Kode Barang', p.barang.kode),
            _baris('Nama Barang', p.barang.nama),
            _baris('Berat Barang', '${p.barang.beratKg} kg'),
            _baris(
              'Harga Satuan',
              'Rp${p.barang.hargaSatuan.toStringAsFixed(0)}',
            ),
            _baris('Jumlah', '${p.jumlah} ${p.barang.satuan}'),
            _baris(
              'Nilai Barang',
              'Rp${p.nilaiBarang.toStringAsFixed(0)}',
            ),
            const SizedBox(height: 16),
            Text(
              'Bukti Serah Terima',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Divider(height: 24),
            if (fotoBytes != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  fotoBytes,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 12),
            ] else
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'Belum ada foto bukti serah terima.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: _sedangAmbilFoto ? null : _ambilFotoBukti,
                icon: _sedangAmbilFoto
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.camera_alt_outlined),
                label: Text(
                  fotoBytes == null ? 'Ambil Foto Bukti' : 'Ambil Ulang Foto Bukti',
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Kembali ke Daftar'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
                onPressed: () => _konfirmasiHapus(context),
                icon: const Icon(Icons.delete_forever),
                label: const Text('Hapus Pengiriman'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
