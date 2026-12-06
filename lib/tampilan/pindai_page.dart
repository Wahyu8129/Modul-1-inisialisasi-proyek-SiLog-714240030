import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class PindaiPage extends StatefulWidget {
  const PindaiPage({super.key});

  @override
  State<PindaiPage> createState() => _PindaiPageState();
}

class _PindaiPageState extends State<PindaiPage> {
  final MobileScannerController _kontrol = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  final List<String> _hasilPindai = [];
  DateTime _terakhir = DateTime.fromMillisecondsSinceEpoch(0);
  bool _sudahKeluar = false;

  @override
  void dispose() {
    _kontrol.dispose();
    super.dispose();
  }

  void _keluarDenganHasil() {
    if (_sudahKeluar) return;
    _sudahKeluar = true;
    Navigator.pop(context, List<String>.from(_hasilPindai));
  }

  void _onDeteksi(BarcodeCapture capture) {
    final sekarang = DateTime.now();
    if (sekarang.difference(_terakhir) < const Duration(milliseconds: 800)) {
      return; // peredam pengulangan
    }
    _terakhir = sekarang;

    for (final kode in capture.barcodes) {
      final nilai = kode.rawValue;
      if (nilai == null || nilai.trim().isEmpty || _hasilPindai.contains(nilai)) {
        continue;
      }
      setState(() => _hasilPindai.insert(0, nilai));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kode terbaca: $nilai')),
      );
    }
  }

  Widget _bangunTampilanError(BuildContext context, MobileScannerException error) {
    final ditolak = error.errorCode == MobileScannerErrorCode.permissionDenied;
    final pesan = ditolak
        ? 'Izin kamera ditolak. Aplikasi membutuhkan akses kamera untuk memindai kode barang.'
        : 'Kamera tidak dapat diakses (${error.errorCode.name}).';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              ditolak ? Icons.no_photography_outlined : Icons.videocam_off_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 8),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            if (kIsWeb)
              const Text(
                'Petunjuk browser: klik ikon di address bar, ubah izin kamera menjadi Izinkan, lalu muat ulang halaman.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => _kontrol.start(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba lagi'),
                ),
                if (!kIsWeb && ditolak)
                  OutlinedButton.icon(
                    onPressed: () => Geolocator.openAppSettings(),
                    icon: const Icon(Icons.settings),
                    label: const Text('Buka Pengaturan'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _keluarDenganHasil();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pindai Kode Barang'),
          actions: [
            if (!kIsWeb)
              IconButton(
                icon: const Icon(Icons.flash_on),
                tooltip: 'Senter',
                onPressed: () => _kontrol.toggleTorch(),
              ),
            IconButton(
              icon: const Icon(Icons.cameraswitch),
              tooltip: 'Ganti Kamera',
              onPressed: () => _kontrol.switchCamera(),
            ),
          ],
        ),
        body: Column(
          children: [
            SizedBox(
              height: 280,
              child: MobileScanner(
                controller: _kontrol,
                onDetect: _onDeteksi,
                errorBuilder: _bangunTampilanError,
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Barang terpindai: ${_hasilPindai.length}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            Expanded(
              child: _hasilPindai.isEmpty
                  ? const Center(
                      child: Text(
                        'Arahkan kamera ke QR Code atau kode batang barang',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _hasilPindai.length,
                      itemBuilder: (context, i) => ListTile(
                        leading: const Icon(Icons.qr_code_2),
                        title: Text(_hasilPindai[i]),
                        subtitle: Text(
                          'Urutan bongkar muat ke-${_hasilPindai.length - i}',
                        ),
                      ),
                    ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _keluarDenganHasil,
          icon: const Icon(Icons.check),
          label: const Text('Selesai'),
        ),
      ),
    );
  }
}
