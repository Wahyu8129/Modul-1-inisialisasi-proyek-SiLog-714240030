import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../data/layanan_lokasi.dart';
import '../model/pengiriman.dart';

class PetaArmadaPage extends StatefulWidget {
  final List<Pengiriman> daftarPengiriman;

  const PetaArmadaPage({
    super.key,
    this.daftarPengiriman = const [],
  });

  @override
  State<PetaArmadaPage> createState() => _PetaArmadaPageState();
}

class _PetaArmadaPageState extends State<PetaArmadaPage> {
  static const double _ambangKetelitianMeter = 100;

  final _layanan = LayananLokasi();
  final _peta = MapController();

  // Titik acuan: Gudang Utama Bandung
  static const _gudang = LatLng(-6.8842, 107.5731);

  LatLng? _posisiSaya;
  String? _pesanError;
  JenisGagalLokasi? _jenisGagal;
  double? _ketelitian;
  bool _memuatLokasi = false;

  Future<void> _bacaPosisi() async {
    setState(() {
      _memuatLokasi = true;
      _pesanError = null;
      _jenisGagal = null;
    });

    try {
      final Position p = await _layanan.posisiSekarang();
      if (!mounted) return;
      final titik = LatLng(p.latitude, p.longitude);
      setState(() {
        _posisiSaya = titik;
        _ketelitian = p.accuracy;
        _memuatLokasi = false;
      });
      _peta.move(titik, 14);
    } on LokasiDitolak catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = e.pesan;
        _jenisGagal = e.jenis;
        _memuatLokasi = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = 'Gagal membaca lokasi: $e';
        _jenisGagal = null;
        _memuatLokasi = false;
      });
    }
  }

  void _tampilkanInfoSerahTerima(Pengiriman item) {
    final waktu = item.waktuTerima;
    final teksWaktu = waktu == null
        ? '-'
        : '${waktu.day.toString().padLeft(2, '0')}/'
            '${waktu.month.toString().padLeft(2, '0')}/${waktu.year} '
            '${waktu.hour.toString().padLeft(2, '0')}:'
            '${waktu.minute.toString().padLeft(2, '0')}';
    final teksKetelitian = item.ketelitianTerima == null
        ? '-'
        : '${item.ketelitianTerima!.toStringAsFixed(0)} meter';

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.where_to_vote, color: Colors.green),
            const SizedBox(width: 8),
            Expanded(child: Text('Titik Serah Terima ${item.resi}')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nomor Pengiriman : ${item.resi}'),
            const SizedBox(height: 6),
            Text('Barang           : ${item.barang.nama} (${item.jumlah} ${item.barang.satuan})'),
            const SizedBox(height: 6),
            Text('Kota Tujuan      : ${item.kotaTujuan}'),
            const SizedBox(height: 6),
            Text('Waktu Diterima   : $teksWaktu'),
            const SizedBox(height: 6),
            Text('Ketelitian       : $teksKetelitian'),
            const SizedBox(height: 6),
            Text(
              'Koordinat        : ${item.latTerima!.toStringAsFixed(6)}, '
              '${item.lonTerima!.toStringAsFixed(6)}',
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _bangunBannerError() {
    return Container(
      width: double.infinity,
      color: Colors.red.shade50,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _pesanError!,
            style: TextStyle(
              color: Colors.red.shade900,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (kIsWeb && _jenisGagal != null) ...[
            const SizedBox(height: 6),
            Text(
              'Petunjuk browser: klik ikon di address bar, aktifkan izin Lokasi, lalu muat ulang halaman.',
              style: TextStyle(color: Colors.red.shade800, fontSize: 12),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (_jenisGagal == JenisGagalLokasi.ditolakSementara ||
                  _jenisGagal == null)
                FilledButton.tonalIcon(
                  onPressed: _memuatLokasi ? null : _bacaPosisi,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Minta izin lagi'),
                ),
              if (!kIsWeb && _jenisGagal == JenisGagalLokasi.ditolakPermanen)
                OutlinedButton.icon(
                  onPressed: () => Geolocator.openAppSettings(),
                  icon: const Icon(Icons.settings, size: 18),
                  label: const Text('Buka Pengaturan Aplikasi'),
                ),
              if (!kIsWeb && _jenisGagal == JenisGagalLokasi.layananMati)
                OutlinedButton.icon(
                  onPressed: () => Geolocator.openLocationSettings(),
                  icon: const Icon(Icons.location_on_outlined, size: 18),
                  label: const Text('Buka Pengaturan Lokasi'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final jarak = _posisiSaya == null
        ? null
        : _layanan.jarakMeter(
            _gudang.latitude,
            _gudang.longitude,
            _posisiSaya!.latitude,
            _posisiSaya!.longitude,
          );

    final titikSerahTerima = widget.daftarPengiriman
        .where((p) => p.latTerima != null && p.lonTerima != null)
        .toList();

    final ketelitianRendah =
        _ketelitian != null && _ketelitian! > _ambangKetelitianMeter;

    return Scaffold(
      appBar: AppBar(title: const Text('Posisi Armada')),
      body: Column(
        children: [
          if (_pesanError != null) _bangunBannerError(),
          if (ketelitianRendah)
            Container(
              width: double.infinity,
              color: Colors.amber.shade100,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: Colors.amber.shade900),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Peringatan: Ketelitian ${_ketelitian!.toStringAsFixed(0)} m (> 100 m). '
                      'Pembacaan berbasis jaringan kurang akurat untuk titik serah terima.',
                      style: TextStyle(
                        color: Colors.amber.shade900,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: FlutterMap(
              mapController: _peta,
              options: const MapOptions(
                initialCenter: _gudang,
                initialZoom: 12,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'id.ac.ulbi.silog',
                ),
                MarkerLayer(
                  markers: [
                    const Marker(
                      point: _gudang,
                      width: 44,
                      height: 44,
                      child: Tooltip(
                        message: 'Gudang Utama Bandung',
                        child: Icon(
                          Icons.warehouse,
                          size: 36,
                          color: Colors.brown,
                        ),
                      ),
                    ),
                    if (_posisiSaya != null)
                      Marker(
                        point: _posisiSaya!,
                        width: 44,
                        height: 44,
                        child: const Tooltip(
                          message: 'Posisi Armada Saat Ini',
                          child: Icon(
                            Icons.local_shipping,
                            size: 36,
                            color: Colors.indigo,
                          ),
                        ),
                      ),
                    ...titikSerahTerima.map(
                      (p) => Marker(
                        point: LatLng(p.latTerima!, p.lonTerima!),
                        width: 44,
                        height: 44,
                        child: GestureDetector(
                          onTap: () => _tampilkanInfoSerahTerima(p),
                          child: Tooltip(
                            message: 'Serah Terima ${p.resi}',
                            child: const Icon(
                              Icons.where_to_vote,
                              size: 36,
                              color: Colors.green,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_posisiSaya != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [_gudang, _posisiSaya!],
                        strokeWidth: 3,
                        color: Colors.indigo,
                      ),
                    ],
                  ),
                SimpleAttributionLayer.singleLink(
                  text: '© OpenStreetMap contributors',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                if (_posisiSaya != null) ...[
                  Text(
                    'Koordinat: ${_posisiSaya!.latitude.toStringAsFixed(6)}, '
                    '${_posisiSaya!.longitude.toStringAsFixed(6)}',
                  ),
                  Text('Ketelitian: ${_ketelitian?.toStringAsFixed(0)} meter'),
                  Text(
                    'Jarak dari gudang: '
                    '${(jarak! / 1000).toStringAsFixed(2)} km',
                  ),
                  const SizedBox(height: 8),
                ],
                if (titikSerahTerima.isNotEmpty) ...[
                  Text(
                    'Titik serah terima tercatat: ${titikSerahTerima.length} (ketuk marker hijau untuk detail)',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                ],
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _memuatLokasi ? null : _bacaPosisi,
                    icon: _memuatLokasi
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.my_location),
                    label: Text(
                      _memuatLokasi ? 'Membaca Posisi...' : 'Baca Posisi Saya',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
