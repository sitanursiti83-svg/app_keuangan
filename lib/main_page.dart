import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  Future<List<dynamic>> getCatatanKeuangan() async {
    final url = Uri.parse(
      'http://172.20.10.4/app_keuangan_api/catatan_keuangan.php',
    );
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data;
      } else {
        throw Exception('gagal memuat data');
      }
    } catch (e) {
      throw Exception('eror koneksi: $e');
    }
  }

  //fungsi post catatan keuangan:
  Future<void> PostCatatanKeuangan(
  String nominal,
  String kategori,
) async {
  final url = Uri.parse(
    'http://172.20.10.4/app_keuangan_api/catatan_keuangan.php',
  );

  try {
    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "nominal": nominal,
        "kategori": kategori,
      }),
    );

    if (response.statusCode == 200) {
      var responseData = jsonDecode(response.body);

      if (responseData['status'] == 'sukses') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data berhasil ditambahkan'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data gagal ditambahkan'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      throw Exception('Gagal menyimpan ke server');
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error: $e'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

  void tampilkanform(BuildContext context) {
    final TextEditingController Nominal = TextEditingController();
    final List<String> listkategori = ['Pemasukan', 'Belanja'];
    String _kategoriDipilih = 'Pemasukan';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tambah Catatan Keuangan'),
                  const SizedBox(height: 20),
                  TextField(
                    controller: Nominal,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Nominal (Rp)',
                      prefixText: 'Rp. ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 20),
                  DropdownButtonFormField(
                    value: _kategoriDipilih,
                    decoration: InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                    ),
                    items: listkategori.map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setModalState(() {
                        _kategoriDipilih = newValue!;
                      });
                    },
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.all(12),
                    ),
                    onPressed: () async {
                    //validadi dulu : nominal tidak boleh kosong
                    if (Nominal.text.isEmpty) {
                     ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('nominal harus diisi ya'),backgroundColor: Colors.orange),
                        );
                        return;
                    }
                      await PostCatatanKeuangan(Nominal.text, _kategoriDipilih);
                      Nominal.clear();
                      setState(() {
                        _kategoriDipilih = 'Pemasukan';
                      });
                      Navigator.pop(context);
                    },
                    child: Text('Simpan'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Aplikasi Keuangan Olshop'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: getCatatanKeuangan(),
        builder: (context, snapshot) {
          //jika masih loading:
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          //jika terjadi error,misal server API nya mati.
          if (snapshot.hasError) {
            return Center(child: Text('Terjadi Kesalahan : ${snapshot.error}'));
          }
          //jika data kosong
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('Belum ada catatan transaksi'));
          }
          //jika sukses, tampilkan data dalam bentuk ListView
          List<dynamic> listData = snapshot.data!;
          return ListView.builder(
            itemCount: listData.length,
            itemBuilder: (context, index) {
              var catatan = listData[index];

              //agar warna dan icon pemasukan dan belanja berbeda
              bool isPemasukan =
                  catatan['kategori'].toString().toLowerCase() == 'pemasukan';
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isPemasukan ? Colors.green : Colors.red,
                    child: Icon(
                      isPemasukan ? Icons.arrow_upward : Icons.arrow_downward,
                      color: Colors.white, // Ubah ke putih agar ikonnya kelihatan jelas di dalam lingkaran merah/hijau
                    ),
                  ),
                  title: Text(
                    'Rp. ${catatan['nominal']}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text('Keterangan: ${catatan['kategori']}'),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          tampilkanform(context);
        },
        backgroundColor: Colors.lightBlue,
        child: Icon(Icons.add),
      ),
    );
  }
}