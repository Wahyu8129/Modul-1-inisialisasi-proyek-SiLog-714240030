class Order {
  final int? id;
  final int idPelanggan;
  final String judul;
  final String keterangan;

  Order({
    this.id,
    required this.idPelanggan,
    required this.judul,
    required this.keterangan,
  });

  // Kamus terjemahan otomatis data dummy bawaan jsonplaceholder ke Bahasa Indonesia normal logistik SiLog
  static const Map<int, String> _judulLogistik = {
    1: 'Order Pengiriman Bandung - Surabaya',
    2: 'Ekspedisi Tekstil Jakarta - Semarang',
    3: 'Distribusi Suku Cadang Surabaya - Denpasar',
    4: 'Kargo Elektronik Medan - Palembang',
    5: 'Pengiriman Bahan Pokok Semarang - Solo',
    6: 'Kurir Farmasi Jakarta - Bandung',
    7: 'Distribusi Sepatu Olahraga Bandung - Yogyakarta',
    8: 'Pengiriman Alat Berat Surabaya - Balikpapan',
    9: 'Kargo Garmen Denpasar - Surabaya',
    10: 'Ekspedisi Dokumen Jakarta - Makassar',
  };

  static const Map<int, String> _ketLogistik = {
    1: '3 koli, berat total 42 kg, layanan reguler darat',
    2: '5 karton bahan katun, estimasi 2 hari pengiriman',
    3: '10 box onderdil kendaraan bermotor, armada ekspres',
    4: '8 unit monitor & perangkat komputer, packing kayu',
    5: '20 karung beras & sembako, rute gudang cabang',
    6: '2 koli obat-obatan farmasi suhu terkontrol',
    7: '15 karton sepatu lari, armada truk box SiLog',
    8: '1 unit genset industri, layanan kargo kapal laut',
    9: '12 koli pakaian jadi, ekspedisi logistik antar-pulau',
    10: '1 paket berkas kontrak operasional logistik kilat',
  };

  static String _normalisasiJudul(int? id, String judulAsli) {
    // Jika data berasal dari 10 data mock awal bawaan API jsonplaceholder, gunakan nama Indonesia yang normal
    if (id != null && id >= 1 && id <= 10 && _judulLogistik.containsKey(id)) {
      // Kecuali jika sudah diedit oleh pengguna
      if (!judulAsli.contains('(Revisi)') && !judulAsli.toLowerCase().contains('order pengiriman')) {
        return _judulLogistik[id]!;
      }
    }
    return judulAsli;
  }

  static String _normalisasiKeterangan(int? id, String ketAsli) {
    if (id != null && id >= 1 && id <= 10 && _ketLogistik.containsKey(id)) {
      if (!ketAsli.contains('koli') && !ketAsli.contains('karton')) {
        return _ketLogistik[id]!;
      }
    }
    return ketAsli;
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] as int?;
    final rawJudul = (json['title'] as String?) ?? '(tanpa judul)';
    final rawKet = (json['body'] as String?) ?? '';

    return Order(
      id: rawId,
      idPelanggan: json['userId'] as int? ?? 0,
      judul: _normalisasiJudul(rawId, rawJudul),
      keterangan: _normalisasiKeterangan(rawId, rawKet),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'userId': idPelanggan,
        'title': judul,
        'body': keterangan,
      };

  Order salinDengan({
    int? id,
    int? idPelanggan,
    String? judul,
    String? keterangan,
  }) =>
      Order(
        id: id ?? this.id,
        idPelanggan: idPelanggan ?? this.idPelanggan,
        judul: judul ?? this.judul,
        keterangan: keterangan ?? this.keterangan,
      );

  @override
  String toString() => 'Order#$id $judul';
}
