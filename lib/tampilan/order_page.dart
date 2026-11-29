import 'package:flutter/material.dart';
import '../data/order_api.dart';
import '../model/order.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final _api = OrderApi();
  final _cariC = TextEditingController();

  List<Order> _daftar = [];
  bool _memuat = true;
  String? _pesanError;
  bool _dariCache = false;
  String? _pesanCache;
  String _kataKunci = '';

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  @override
  void dispose() {
    _cariC.dispose();
    _api.tutup();
    super.dispose();
  }

  Future<void> _muatData() async {
    setState(() {
      _memuat = true;
      _pesanError = null;
    });

    try {
      final hasil = await _api.ambilDenganCadangan();
      if (!mounted) return;
      setState(() {
        _daftar = List<Order>.from(hasil.daftar);
        _dariCache = hasil.dariCache;
        _pesanCache = hasil.pesanCache;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = e.toString();
        _memuat = false;
      });
    }
  }

  // 1. POST: Kirim order baru dan tambahkan langsung ke daftar teratas
  Future<void> _kirimOrderDialog() async {
    final formKey = GlobalKey<FormState>();
    final judulC = TextEditingController(
      text: 'Order Pengiriman Baru SiLog',
    );
    final ketC = TextEditingController(
      text: '4 koli, berat 35 kg, layanan kargo kilat',
    );
    final userC = TextEditingController(text: '7');

    await showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Kirim Order Baru (POST)'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: judulC,
                  decoration: const InputDecoration(
                    labelText: 'Judul Order *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Judul wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: ketC,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan Order *',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Keterangan wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: userC,
                  decoration: const InputDecoration(
                    labelText: 'ID Pelanggan (userId) *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) => int.tryParse(v ?? '') == null
                      ? 'Harus berupa angka'
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Batal'),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.cloud_upload),
            label: const Text('Kirim (POST)'),
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogCtx);
                try {
                  final orderBaru = Order(
                    idPelanggan: int.parse(userC.text.trim()),
                    judul: judulC.text.trim(),
                    keterangan: ketC.text.trim(),
                  );
                  final hasil = await _api.kirimOrder(orderBaru);
                  if (!mounted) return;

                  // Update UI: masukkan ke urutan paling atas
                  setState(() {
                    _daftar.insert(0, hasil);
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Order #${hasil.id} berhasil terkirim ke server dan ditambahkan ke daftar!',
                      ),
                      backgroundColor: Colors.green.shade700,
                    ),
                  );
                } on GagalApi catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal mengirim order: $e'),
                      backgroundColor: Colors.red.shade700,
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }

  // 2. PUT: Memperbarui order dan langsung mengubah tampilan di daftar
  Future<void> _ujiPerbarui(Order order) async {
    final judulBaruC = TextEditingController(
      text: order.judul.contains('(Revisi)')
          ? order.judul
          : '${order.judul} (Revisi)',
    );
    final ketBaruC = TextEditingController(text: order.keterangan);

    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text('Edit Order #${order.id} (PUT)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: judulBaruC,
              decoration: const InputDecoration(
                labelText: 'Judul Baru',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ketBaruC,
              decoration: const InputDecoration(
                labelText: 'Keterangan',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Simpan (PUT)'),
          ),
        ],
      ),
    );

    if (setuju == true) {
      try {
        final orderUpdate = order.salinDengan(
          judul: judulBaruC.text.trim(),
          keterangan: ketBaruC.text.trim(),
        );
        final diperbarui = await _api.perbaruiOrder(orderUpdate);
        if (!mounted) return;

        // Update UI: ubah item yang sesuai di daftar
        setState(() {
          final index = _daftar.indexWhere((o) => o.id == order.id);
          if (index != -1) {
            _daftar[index] = diperbarui;
          }
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Order #${diperbarui.id} berhasil diperbarui di server & tampilan!',
            ),
            backgroundColor: Colors.blue.shade700,
          ),
        );
      } on GagalApi catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memperbarui: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  // 3. DELETE: Menghapus order dan langsung menghilangkannya dari daftar
  Future<void> _ujiHapus(Order order) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Hapus Order (DELETE)'),
        content: Text('Yakin ingin menghapus Order #${order.id}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (setuju == true && order.id != null) {
      try {
        final sukses = await _api.hapusOrder(order.id!);
        if (!mounted) return;
        if (sukses) {
          // Update UI: hapus item dari daftar
          setState(() {
            _daftar.removeWhere((o) => o.id == order.id);
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Order #${order.id} berhasil dihapus dari server & daftar!',
              ),
              backgroundColor: Colors.red.shade700,
            ),
          );
        }
      } on GagalApi catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter di sisi klien berdasarkan judul
    final dataTersaring = _daftar.where((o) {
      if (_kataKunci.isEmpty) return true;
      return o.judul.toLowerCase().contains(_kataKunci) ||
          o.keterangan.toLowerCase().contains(_kataKunci);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Layanan Web'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang',
            onPressed: _muatData,
          ),
        ],
      ),
      body: Column(
        children: [
          // Kolom Pencarian (Tugas Praktikum 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _cariC,
              decoration: InputDecoration(
                hintText: 'Cari order berdasarkan judul / rute / barang...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _cariC.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _cariC.clear();
                          setState(() => _kataKunci = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: (v) {
                setState(() => _kataKunci = v.trim().toLowerCase());
              },
            ),
          ),

          // Konten Utama
          Expanded(
            child: _memuat
                ? const Center(child: CircularProgressIndicator())
                : _pesanError != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.cloud_off,
                                size: 64,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _pesanError!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: _muatData,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          // Spanduk jika menampilkan data lokal cadangan (Langkah F)
                          if (_dariCache)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              color: Colors.amber.shade800,
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.storage,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _pesanCache ??
                                          'Menampilkan data tersimpan secara lokal',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Menampilkan ${dataTersaring.length} dari ${_daftar.length} order',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                if (_kataKunci.isNotEmpty)
                                  Text(
                                    'Filter: "$_kataKunci"',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: Colors.blue),
                                  ),
                              ],
                            ),
                          ),
                          const Divider(height: 1),

                          Expanded(
                            child: dataTersaring.isEmpty
                                ? const Center(
                                    child: Text('Data order tidak ditemukan'),
                                  )
                                : RefreshIndicator(
                                    onRefresh: _muatData,
                                    child: ListView.separated(
                                      itemCount: dataTersaring.length,
                                      separatorBuilder:
                                          (context, index) =>
                                              const Divider(height: 1),
                                      itemBuilder: (context, i) {
                                        final o = dataTersaring[i];
                                        return ListTile(
                                          leading: CircleAvatar(
                                            child: Text(
                                              '${o.id ?? i + 1}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          title: Text(
                                            o.judul,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          subtitle: Text(
                                            o.keterangan,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .primaryContainer,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  'Plg ${o.idPelanggan}',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onPrimaryContainer,
                                                  ),
                                                ),
                                              ),
                                              PopupMenuButton<String>(
                                                tooltip: 'Aksi Order',
                                                onSelected: (aksi) {
                                                  if (aksi == 'edit') {
                                                    _ujiPerbarui(o);
                                                  } else if (aksi == 'hapus') {
                                                    _ujiHapus(o);
                                                  }
                                                },
                                                itemBuilder: (context) => [
                                                  const PopupMenuItem(
                                                    value: 'edit',
                                                    child: Row(
                                                      children: [
                                                        Icon(Icons.edit,
                                                            size: 18),
                                                        SizedBox(width: 8),
                                                        Text('Uji PUT (Edit)'),
                                                      ],
                                                    ),
                                                  ),
                                                  const PopupMenuItem(
                                                    value: 'hapus',
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          Icons.delete,
                                                          size: 18,
                                                          color: Colors.red,
                                                        ),
                                                        SizedBox(width: 8),
                                                        Text(
                                                          'Uji DELETE (Hapus)',
                                                          style: TextStyle(
                                                            color: Colors.red,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                          ),
                        ],
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _kirimOrderDialog,
        icon: const Icon(Icons.cloud_upload),
        label: const Text('Kirim Order'),
      ),
    );
  }
}
