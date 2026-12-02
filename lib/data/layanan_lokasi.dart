import 'package:geolocator/geolocator.dart';

enum JenisGagalLokasi {
  layananMati,
  ditolakSementara,
  ditolakPermanen,
}

class LokasiDitolak implements Exception {
  final String pesan;
  final JenisGagalLokasi jenis;

  LokasiDitolak(this.pesan, {required this.jenis});

  @override
  String toString() => pesan;
}

class LayananLokasi {
  Future<Position> posisiSekarang() async {
    final aktif = await Geolocator.isLocationServiceEnabled();
    if (!aktif) {
      throw LokasiDitolak(
        'Layanan lokasi pada perangkat belum diaktifkan.',
        jenis: JenisGagalLokasi.layananMati,
      );
    }

    var izin = await Geolocator.checkPermission();
    if (izin == LocationPermission.denied) {
      izin = await Geolocator.requestPermission();
    }

    if (izin == LocationPermission.denied) {
      throw LokasiDitolak(
        'Izin lokasi ditolak. Fitur pelacakan tidak dapat digunakan.',
        jenis: JenisGagalLokasi.ditolakSementara,
      );
    }

    if (izin == LocationPermission.deniedForever) {
      throw LokasiDitolak(
        'Izin lokasi ditolak permanen. Aktifkan kembali melalui pengaturan perangkat.',
        jenis: JenisGagalLokasi.ditolakPermanen,
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 30),
      ),
    );
  }

  Stream<Position> pantauPosisi() => Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 25,
        ),
      );

  double jarakMeter(double lat1, double lon1, double lat2, double lon2) =>
      Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
}
