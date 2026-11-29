import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:project_1/data/order_api.dart';
import 'package:project_1/model/order.dart';

void main() {
  group('Pengujian Model Order & Serialisasi JSON', () {
    test('fromJson dan toJson bekerja dengan tepat', () {
      final json = {
        'id': 101,
        'userId': 7,
        'title': 'Order Pengiriman BDG - SUB',
        'body': '3 koli, total 42 kg',
      };

      final order = Order.fromJson(json);
      expect(order.id, 101);
      expect(order.idPelanggan, 7);
      expect(order.judul, 'Order Pengiriman BDG - SUB');
      expect(order.keterangan, '3 koli, total 42 kg');

      final keJson = order.toJson();
      expect(keJson['id'], 101);
      expect(keJson['userId'], 7);
      expect(keJson['title'], 'Order Pengiriman BDG - SUB');
      expect(keJson['body'], '3 koli, total 42 kg');
    });

    test('salinDengan memperbarui nilai judul dan keterangan', () {
      final order = Order(
        id: 1,
        idPelanggan: 7,
        judul: 'Judul Asli',
        keterangan: 'Keterangan Asli',
      );

      final diubah = order.salinDengan(judul: 'Judul Baru');
      expect(diubah.id, 1);
      expect(diubah.judul, 'Judul Baru');
      expect(diubah.keterangan, 'Keterangan Asli');
    });
  });

  group('Pengujian Layanan OrderApi (GET, POST, PUT, DELETE)', () {
    test('GET: Berhasil mengambil daftar order (200 OK)', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/posts');
        expect(request.url.queryParameters['_limit'], '2');
        final data = [
          {'id': 1, 'userId': 1, 'title': 'Order 1', 'body': 'Ket 1'},
          {'id': 2, 'userId': 1, 'title': 'Order 2', 'body': 'Ket 2'},
        ];
        return http.Response(jsonEncode(data), 200);
      });

      final api = OrderApi(client: mockClient);
      final hasil = await api.ambilDaftar(limit: 2);
      expect(hasil.length, 2);
      expect(hasil[0].judul, 'Order Pengiriman Bandung - Surabaya');
      expect(hasil[1].judul, 'Ekspedisi Tekstil Jakarta - Semarang');
    });

    test('GET: Melempar GagalApi saat status 404', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Not Found', 404);
      });

      final api = OrderApi(client: mockClient);
      expect(() => api.ambilDaftar(), throwsA(isA<GagalApi>()));
    });

    test('POST: Berhasil mengirim order baru (201 Created)', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['title'], 'Order Baru');
        return http.Response(
          jsonEncode({
            'id': 101,
            'userId': 7,
            'title': 'Order Baru',
            'body': 'Ket Baru',
          }),
          201,
        );
      });

      final api = OrderApi(client: mockClient);
      final terkirim = await api.kirimOrder(
        Order(idPelanggan: 7, judul: 'Order Baru', keterangan: 'Ket Baru'),
      );
      expect(terkirim.id, 101);
      expect(terkirim.judul, 'Order Baru');
    });

    test('PUT: Berhasil memperbarui order (200 OK - Tugas 2)', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.path, '/posts/1');
        return http.Response(
          jsonEncode({
            'id': 1,
            'userId': 7,
            'title': 'Order 1 (Revisi)',
            'body': 'Ket 1',
          }),
          200,
        );
      });

      final api = OrderApi(client: mockClient);
      final hasil = await api.perbaruiOrder(
        Order(id: 1, idPelanggan: 7, judul: 'Order 1 (Revisi)', keterangan: 'Ket 1'),
      );
      expect(hasil.id, 1);
      expect(hasil.judul, 'Order 1 (Revisi)');
    });

    test('DELETE: Berhasil menghapus order (200 OK - Tugas 2)', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'DELETE');
        expect(request.url.path, '/posts/1');
        return http.Response('{}', 200);
      });

      final api = OrderApi(client: mockClient);
      final sukses = await api.hapusOrder(1);
      expect(sukses, isTrue);
    });
  });
}
