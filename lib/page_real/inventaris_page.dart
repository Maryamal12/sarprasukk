import 'package:flutter/material.dart';
import 'inventaris_data.dart';

class InventarisPage extends StatefulWidget {
  const InventarisPage({super.key});

  @override
  State<InventarisPage> createState() => _InventarisPageState();
}

class _InventarisPageState extends State<InventarisPage> {
  final namaC = TextEditingController();
  final jumlahC = TextEditingController();
  final lokasiC = TextEditingController();

  void tambahBarang() {
    if (namaC.text.isEmpty || jumlahC.text.isEmpty || lokasiC.text.isEmpty) {
      return;
    }

    setState(() {
      InventarisData.listBarang.add({
        'nama': namaC.text,
        'jumlah': jumlahC.text,
        'lokasi': lokasiC.text,
      });
    });

    namaC.clear();
    jumlahC.clear();
    lokasiC.clear();
  }

  void hapusBarang(int index) {
    setState(() {
      InventarisData.listBarang.removeAt(index);
    });
  }

  void editBarang(int index) {
    namaC.text = InventarisData.listBarang[index]['nama']!;
    jumlahC.text = InventarisData.listBarang[index]['jumlah']!;
    lokasiC.text = InventarisData.listBarang[index]['lokasi']!;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Barang'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: namaC, decoration: const InputDecoration(labelText: 'Nama Barang')),
              TextField(controller: jumlahC, decoration: const InputDecoration(labelText: 'Jumlah')),
              TextField(controller: lokasiC, decoration: const InputDecoration(labelText: 'Lokasi')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  InventarisData.listBarang[index] = {
                    'nama': namaC.text,
                    'jumlah': jumlahC.text,
                    'lokasi': lokasiC.text,
                  };
                });
                Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventaris Sekolah')),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text('Tambah Barang'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: namaC, decoration: const InputDecoration(labelText: 'Nama Barang')),
                    TextField(controller: jumlahC, decoration: const InputDecoration(labelText: 'Jumlah')),
                    TextField(controller: lokasiC, decoration: const InputDecoration(labelText: 'Lokasi')),
                  ],
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                  ElevatedButton(
                    onPressed: () {
                      tambahBarang();
                      Navigator.pop(context);
                    },
                    child: const Text('Tambah'),
                  ),
                ],
              );
            },
          );
        },
      ),
      body: InventarisData.listBarang.isEmpty
          ? const Center(child: Text('Belum ada data inventaris'))
          : ListView.builder(
              itemCount: InventarisData.listBarang.length,
              itemBuilder: (context, index) {
                final item = InventarisData.listBarang[index];
                return Card(
                  child: ListTile(
                    title: Text(item['nama']!),
                    subtitle: Text("Jumlah: ${item["jumlah"]} | Lokasi: ${item["lokasi"]}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () => editBarang(index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => hapusBarang(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
