import 'package:flutter/material.dart';
import '../data/data_contoh.dart';
import '../data/pengiriman_repository.dart';
import '../main.dart';
import '../model/pengiriman.dart';
import '../widget/kartu_pengiriman.dart';
import 'detail_pengiriman_page.dart';
import 'form_pengiriman_page.dart';
import 'order_page.dart';
import 'peta_armada_page.dart';
import 'pindai_stok_helper.dart';
import 'stok_page.dart';

class DaftarPengirimanPage extends StatefulWidget {
  const DaftarPengirimanPage({super.key});

  @override
  State<DaftarPengirimanPage> createState() => _DaftarPengirimanPageState();
}

class _DaftarPengirimanPageState extends State<DaftarPengirimanPage> {
  late List<Pengiriman> _daftar;
  String _filterStatus = 'Semua';

  @override
  void initState() {
    super.initState();
    _daftar = List<Pengiriman>.from(dataPengiriman);
    _muatDariSembast();
  }

  Future<void> _muatDariSembast() async {
    try {
      final tersimpan = await PengirimanRepository.instance
          .muatAtauInisialisasi(dataPengiriman);
      if (!mounted || tersimpan.isEmpty) return;
      setState(() {
        _daftar = tersimpan;
      });
    } catch (_) {
      // Tetap gunakan daftar in-memory bila Sembast I/O tidak tersedia pada test
    }
  }

  List<Pengiriman> get _hasilSaring => _filterStatus == 'Semua'
      ? _daftar
      : _daftar.where((p) => p.status == _filterStatus).toList();

  Future<void> _bukaFormulir() async {
    final hasil = await Navigator.push<Pengiriman>(
      context,
      MaterialPageRoute(
        builder: (_) => FormPengirimanPage(
          resiTerdaftar: _daftar.map((p) => p.resi).toList(),
        ),
      ),
    );

    if (hasil != null) {
      setState(() => _daftar.insert(0, hasil));
      try {
        await PengirimanRepository.instance.simpan(hasil);
      } catch (_) {}
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pengiriman ${hasil.resi} berhasil ditambahkan'),
          backgroundColor: Colors.green.shade700,
        ),
      );
    }
  }

  Future<void> _bukaDetail(Pengiriman item) async {
    final hasilHapus = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPengirimanPage(
          pengiriman: item,
          onPerbarui: (terbaru) {
            if (!mounted) return;
            setState(() {
              final idx = _daftar.indexWhere((p) => p.resi == terbaru.resi);
              if (idx != -1) {
                _daftar[idx] = terbaru;
              }
            });
          },
        ),
      ),
    );

    // Tugas 3: Bila pengguna menyetujui hapus dari layar detail
    if (hasilHapus == true) {
      setState(() {
        _daftar.removeWhere((p) => p.resi == item.resi);
      });
      try {
        await PengirimanRepository.instance.hapus(item.resi);
      } catch (_) {}
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pengiriman ${item.resi} berhasil dihapus'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const opsi = ['Semua', 'Menunggu Pickup', 'Dalam Perjalanan', 'Diterima'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Pengiriman'),
        actions: [
          // Modul 10: Tombol Pindai Kode Barang
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Pindai Kode Barang',
            onPressed: () => jalankanPemindaianStok(context),
          ),
          // Modul 10: Tombol Navigasi ke PetaArmadaPage
          IconButton(
            icon: const Icon(Icons.map_outlined),
            tooltip: 'Posisi Armada',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PetaArmadaPage(daftarPengiriman: _daftar),
                ),
              );
            },
          ),
          // Modul 09: Tombol Navigasi ke OrderPage (Layanan Web REST API)
          IconButton(
            icon: const Icon(Icons.cloud_download_outlined),
            tooltip: 'Order Layanan Web',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrderPage()),
              );
            },
          ),
          // Langkah E: Tombol Navigasi ke StokPage
          IconButton(
            icon: const Icon(Icons.inventory_2_outlined),
            tooltip: 'Stok Gudang',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StokPage()),
              );
            },
          ),
          // Tugas Praktikum 3: Tombol Ubah Mode Tema (Gelap / Terang)
          IconButton(
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode
                  : Icons.dark_mode_outlined,
            ),
            tooltip: 'Ubah Mode Tema',
            onPressed: () => SiLogApp.of(context)?.toggleTheme(),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: opsi.map((o) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(o),
                    selected: _filterStatus == o,
                    onSelected: (_) => setState(() => _filterStatus = o),
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              'Menampilkan ${_hasilSaring.length} dari ${_daftar.length} data',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Expanded(
            child: _hasilSaring.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                        SizedBox(height: 12),
                        Text(
                          'Tidak ada data pengiriman',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _hasilSaring.length,
                    itemBuilder: (context, i) {
                      final item = _hasilSaring[i];
                      return KartuPengiriman(
                        pengiriman: item,
                        onTap: () => _bukaDetail(item),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bukaFormulir,
        icon: const Icon(Icons.add),
        label: const Text('Pengiriman Baru'),
      ),
    );
  }
}
