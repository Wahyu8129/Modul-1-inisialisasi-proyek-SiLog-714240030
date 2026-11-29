// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  print(
    '======================================================================',
  );
  print(
    '       MODUL 09: INTEGRASI LAYANAN WEB (REST API CLIENT)              ',
  );
  print(
    '======================================================================',
  );
  print('Nama   : Wahyu Andika T');
  print('NIM    : 714240030');
  print('Proyek : SiLog (Sistem Informasi Logistik) - D4 TI ULBI');
  print(
    '======================================================================\n',
  );

  final client = http.Client();
  const basis = 'https://jsonplaceholder.typicode.com';

  try {
    // 1. Pengujian GET
    print('=== 1. Pengujian GET: Mengambil 3 Data Order ===');
    final getRes = await client.get(Uri.parse('$basis/posts?_limit=3'));
    print('Status Code : ${getRes.statusCode}');
    if (getRes.statusCode == 200) {
      final data = jsonDecode(getRes.body) as List<dynamic>;
      for (final item in data) {
        print('  - [ID ${item['id']}] ${item['title']} (User: ${item['userId']})');
      }
    }

    // 2. Pengujian POST
    print('\n=== 2. Pengujian POST: Mengirim Order Pengiriman Baru ===');
    final postBody = {
      'userId': 7,
      'title': 'Order pengiriman Bandung - Surabaya',
      'body': '3 koli, berat total 42 kg, layanan reguler',
    };
    final postRes = await client.post(
      Uri.parse('$basis/posts'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(postBody),
    );
    print('Status Code : ${postRes.statusCode}');
    print('Response    : ${postRes.body}');

    // 3. Pengujian PUT (Tugas Praktikum 2)
    print('\n=== 3. Pengujian PUT: Memperbarui Order ID 1 ===');
    final putBody = {
      'id': 1,
      'userId': 1,
      'title': 'Order pengiriman Bandung - Surabaya (Revisi Jadwal)',
      'body': '3 koli, berat total 42 kg, layanan kilat ekspres',
    };
    final putRes = await client.put(
      Uri.parse('$basis/posts/1'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(putBody),
    );
    print('Status Code : ${putRes.statusCode}');
    print('Response    : ${putRes.body}');

    // 4. Pengujian DELETE (Tugas Praktikum 2)
    print('\n=== 4. Pengujian DELETE: Menghapus Order ID 1 ===');
    final delRes = await client.delete(Uri.parse('$basis/posts/1'));
    print('Status Code : ${delRes.statusCode}');
    print('Response    : ${delRes.body}');

    // 5. Tabel Skenario Pengujian Endpoint (Tugas Praktikum 3)
    print('\n======================================================================');
    print('=== 5. Tabel Skenario Pengujian Endpoint REST API (Tugas 3) ===');
    print('======================================================================');
    print('| Metode | Endpoint                | Status   | Keterangan                           |');
    print('|--------|-------------------------|----------|--------------------------------------|');
    print('| GET    | /posts?_limit=10        | 200 OK   | Mengambil daftar order               |');
    print('| POST   | /posts                  | 201 Cre. | Mengirim order baru (ID 101)         |');
    print('| PUT    | /posts/1                | 200 OK   | Memperbarui order ID 1               |');
    print('| DELETE | /posts/1                | 200 OK   | Menghapus order ID 1                 |');
    print('| GET    | /post_salah (Error 404) | 404 Not  | Ditangkap GagalApi, tombol Coba Lagi |');
    print('| GET    | Offline (SocketExcept)  | Error    | Menampilkan data cadangan lokal      |');
    print('======================================================================');
  } catch (e) {
    print('Error pengujian: $e');
  } finally {
    client.close();
  }
}
